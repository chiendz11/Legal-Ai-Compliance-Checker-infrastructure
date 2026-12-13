variable "aws_region" {
  type        = string
  default     = "ap-southeast-1"
  description = "AWS region for deployment"
}

variable "environment" {
  type        = string
  default     = "production"
  description = "Deployment environment name"
}

variable "project_name" {
  type        = string
  default     = "legal-checker"
  description = "Base project name for resources"
}

variable "vpc_cidr" {
  type        = string
  default     = "10.10.0.0/16"
  description = "VPC CIDR block"
}

variable "single_nat_gateway" {
  type        = bool
  default     = false
  description = "Use one NAT gateway across all AZs (set false in production for per-AZ HA)"
}

variable "kubernetes_version" {
  type        = string
  default     = "1.31"
  description = "Kubernetes version for Amazon EKS"
}

variable "eks_node_instance_types" {
  type        = list(string)
  default     = ["t3.xlarge"]
  description = "EC2 instance types for EKS managed node group"
}

variable "eks_desired_size" {
  type        = number
  default     = 3
  description = "Desired number of EKS worker nodes"
}

variable "eks_min_size" {
  type        = number
  default     = 2
  description = "Minimum number of EKS worker nodes"
}

variable "eks_max_size" {
  type        = number
  default     = 10
  description = "Maximum number of EKS worker nodes"
}

variable "postgres_engine_version" {
  type        = string
  default     = "17.2"
  description = "PostgreSQL engine version for Amazon RDS"
}

variable "db_instance_class" {
  type        = string
  default     = "db.t4g.medium"
  description = "RDS DB instance class"
}

variable "db_allocated_storage" {
  type        = number
  default     = 100
  description = "Initial RDS gp3 storage allocation in GiB"
}

variable "db_max_allocated_storage" {
  type        = number
  default     = 500
  description = "Maximum RDS storage autoscaling limit in GiB"
}

variable "db_multi_az" {
  type        = bool
  default     = true
  description = "Enable Multi-AZ standby for RDS PostgreSQL"
}

variable "db_backup_retention_days" {
  type        = number
  default     = 14
  description = "Automated RDS backup retention in days"
}

variable "db_deletion_protection" {
  type        = bool
  default     = true
  description = "Protect production RDS PostgreSQL from accidental deletion"
}

variable "db_skip_final_snapshot" {
  type        = bool
  default     = false
  description = "Skip final RDS snapshot on destroy (false in production)"
}

variable "db_proxy_max_connections_percent" {
  type        = number
  default     = 90
  description = "Maximum percentage of DB max_connections managed by RDS Proxy"
}

variable "redis_engine_version" {
  type        = string
  default     = "7.1"
  description = "ElastiCache Redis engine version"
}

variable "redis_node_type" {
  type        = string
  default     = "cache.t4g.medium"
  description = "ElastiCache Redis node instance type"
}

variable "redis_num_cache_clusters" {
  type        = number
  default     = 2
  description = "Number of ElastiCache Redis nodes (primary + replicas for Multi-AZ)"
}

variable "redis_snapshot_retention_limit" {
  type        = number
  default     = 7
  description = "Automated ElastiCache snapshot retention days"
}

variable "domain_name" {
  type        = string
  default     = ""
  description = "Public domain name for ACM TLS certificate (empty skips ACM provisioning)"
}

variable "waf_rate_limit" {
  type        = number
  default     = 2000
  description = "Requests per 5 minutes per IP before AWS WAF rate-based rule blocks"
}

variable "enable_helm_addons" {
  type        = bool
  default     = true
  description = "Install AWS Load Balancer Controller, External Secrets Operator, and KEDA via Helm"
}

variable "app_namespace" {
  type        = string
  default     = "legal-checker"
  description = "Kubernetes namespace running application workloads"
}

variable "app_service_account" {
  type        = string
  default     = "legal-app"
  description = "Kubernetes ServiceAccount bound via EKS Pod Identity for S3/KMS access"
}

variable "gitops_repo_url" {
  type        = string
  default     = "https://github.com/chiendz11/Legal-Ai-Compliance-Checker-gitops.git"
  description = "URL of the GitOps repository for Argo CD sync"
}
