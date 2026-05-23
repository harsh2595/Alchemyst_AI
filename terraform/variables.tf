variable "project_name" {
  description = "Name prefix used for AWS resources."
  type        = string
  default     = "alchemyst-devops"
}

variable "environment" {
  description = "Environment tag suffix."
  type        = string
  default     = "dev"
}

variable "aws_region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "ap-south-1"
}

variable "availability_zone" {
  description = "Availability zone for the public/private subnets. Defaults to the first available AZ in the region."
  type        = string
  default     = null
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.42.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public API gateway subnet."
  type        = string
  default     = "10.42.1.0/24"
}

variable "private_subnet_cidr" {
  description = "CIDR block for private worker instances."
  type        = string
  default     = "10.42.10.0/24"
}

variable "allowed_http_cidr" {
  description = "CIDR allowed to reach the public API gateway over HTTP."
  type        = string
  default     = "0.0.0.0/0"
}

variable "allowed_ssh_cidr" {
  description = "CIDR allowed to SSH into the API gateway bastion."
  type        = string
  default     = "0.0.0.0/0"
}

variable "create_nat_gateway" {
  description = "Create a NAT gateway so private worker VMs can download packages and the model."
  type        = bool
  default     = true
}

variable "create_key_pair" {
  description = "Create an AWS EC2 key pair from public_key_path. Set false to use existing_key_name."
  type        = bool
  default     = true
}

variable "public_key_path" {
  description = "Path to the SSH public key used for EC2 access when create_key_pair is true."
  type        = string
  default     = "../.ssh/alchemyst-devops-key.pub"
}

variable "existing_key_name" {
  description = "Existing AWS EC2 key pair name when create_key_pair is false."
  type        = string
  default     = ""
}

variable "api_instance_type" {
  description = "EC2 instance type for the public API gateway."
  type        = string
  default     = "t3.micro"
}

variable "caller_instance_type" {
  description = "EC2 instance type for the private TypeScript caller worker and iii engine."
  type        = string
  default     = "t3.small"
}

variable "inference_instance_type" {
  description = "EC2 instance type for the private Python inference worker."
  type        = string
  default     = "t3.large"
}

variable "root_volume_size" {
  description = "Root EBS volume size in GiB for each EC2 instance."
  type        = number
  default     = 30
}
