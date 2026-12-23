variable "allowed_port" {
  type        = number
  description = "to and from port"
}

variable "allowed_cidr" {
  type        = string
  description = "which ip addresses can enter"
}

variable "vpc_CIDR" {
  type        = string
  description = "cidr block for the vpc"
}

variable "subnet_CIDR" {
  type        = string
  description = "cidr block for the subnet"
}

variable "availability_zone" {
  type        = string
  description = "AZ where the instance will be deployed"
}