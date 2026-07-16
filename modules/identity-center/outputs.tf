output "permission_set_arns" {
  description = "Map of permission set key to its ARN."
  value       = { for k, ps in aws_ssoadmin_permission_set.this : k => ps.arn }
}

output "sso_instance_arn" {
  description = "ARN of the existing IAM Identity Center instance these resources are managed against."
  value       = tolist(data.aws_ssoadmin_instances.this.arns)[0]
}
