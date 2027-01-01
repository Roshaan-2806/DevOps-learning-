terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}


provider "aws" {
  region = "eu-west-2"
}


resource "aws_instance" "test-cicd" {
  ami           = "ami-03f346d3702ddd017"
  instance_type =    "t2.micro"

  tags = {
    Name = "Cicd module instance"
  }
}
