# Enables SCPs (feature_set = ALL is required for SERVICE_CONTROL_POLICY).
# This resource is a singleton per AWS account - only the management
# account of a brand-new (or existing) organization can create it, and
# there's exactly one per organization.
resource "aws_organizations_organization" "this" {
  feature_set = var.feature_set

  enabled_policy_types = [
    "SERVICE_CONTROL_POLICY",
  ]
}

# Standard 3-OU starting split: Security (log archive, audit, security
# tooling accounts), Infrastructure (shared networking/platform
# accounts), Workloads (application accounts - what
# terraform-aws-secure-baseline gets applied inside).
resource "aws_organizations_organizational_unit" "security" {
  name      = "Security"
  parent_id = aws_organizations_organization.this.roots[0].id

  tags = var.tags
}

resource "aws_organizations_organizational_unit" "infrastructure" {
  name      = "Infrastructure"
  parent_id = aws_organizations_organization.this.roots[0].id

  tags = var.tags
}

resource "aws_organizations_organizational_unit" "workloads" {
  name      = "Workloads"
  parent_id = aws_organizations_organization.this.roots[0].id

  tags = var.tags
}
