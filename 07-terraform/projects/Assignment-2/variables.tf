variable "instance_type" {
  type        = string
  description = "EC2 instance type for the web server"
  default     = "t2.micro"
}


variable "availability_zone" {
  type        = string
  description = "AZ where the instance will be deployed"
  default     = "eu-west-2a"
}

variable "instance_ami" {
  type        = string
  description = "AMI ID for the instance"
  default     = "ami-00283b13c0c9ad59e"
}

variable "vpc_CIDR" {
  type        = string
  description = "cidr block for the vpc"
  default     = "10.0.0.0/16"
}

variable "subnet_CIDR" {
  type        = string
  description = "cidr block for the subnet"
  default     = "10.0.0.0/24"
}

variable "aws_region" {
  type    = string
  default = "eu-west-2"
}

variable "allowed_port" {
  type        = number
  description = "to and from port"
  default     = 80
}

variable "allowed_cidr" {
  type        = string
  description = "which ip addresses can enter"
  default     = "0.0.0.0/0"
}