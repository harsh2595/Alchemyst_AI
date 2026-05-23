output "api_public_ip" {
  description = "Public IPv4 address of the API gateway."
  value       = module.compute.api_public_ip
}

output "api_url" {
  description = "Public URL for the JSON inference API."
  value       = "http://${module.compute.api_public_ip}"
}

output "api_gateway_private_ip" {
  description = "Private IPv4 address of the API gateway."
  value       = module.compute.api_private_ip
}

output "caller_private_ip" {
  description = "Private IPv4 address of the caller worker."
  value       = module.compute.caller_private_ip
}

output "inference_private_ip" {
  description = "Private IPv4 address of the inference worker."
  value       = module.compute.inference_private_ip
}

output "ssh_bastion_command" {
  description = "SSH command for the public API gateway/bastion."
  value       = "ssh -i ../.ssh/alchemyst-devops-key ubuntu@${module.compute.api_public_ip}"
}

output "key_name" {
  description = "EC2 key pair name used by the instances."
  value       = local.effective_key_name
}
