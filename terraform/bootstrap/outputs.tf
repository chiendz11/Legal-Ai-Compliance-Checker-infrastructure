output "state_bucket_name" {
  value       = aws_s3_bucket.tfstate.id
  description = "S3 bucket name for backend.hcl"
}

output "lock_table_name" {
  value       = aws_dynamodb_table.lock.name
  description = "DynamoDB table name for backend.hcl"
}

output "tfstate_kms_key_arn" {
  value       = aws_kms_key.tfstate.arn
  description = "KMS key ARN encrypting remote state"
}
