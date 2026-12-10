provider "aws" {
  region = var.region
}

terraform {
  backend "s3" {
    region = "eu-west-1"
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "<= 6.56.0"
    }
  }
}
