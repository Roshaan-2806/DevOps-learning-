terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.74.0"
    }
  }
}

provider "aws" {
  region = "eu-west-2"
}

module "wordpress" {
  source            = "./modules/wordpress"
  user_password     = var.user_password
  username_database = var.username_database
  database_name     = var.database_name
  instance_type     = var.instance_type
  ami_id            = var.ami_id
}


