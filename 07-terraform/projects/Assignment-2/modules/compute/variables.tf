variable "instance_type" {
  type        = string
  description = "EC2 instance type for the web server"
}

variable "instance_ami" {
  type        = string
  description = "AMI ID for the instance"
}

variable "aws_region" {
  type = string
}

variable "vpc_sg_id" {
  type = string
}

variable "subnet_id" {
  type = string
}