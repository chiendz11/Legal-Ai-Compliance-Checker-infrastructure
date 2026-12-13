resource "aws_security_group" "rds_proxy" {
  name        = "${local.name}-rds-proxy-sg"
  description = "Access to RDS Proxy from EKS workloads"
  vpc_id      = aws_vpc.this.id

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_eks_cluster.this.vpc_config[0].cluster_security_group_id]
  }

  egress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = aws_subnet.database[*].cidr_block
  }

  tags = {
    Name        = "${local.name}-rds-proxy-sg"
    Environment = var.environment
  }
}

resource "aws_security_group" "db" {
  name        = "${local.name}-db-sg"
  description = "Access to RDS PostgreSQL from RDS Proxy and EKS admin/migrations"
  vpc_id      = aws_vpc.this.id

  ingress {
    from_port = 5432
    to_port   = 5432
    protocol  = "tcp"
    security_groups = [
      aws_security_group.rds_proxy.id,
      aws_eks_cluster.this.vpc_config[0].cluster_security_group_id
    ]
  }

  tags = {
    Name        = "${local.name}-db-sg"
    Environment = var.environment
  }
}

resource "aws_db_subnet_group" "this" {
  name       = "${local.name}-db-subnet-group"
  subnet_ids = aws_subnet.database[*].id

  tags = {
    Name        = "${local.name}-db-subnet-group"
    Environment = var.environment
  }
}

resource "random_password" "db_password" {
  length  = 24
  special = false
}

resource "aws_db_instance" "postgres" {
  identifier            = "${local.name}-postgres"
  engine                = "postgres"
  engine_version        = var.postgres_engine_version
  instance_class        = var.db_instance_class
  allocated_storage     = var.db_allocated_storage
  max_allocated_storage = var.db_max_allocated_storage
  storage_type          = "gp3"
  storage_encrypted     = true
  kms_key_id            = aws_kms_key.app.arn

  db_name  = "legal_checker_prod"
  username = "legal_admin"
  password = random_password.db_password.result

  multi_az                              = var.db_multi_az
  publicly_accessible                   = false
  auto_minor_version_upgrade            = true
  backup_retention_period               = var.db_backup_retention_days
  backup_window                         = "03:00-04:00"
  maintenance_window                    = "sun:04:30-sun:05:30"
  deletion_protection                   = var.db_deletion_protection
  skip_final_snapshot                   = var.db_skip_final_snapshot
  final_snapshot_identifier             = var.db_skip_final_snapshot ? null : "${local.name}-postgres-final"
  copy_tags_to_snapshot                 = true
  performance_insights_enabled          = true
  performance_insights_kms_key_id       = aws_kms_key.app.arn
  performance_insights_retention_period = 7

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.db.id]

  tags = {
    Name        = "${local.name}-postgres"
    Environment = var.environment
  }
}

# Master credential payload consumed internally by RDS Proxy.
resource "aws_secretsmanager_secret" "db_master" {
  name       = "legal-checker/${var.environment}/database-master"
  kms_key_id = aws_kms_key.app.arn

  tags = {
    Name        = "${local.name}-db-master-secret"
    Environment = var.environment
  }
}

resource "aws_secretsmanager_secret_version" "db_master" {
  secret_id = aws_secretsmanager_secret.db_master.id
  secret_string = jsonencode({
    username = aws_db_instance.postgres.username
    password = random_password.db_password.result
    engine   = "postgres"
    host     = aws_db_instance.postgres.address
    port     = aws_db_instance.postgres.port
    dbname   = aws_db_instance.postgres.db_name
  })
}

resource "aws_db_proxy" "postgres" {
  name                   = "${local.name}-rds-proxy"
  debug_logging          = false
  engine_family          = "POSTGRESQL"
  idle_client_timeout    = 1800
  require_tls            = true
  role_arn               = aws_iam_role.rds_proxy.arn
  vpc_security_group_ids = [aws_security_group.rds_proxy.id]
  vpc_subnet_ids         = aws_subnet.database[*].id

  auth {
    auth_scheme = "SECRETS"
    description = "RDS Proxy authentication via Secrets Manager"
    iam_auth    = "DISABLED"
    secret_arn  = aws_secretsmanager_secret.db_master.arn
  }

  depends_on = [aws_secretsmanager_secret_version.db_master]

  tags = {
    Name        = "${local.name}-rds-proxy"
    Environment = var.environment
  }
}

resource "aws_db_proxy_default_target_group" "postgres" {
  db_proxy_name = aws_db_proxy.postgres.name

  connection_pool_config {
    connection_borrow_timeout    = 120
    max_connections_percent      = var.db_proxy_max_connections_percent
    max_idle_connections_percent = 50
  }
}

resource "aws_db_proxy_target" "postgres" {
  db_instance_identifier = aws_db_instance.postgres.identifier
  db_proxy_name          = aws_db_proxy.postgres.name
  target_group_name      = aws_db_proxy_default_target_group.postgres.name
}

# Application connection string synced by External Secrets Operator (uses RDS Proxy + TLS).
resource "aws_secretsmanager_secret" "app_database" {
  name       = "legal-checker/${var.environment}/database"
  kms_key_id = aws_kms_key.app.arn

  tags = {
    Name        = "${local.name}-database-secret"
    Environment = var.environment
  }
}

resource "aws_secretsmanager_secret_version" "app_database" {
  secret_id = aws_secretsmanager_secret.app_database.id
  secret_string = jsonencode({
    DATABASE_URL = "postgresql://${aws_db_instance.postgres.username}:${random_password.db_password.result}@${aws_db_proxy.postgres.endpoint}:5432/${aws_db_instance.postgres.db_name}?sslmode=require"
  })
}
