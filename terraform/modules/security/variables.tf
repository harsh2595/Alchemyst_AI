variable "name_prefix" {
  description = "Name prefix for security groups."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID."
  type        = string
}

variable "allowed_http_cidr" {
  description = "CIDR allowed to reach the public API gateway over HTTP."
  type        = string
}

variable "allowed_ssh_cidr" {
  description = "CIDR allowed to SSH into the public API gateway."
  type        = string
}

variable "tags" {
  description = "Common resource tags."
  type        = map(string)
  default     = {}
}
