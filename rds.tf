module "rds" {
  source  = "terraform-aws-modules/rds/aws"
  version = "7.2.2"

  identifier = "three-tier-db"

  engine               = "mysql"
  engine_version       = "8.0"
  family               = "mysql8.0"
  major_engine_version = "8.0"

  instance_class    = "db.t3.micro"
  allocated_storage = 20

  db_name  = "myapp"
  username = var.db_username

  manage_master_user_password = false
  password_wo                 = var.db_password
  password_wo_version         = 1
  port                        = 3306

  multi_az = true

  create_db_subnet_group = true
  subnet_ids             = module.vpc.database_subnets

  vpc_security_group_ids = [
    module.db_sg.id
  ]

  publicly_accessible = false

  storage_encrypted = true

  backup_retention_period = 1

  deletion_protection = false
  skip_final_snapshot = true

  tags = {
    Environment = "dev"
    Project     = "three-tier"
  }
}