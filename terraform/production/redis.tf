resource "aws_security_group" "redis" {
  name        = "${local.name}-redis-sg"
  description = "Access to ElastiCache Redis (TLS 6379) from EKS cluster"
  vpc_id      = aws_vpc.this.id

  ingress {
    from_port       = 6379
    to_port         = 6379
    protocol        = "tcp"
    security_groups = [aws_eks_cluster.this.vpc_config[0].cluster_security_group_id]
  }

  tags = {
    Name        = "${local.name}-redis-sg"
    Environment = var.environment
  }
}

resource "aws_elasticache_subnet_group" "this" {
  name       = "${local.name}-redis-subnet-group"
  subnet_ids = aws_subnet.database[*].id

  tags = {
    Name        = "${local.name}-redis-subnet-group"
    Environment = var.environment
  }
}

resource "random_password" "redis_auth_token" {
  length  = 32
  special = false
}

resource "aws_elasticache_replication_group" "redis" {
  replication_group_id       = "${local.name}-redis"
  description                = "Multi-AZ Redis for Celery queue assessments and slowapi rate limiting"
  engine                     = "redis"
  engine_version             = var.redis_engine_version
  node_type                  = var.redis_node_type
  port                       = 6379
  num_cache_clusters         = var.redis_num_cache_clusters
  automatic_failover_enabled = var.redis_num_cache_clusters > 1
  multi_az_enabled           = var.redis_num_cache_clusters > 1
  at_rest_encryption_enabled = true
  kms_key_id                 = aws_kms_key.app.arn
  transit_encryption_enabled = true
  auth_token                 = random_password.redis_auth_token.result
  snapshot_retention_limit   = var.redis_snapshot_retention_limit
  snapshot_window            = "04:00-05:00"
  maintenance_window         = "sun:05:30-sun:06:30"
  subnet_group_name          = aws_elasticache_subnet_group.this.name
  security_group_ids         = [aws_security_group.redis.id]

  tags = {
    Name        = "${local.name}-redis"
    Environment = var.environment
  }
}

# Synced by External Secrets Operator (`rediss://` TLS matches Stage A Celery & slowapi support).
resource "aws_secretsmanager_secret" "app_redis" {
  name       = "legal-checker/${var.environment}/redis"
  kms_key_id = aws_kms_key.app.arn

  tags = {
    Name        = "${local.name}-redis-secret"
    Environment = var.environment
  }
}

resource "aws_secretsmanager_secret_version" "app_redis" {
  secret_id = aws_secretsmanager_secret.app_redis.id
  secret_string = jsonencode({
    REDIS_URL = "rediss://:${random_password.redis_auth_token.result}@${aws_elasticache_replication_group.redis.primary_endpoint_address}:6379/0"
  })
}
