resource "aws_instance" "example" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.wordpress.id]
  user_data = templatefile("${path.module}/user_data.sh", {
    database_name     = var.database_name
    username_database = var.username_database
    user_password     = var.user_password
    }
  )
}


resource "aws_security_group" "wordpress" {
  name        = "SG-1"
  description = "sg for our instance"

}

resource "aws_vpc_security_group_ingress_rule" "HTTP" {
  security_group_id = aws_security_group.wordpress.id

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 80
  ip_protocol = "tcp"
  to_port     = 80 # Allows HTTP traffic 
}
resource "aws_vpc_security_group_ingress_rule" "HTTPS" {
  security_group_id = aws_security_group.wordpress.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  ip_protocol       = "tcp"
  to_port           = 443 # Allows HTTPS traffic 
}

resource "aws_vpc_security_group_egress_rule" "All_outbound" {
  security_group_id = aws_security_group.wordpress.id

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1" # Allows all outbound traffic 
}
