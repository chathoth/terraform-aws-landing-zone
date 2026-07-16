# IAM Identity Center's SSO instance can't be CREATED by Terraform at
# all - enabling Identity Center for an organization is a one-time,
# manual console step. This module only manages permission
# sets/assignments against an instance that already exists, read here
# via a data source. Applying this against an account with Identity
# Center not yet enabled will fail at this data source, not later -
# that's a real prerequisite, not a bug.
data "aws_ssoadmin_instances" "this" {}

resource "aws_ssoadmin_permission_set" "this" {
  for_each = var.permission_sets

  name             = each.value.name
  description      = each.value.description
  instance_arn     = tolist(data.aws_ssoadmin_instances.this.arns)[0]
  session_duration = each.value.session_duration
}

resource "aws_ssoadmin_managed_policy_attachment" "this" {
  for_each = {
    for pair in flatten([
      for key, ps in var.permission_sets : [
        for policy_arn in ps.managed_policy_arns : {
          key        = "${key}-${policy_arn}"
          ps_key     = key
          policy_arn = policy_arn
        }
      ]
    ]) : pair.key => pair
  }

  instance_arn       = tolist(data.aws_ssoadmin_instances.this.arns)[0]
  managed_policy_arn = each.value.policy_arn
  permission_set_arn = aws_ssoadmin_permission_set.this[each.value.ps_key].arn
}

resource "aws_ssoadmin_account_assignment" "this" {
  for_each = {
    for a in var.assignments : "${a.permission_set_key}-${a.principal_id}-${a.target_account_id}" => a
  }

  instance_arn       = tolist(data.aws_ssoadmin_instances.this.arns)[0]
  permission_set_arn = aws_ssoadmin_permission_set.this[each.value.permission_set_key].arn

  principal_id   = each.value.principal_id
  principal_type = each.value.principal_type

  target_id   = each.value.target_account_id
  target_type = "AWS_ACCOUNT"
}
