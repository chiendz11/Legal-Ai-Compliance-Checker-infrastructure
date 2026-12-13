variable "aws_region" {
  type        = string
  default     = "ap-southeast-1"
  description = "AWS region for Terraform remote state bucket and lock table"
}

variable "project_name" {
  type        = string
  default     = "legal-checker"
  description = "Base project name"
}

variable "state_bucket_name" {
  type        = string
  description = "Globally unique S3 bucket name for Terraform state (e.g. legal-checker-tfstate-<account-id>)"
}

variable "lock_table_name" {
  type        = string
  default     = "legal-checker-tfstate-lock"
  description = "DynamoDB table name for Terraform state locking"
}
