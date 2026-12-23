terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.74.0"
    }
  }
}




resource "aws_instance" "A2-EC2" {
  ami                         = var.instance_ami
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [var.vpc_sg_id]
  associate_public_ip_address = true

  user_data = file("${path.module}/cloud-init.yaml")



  tags = {
    Name = "nginx-webserver"
  }
}