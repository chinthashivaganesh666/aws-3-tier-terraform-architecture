# AWS 3-Tier Architecture using Terraform

## Project Overview

This project demonstrates the deployment of a highly available and scalable 3-tier architecture on AWS using Terraform.

The infrastructure is provisioned using reusable Terraform modules from the Terraform Registry. The architecture separates the web, application, and database layers to improve security, scalability, and maintainability.

## Architecture

The project consists of three main layers:

1. **Web Tier:** Public Application Load Balancer distributes incoming HTTP traffic to web servers running Nginx.
2. **Application Tier:** Internal Application Load Balancer distributes requests to application servers running a Node.js application.
3. **Database Tier:** Amazon RDS for MySQL stores application data in private database subnets.

### Architecture Flow

```text
                    Internet
                       |
                       |
               Internet Gateway
                       |
                       |
             Public Application LB
                       |
                       |
                 Web Auto Scaling
                  (Nginx Servers)
                       |
                       |
             Internal Application LB
                       |
                       |
                App Auto Scaling
                 (Node.js Servers)
                       |
                       |
                  Amazon RDS
                    (MySQL)
```

## AWS Services Used

- Amazon VPC
- Public and Private Subnets
- Internet Gateway
- NAT Gateway
- Application Load Balancer
- EC2 Auto Scaling Groups
- Amazon RDS (MySQL)
- Security Groups
- Amazon CloudWatch
- IAM
- Terraform

## Terraform Modules Used

This project uses reusable modules from the Terraform Registry:

| Module | Purpose |
|---|---|
| VPC | Creates VPC, subnets, NAT Gateway and routing |
| Security Group | Creates security groups for each tier |
| ALB | Creates public and internal load balancers |
| Auto Scaling | Creates EC2 Auto Scaling Groups |
| RDS | Creates the MySQL database |

##  Project Structure

```text
3-tier/
│
├── provider.tf
├── variables.tf
├── vpc.tf
├── security_groups.tf
├── alb.tf
├── autoscaling.tf
├── rds.tf
├── output.tf
├── terraform.tfvars.example
├── .gitignore
└── README.md
```

##  Security Implementation

- Web servers are deployed in private application subnets.
- Application servers are deployed in private subnets.
- RDS is deployed in private database subnets.
- RDS is not publicly accessible.
- Security groups allow traffic only from the required upstream tiers.
- NAT Gateway provides outbound internet access to private resources.
- Database credentials are supplied through Terraform variables and are not committed to GitHub.

## High Availability and Scalability

- Multiple Availability Zones are used.
- Auto Scaling Groups maintain multiple EC2 instances.
- Application Load Balancers distribute incoming traffic.
- Target tracking policies scale instances based on CPU utilization.
- RDS Multi-AZ deployment provides database availability.

## 🚀 Deployment Steps

### 1. Install Prerequisites

Install the following tools:

- AWS CLI
- Terraform
- Git

### 2. Configure AWS Credentials

```bash
aws configure
```

Provide your AWS Access Key, Secret Access Key, default region, and output format.

### 3. Clone the Repository

```bash
git clone https://github.com/chinthashivaganesh666/aws-3-tier-terraform-architecture.git

cd aws-3-tier-terraform-architecture
```

### 4. Create Terraform Variables

Create a `terraform.tfvars` file and provide your configuration:

```hcl
aws_region    = "us-east-2"
vpc_cidr      = "10.0.0.0/16"
instance_type = "t3.micro"
db_username   = "admin"
db_password   = "YOUR_SECURE_PASSWORD"
```

Use values appropriate for your AWS configuration. Never commit your actual `terraform.tfvars` file.

### 5. Initialize Terraform

```bash
terraform init
```

### 6. Validate Configuration

```bash
terraform validate
```

### 7. Review Execution Plan

```bash
terraform plan
```

### 8. Deploy Infrastructure

```bash
terraform apply
```

Type `yes` when prompted.

### 9. Destroy Infrastructure

After completing your testing, remove the resources to avoid unnecessary AWS charges:

```bash
terraform destroy
```

##  Key Learning Outcomes

Through this project, I gained practical experience with:

- Designing a 3-tier AWS architecture.
- Infrastructure as Code using Terraform.
- Using reusable Terraform Registry modules.
- VPC and subnet design.
- Load balancing and Auto Scaling.
- Security group configuration.
- Deploying Amazon RDS.
- Terraform variables, outputs, and dependency management.
- Managing AWS infrastructure through Terraform.

##  Author

**Chintha Shivaganesh**

GitHub: [@chinthashivaganesh666](https://github.com/chinthashivaganesh666)

---

⭐ If you find this project useful, consider giving it a star!
