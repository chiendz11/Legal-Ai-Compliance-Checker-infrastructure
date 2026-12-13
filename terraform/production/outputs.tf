output "eks_cluster_name" {
  value       = aws_eks_cluster.this.name
  description = "Name of the EKS cluster"
}

output "eks_cluster_endpoint" {
  value       = aws_eks_cluster.this.endpoint
  description = "Endpoint for EKS control plane"
}

output "rds_postgres_endpoint" {
  value       = aws_db_instance.postgres.endpoint
  description = "Direct RDS PostgreSQL writer endpoint"
}

output "rds_proxy_endpoint" {
  value       = aws_db_proxy.postgres.endpoint
  description = "RDS Proxy connection endpoint used by backend, worker, and migrations"
}

output "redis_primary_endpoint" {
  value       = aws_elasticache_replication_group.redis.primary_endpoint_address
  description = "ElastiCache Redis primary TLS endpoint"
}

output "s3_documents_bucket" {
  value       = aws_s3_bucket.documents.id
  description = "S3 bucket storing uploaded contract sources and cached exports"
}

output "s3_vpc_endpoint_id" {
  value       = aws_vpc_endpoint.s3.id
  description = "S3 Gateway VPC Endpoint ID attached to private route tables"
}

output "kms_key_arn" {
  value       = aws_kms_key.app.arn
  description = "KMS key ARN encrypting S3, RDS, ElastiCache, and Secrets Manager"
}

output "app_workload_role_arn" {
  value       = aws_iam_role.app_workload.arn
  description = "EKS Pod Identity IAM role ARN for legal-app workloads"
}

output "external_secrets_role_arn" {
  value       = aws_iam_role.external_secrets.arn
  description = "EKS Pod Identity IAM role ARN for External Secrets Operator"
}

output "alb_controller_role_arn" {
  value       = aws_iam_role.alb_controller.arn
  description = "EKS Pod Identity IAM role ARN for AWS Load Balancer Controller"
}

output "waf_web_acl_arn" {
  value       = aws_wafv2_web_acl.alb.arn
  description = "AWS WAFv2 WebACL ARN to annotate on production ALB Ingress"
}

output "acm_certificate_arn" {
  value       = var.domain_name != "" ? aws_acm_certificate.app[0].arn : null
  description = "ACM TLS certificate ARN when var.domain_name is set"
}
