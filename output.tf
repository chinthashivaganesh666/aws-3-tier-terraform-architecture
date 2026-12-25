output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnets" {
  value = module.vpc.public_subnets
}

output "private_subnets" {
  value = module.vpc.private_subnets
}

output "database_subnets" {
  value = module.vpc.database_subnets
}

output "public_alb_dns" {
  description = "Public ALB DNS"
  value       = module.web_alb.dns_name
}

output "internal_alb_dns" {
  description = "Internal ALB DNS"
  value       = module.app_alb.dns_name
}

output "web_asg_name" {
  value = module.web_asg.autoscaling_group_name
}

output "app_asg_name" {
  value = module.app_asg.autoscaling_group_name
}

output "rds_endpoint" {
  value = module.rds.db_instance_endpoint
}