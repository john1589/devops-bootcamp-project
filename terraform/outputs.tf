output "vpc_id" {
  value = module.my_vpc.vpc_id
}

output "public_subnet_id" {
  value = module.my_vpc.public_subnets[0]
}

output "private_subnet_id" {
  value = module.my_vpc.private_subnets[0]
}

output "web_server_id" {
  value = module.web_server.id
}

output "controller_id" {
  value = module.controller.id
}

output "monitoring_server_id" {
  value = module.monitoring_server.id
}

output "web_server_private_ip" {
  value = module.web_server.private_ip
}

output "controller_private_ip" {
  value = module.controller.private_ip
}

output "monitoring_server_private_ip" {
  value = module.monitoring_server.private_ip
}

output "web_server_public_ip" {
  value = aws_eip.web_eip.public_ip
}

output "ecr_repository_url" {
  description = "URL of the private ECR repository"
  value       = aws_ecr_repository.app.repository_url
}