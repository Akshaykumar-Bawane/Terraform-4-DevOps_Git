terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "6.22.1"
    }
  }

  backend "s3" {
     bucket = "my-tf-state-bucket-877"
     key = "terraform.tfstate"
     region = "us-east-2"
     dynamodb_table = "my-tf-state-table-877"
    
  }
}