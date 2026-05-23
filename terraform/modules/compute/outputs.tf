output "api_instance_id" {
  description = "API gateway EC2 instance ID."
  value       = aws_instance.api_gateway.id
}

output "caller_instance_id" {
  description = "Caller worker EC2 instance ID."
  value       = aws_instance.caller_worker.id
}

output "inference_instance_id" {
  description = "Inference worker EC2 instance ID."
  value       = aws_instance.inference_worker.id
}

output "api_public_ip" {
  description = "API gateway public IPv4 address."
  value       = aws_instance.api_gateway.public_ip
}

output "api_private_ip" {
  description = "API gateway private IPv4 address."
  value       = aws_instance.api_gateway.private_ip
}

output "caller_private_ip" {
  description = "Caller worker private IPv4 address."
  value       = aws_instance.caller_worker.private_ip
}

output "inference_private_ip" {
  description = "Inference worker private IPv4 address."
  value       = aws_instance.inference_worker.private_ip
}
