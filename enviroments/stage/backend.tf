terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    bucket         = "wanderlust-stage-terraform-state"
    key            = "stage/terraform.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "wanderlust-stage-terraform-lock"
    encrypt        = true
  }
}