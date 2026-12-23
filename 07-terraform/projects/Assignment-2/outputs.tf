output "instance_id" {
  description = "ID of the EC2 instance"
  value       = module.compute.instance_id
}

output "instance_ip" {
  description = "IP of the EC2 instance"
  value       = module.compute.instance_ip
}


output "website_url" {
  value       = "http://${module.compute.instance_ip}"
  description = "The URL of the web server, starting with http://."
}
