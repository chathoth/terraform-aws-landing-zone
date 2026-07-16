output "organization_id" {
  description = "ID of the AWS Organization."
  value       = module.organization.organization_id
}

output "security_ou_id" {
  description = "ID of the Security OU."
  value       = module.organization.security_ou_id
}

output "infrastructure_ou_id" {
  description = "ID of the Infrastructure OU."
  value       = module.organization.infrastructure_ou_id
}

output "workloads_ou_id" {
  description = "ID of the Workloads OU."
  value       = module.organization.workloads_ou_id
}

output "control_tower_landing_zone_arn" {
  description = "ARN of the Control Tower landing zone, if enabled."
  value       = var.enable_control_tower ? module.control_tower[0].landing_zone_arn : null
}

output "identity_center_permission_set_arns" {
  description = "Map of permission set key to ARN, if Identity Center is enabled."
  value       = var.enable_identity_center ? module.identity_center[0].permission_set_arns : null
}
