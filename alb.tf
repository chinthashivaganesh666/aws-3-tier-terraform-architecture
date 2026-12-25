#public alb
module "web_alb" {
  source  = "terraform-aws-modules/alb/aws"
  version = "10.5.1"

  name               = "web-public-alb"
  load_balancer_type = "application"

  internal                   = false
  enable_deletion_protection = false
  vpc_id                     = module.vpc.vpc_id
  subnets                    = module.vpc.public_subnets

  security_group_ingress_rules = {
    http = {
      from_port   = 80
      to_port     = 80
      ip_protocol = "tcp"
      cidr_ipv4   = "0.0.0.0/0"
    }
  }

  security_group_egress_rules = {
    all = {
      ip_protocol = "-1"
      cidr_ipv4   = "0.0.0.0/0"
    }
  }

  listeners = {
    http = {
      port     = 80
      protocol = "HTTP"

      forward = {
        target_group_key = "web"
      }
    }
  }

  target_groups = {
    web = {
      name_prefix = "web-"

      protocol    = "HTTP"
      port        = 80
      target_type = "instance"

      create_attachment = false

      health_check = {
        enabled = true
        path    = "/"
        matcher = "200-399"
      }
    }
  }
}


#internal alb
module "app_alb" {
  source  = "terraform-aws-modules/alb/aws"
  version = "10.5.1"

  name               = "app-internal-alb"
  load_balancer_type = "application"

  internal                   = true
  enable_deletion_protection = false
  vpc_id                     = module.vpc.vpc_id
  subnets                    = module.vpc.private_subnets

  security_group_ingress_rules = {
    http = {
      from_port                    = 80
      to_port                      = 80
      ip_protocol                  = "tcp"
      referenced_security_group_id = module.web_sg.id
    }
  }

  security_group_egress_rules = {
    all = {
      ip_protocol = "-1"
      cidr_ipv4   = "0.0.0.0/0"
    }
  }

  listeners = {
    http = {
      port     = 80
      protocol = "HTTP"

      forward = {
        target_group_key = "app"
      }
    }
  }

  target_groups = {
    app = {
      name_prefix = "app-"

      protocol    = "HTTP"
      port        = 3000
      target_type = "instance"

      create_attachment = false

      health_check = {
        enabled = true
        path    = "/"
        matcher = "200-399"
      }
    }
  }
}
