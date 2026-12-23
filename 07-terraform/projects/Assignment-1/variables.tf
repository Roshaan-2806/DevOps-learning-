variable "instance_type" {
  type        = string
  description = "EC2 instance type for the web server"
  default     = "t2.micro"
}

variable "user_password" {
  type        = string
  description = "Password for the wordpress database"
  sensitive   = true
}

variable "ami_id" {
  type    = string
  default = "ami-00283b13c0c9ad59e"
}

variable "username_database" {
  type    = string
  default = "roshaan"
}

variable "database_name" {
  type    = string
  default = "wordpress"
}
