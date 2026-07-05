bucket         = "terraform-state-123456789012"
key            = "foundation/terraform.tfstate"
region         = "us-east-1"
encrypt        = true
dynamodb_table = "terraform-state-lock"
