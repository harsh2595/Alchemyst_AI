variable "name_prefix" {
  description = "Name prefix for EC2 instances."
  type        = string
}

variable "ami_id" {
  description = "AMI ID for EC2 instances."
  type        = string
}

variable "key_name" {
  description = "EC2 key pair name."
  type        = string
}

variable "public_subnet_id" {
  description = "Public subnet ID for API gateway."
  type        = string
}

variable "private_subnet_id" {
  description = "Private subnet ID for worker instances."
  type        = string
}

variable "api_security_group_id" {
  description = "API gateway security group ID."
  type        = string
}

variable "caller_security_group_id" {
  description = "Caller worker security group ID."
  type        = string
}

variable "inference_security_group_id" {
  description = "Inference worker security group ID."
  type        = string
}

variable "api_instance_type" {
  description = "API gateway EC2 type."
  type        = string
}

variable "caller_instance_type" {
  description = "Caller worker EC2 type."
  type        = string
}

variable "inference_instance_type" {
  description = "Inference worker EC2 type."
  type        = string
}

variable "root_volume_size" {
  description = "Root volume size in GiB."
  type        = number
}

variable "tags" {
  description = "Common resource tags."
  type        = map(string)
  default     = {}
}
