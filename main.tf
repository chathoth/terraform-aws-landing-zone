module "organization" {
  source = "./modules/organization"

  feature_set = var.feature_set
  tags        = var.tags
}

module "scp_guardrails" {
  source = "./modules/scp-guardrails"

  target_ids = [
    module.organization.security_ou_id,
    module.organization.infrastructure_ou_id,
    module.organization.workloads_ou_id,
  ]
  tags = var.tags
}

module "control_tower" {
  count  = var.enable_control_tower ? 1 : 0
  source = "./modules/control-tower"

  governed_regions       = var.governed_regions
  log_archive_account_id = var.log_archive_account_id
  audit_account_id       = var.audit_account_id
  tags                   = var.tags
}

module "identity_center" {
  count  = var.enable_identity_center ? 1 : 0
  source = "./modules/identity-center"

  permission_sets = var.permission_sets
  assignments     = var.assignments
}
