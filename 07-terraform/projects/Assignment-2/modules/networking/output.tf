output "vpc_sg_id" {
  value = aws_security_group.A2-SG.id
}

output "subnet_id" {
  value = aws_subnet.A2-subnet.id
}
