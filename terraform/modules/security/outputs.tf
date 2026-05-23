output "api_security_group_id" {
  description = "API gateway security group ID."
  value       = aws_security_group.api.id
}

output "caller_security_group_id" {
  description = "Caller worker security group ID."
  value       = aws_security_group.caller.id
}

output "inference_security_group_id" {
  description = "Inference worker security group ID."
  value       = aws_security_group.inference.id
}
