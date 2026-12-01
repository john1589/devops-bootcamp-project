terraform {
  required_version = ">= 1.15"

  backend "s3" {
    bucket       = "devops-bootcamp-terraform-hazwan"
    key          = "final-project/terraform.tfstate"
    region       = "ap-southeast-1"
    use_lockfile = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }

    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
  }
}

provider "aws" {
  region = "ap-southeast-1"
}