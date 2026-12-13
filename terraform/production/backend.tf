terraform {
  # Configure backend values at init time via:
  #   terraform init -backend-config=backend.hcl
  backend "s3" {}
}
