terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.74.0"
    }
  }
}

provider "aws" {
  # Configuration options
  region = var.aws_region
}




module "compute" {
  source        = "./modules/compute"
  instance_ami  = var.instance_ami
  instance_type = var.instance_type
  aws_region    = var.aws_region
  subnet_id     = module.networking.subnet_id
  vpc_sg_id     = module.networking.vpc_sg_id
  depends_on    = [module.networking]
}

module "networking" {
  source            = "./modules/networking"
  vpc_CIDR          = var.vpc_CIDR
  subnet_CIDR       = var.subnet_CIDR
  allowed_cidr      = var.allowed_cidr
  availability_zone = var.availability_zone
  allowed_port      = var.allowed_port
}
