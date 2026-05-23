variable "name_prefix" {
  description = "Name prefix for resources."
  type        = string
}

variable "availability_zone" {
  description = "Availability zone for both subnets."
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR block."
  type        = string
}

variable "public_subnet_cidr" {
  description = "Public subnet CIDR block."
  type        = string
}

variable "private_subnet_cidr" {
  description = "Private subnet CIDR block."
  type        = string
}

variable "create_nat_gateway" {
  description = "Whether to create a NAT gateway for private subnet egress."
  type        = bool
}

variable "tags" {
  description = "Common resource tags."
  type        = map(string)
  default     = {}
}
