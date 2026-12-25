data "aws_ssm_parameter" "ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

#web asg
module "web_asg" {
  source  = "terraform-aws-modules/autoscaling/aws"
  version = "9.3.2"

  name = "web-asg"

  min_size         = 2
  max_size         = 4
  desired_capacity = 2

  vpc_zone_identifier = module.vpc.public_subnets

  image_id      = data.aws_ssm_parameter.ami.value
  instance_type = var.instance_type

  security_groups = [
    module.web_sg.id
  ]

  traffic_source_attachments = {
    web = {
      traffic_source_identifier = module.web_alb.target_groups["web"].arn
      traffic_source_type       = "elbv2"
    }
  }

  health_check_type         = "ELB"
  health_check_grace_period = 300

  user_data = base64encode(<<-EOF
    #!/bin/bash

    dnf install -y nginx

    cat > /usr/share/nginx/html/index.html <<'HTML'
    <html>
    <body>
    <h1>Welcome to Three Tier Architecture</h1>
    <p>Web Tier - Nginx</p>
    </body>
    </html>
    HTML

    cat > /etc/nginx/conf.d/app.conf <<'NGINX'
    server {
        listen 80;

        location / {
            proxy_pass http://${module.app_alb.dns_name};
            proxy_set_header Host $${host};
            proxy_set_header X-Real-IP $${remote_addr};
        }
    }
    NGINX

    systemctl enable nginx
    systemctl restart nginx
  EOF
  )

  scaling_policies = {
    cpu_tracking = {
      policy_type = "TargetTrackingScaling"

      target_tracking_configuration = {
        predefined_metric_specification = {
          predefined_metric_type = "ASGAverageCPUUtilization"
        }

        target_value = 60
      }
    }
  }

  tags = {
    Environment = "dev"
    Tier        = "web"
  }
}

#app asg
module "app_asg" {
  source  = "terraform-aws-modules/autoscaling/aws"
  version = "9.3.2"

  name = "app-asg"

  min_size         = 2
  max_size         = 4
  desired_capacity = 2

  vpc_zone_identifier = module.vpc.private_subnets

  image_id      = data.aws_ssm_parameter.ami.value
  instance_type = var.instance_type

  security_groups = [
    module.app_sg.id
  ]

  traffic_source_attachments = {
    app = {
      traffic_source_identifier = module.app_alb.target_groups["app"].arn
      traffic_source_type       = "elbv2"
    }
  }

  health_check_type         = "ELB"
  health_check_grace_period = 300

  user_data = base64encode(<<-EOF
    #!/bin/bash

    dnf install -y nodejs

    mkdir -p /app

    cat > /app/server.js <<'JS'
    const http = require('http');

    const server = http.createServer((req, res) => {
      res.writeHead(200, {'Content-Type': 'text/html'});

      res.end(`
        <h1>Application Tier</h1>
        <p>Node.js application is running!</p>
      `);
    });

    server.listen(3000, '0.0.0.0');
    JS

    cat > /etc/systemd/system/nodeapp.service <<'SERVICE'
    [Unit]
    Description=Node.js Application
    After=network.target

    [Service]
    ExecStart=/usr/bin/node /app/server.js
    Restart=always
    User=root

    [Install]
    WantedBy=multi-user.target
    SERVICE

    systemctl daemon-reload
    systemctl enable nodeapp
    systemctl start nodeapp
  EOF
  )

  scaling_policies = {
    cpu_tracking = {
      policy_type = "TargetTrackingScaling"

      target_tracking_configuration = {
        predefined_metric_specification = {
          predefined_metric_type = "ASGAverageCPUUtilization"
        }

        target_value = 60
      }
    }
  }

  tags = {
    Environment = "dev"
    Tier        = "app"
  }
}
