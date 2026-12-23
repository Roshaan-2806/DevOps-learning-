output "instance_ip" {
  description = "IP of the EC2 instance"
  value       = aws_instance.A2-EC2.public_ip
}

output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.A2-EC2.id
}