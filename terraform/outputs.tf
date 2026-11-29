output "vpc_id" {
  value = module.my_vpc.vpc_id
}

output "public_subnet_id" {
  value = module.my_vpc.public_subnets[0]
}

output "private_subnet_id" {
  value = module.my_vpc.private_subnets[0]
}