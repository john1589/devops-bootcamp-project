variable "az" {
  description = "Availability Zone untuk semua subnet"
  type        = string
  default     = "ap-southeast-1a"
}

variable "vpc_cidr" {
  description = "CIDR untuk VPC"
  type        = string
  default     = "10.0.0.0/24"
}

variable "public_subnet_cidr" {
  description = "CIDR untuk public subnet"
  type        = string
  default     = "10.0.0.0/25"
}

variable "private_subnet_cidr" {
  description = "CIDR untuk private subnet"
  type        = string
  default     = "10.0.0.128/25"
}

variable "enable_nat_gateway" {
  description = "Enable atau disable NAT Gateway"
  type        = bool
  default     = false
}

variable "web_instance_type" {
  description = "Instance type untuk Web Server"
  type        = string
  default     = "t3.micro"
}

variable "controller_instance_type" {
  description = "Instance type untuk Ansible Controller"
  type        = string
  default     = "t3.micro"
}

variable "monitoring_instance_type" {
  description = "Instance type untuk Monitoring Server"
  type        = string
  default     = "t3.small"
}