resource "aws_vpc" "Assignment2-VPC" {
  cidr_block       = var.vpc_CIDR
  instance_tenancy = "default"
}

resource "aws_subnet" "A2-subnet" {
  vpc_id            = aws_vpc.Assignment2-VPC.id
  cidr_block        = var.subnet_CIDR
  availability_zone = var.availability_zone

  tags = {
    Name = "A2-Subnet"
  }
}

resource "aws_internet_gateway" "Assignment2-igw" {
  vpc_id = aws_vpc.Assignment2-VPC.id

  tags = {
    Name = "A2-IGW"
  }
}



resource "aws_route_table" "A2-route" {
  vpc_id = aws_vpc.Assignment2-VPC.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.Assignment2-igw.id
  }
}

resource "aws_route_table_association" "new-route" {
  subnet_id      = aws_subnet.A2-subnet.id
  route_table_id = aws_route_table.A2-route.id
}

resource "aws_security_group" "A2-SG" {
  name        = "Inbound rules"
  description = "Allowing HTTP traffic "
  vpc_id      = aws_vpc.Assignment2-VPC.id #my custom vpc 

  tags = {
    Name = "allow_http"
  }
}

resource "aws_vpc_security_group_egress_rule" "outbound-traffic" {
  security_group_id = aws_security_group.A2-SG.id

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"
}


resource "aws_vpc_security_group_ingress_rule" "HTTP-traffic" {
  security_group_id = aws_security_group.A2-SG.id

  cidr_ipv4   = var.allowed_cidr
  from_port   = var.allowed_port
  ip_protocol = "tcp"
  to_port     = var.allowed_port
}