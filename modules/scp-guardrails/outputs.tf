output "deny_leave_organization_policy_id" {
  description = "ID of the deny-leave-organization SCP."
  value       = aws_organizations_policy.deny_leave_organization.id
}

output "deny_disable_detective_controls_policy_id" {
  description = "ID of the deny-disable-detective-controls SCP."
  value       = aws_organizations_policy.deny_disable_detective_controls.id
}

output "require_mfa_policy_id" {
  description = "ID of the require-mfa SCP."
  value       = aws_organizations_policy.require_mfa_for_console.id
}

output "restrict_root_user_policy_id" {
  description = "ID of the restrict-root-user SCP."
  value       = aws_organizations_policy.restrict_root_user_actions.id
}
