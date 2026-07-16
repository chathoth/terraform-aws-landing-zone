# Same lesson as terraform-aws-secure-baseline: the mocked provider
# can't compute aws_iam_policy_document's real JSON, which breaks
# aws_organizations_policy's own JSON syntax validation on its
# "content" argument. Each of the 4 SCP data sources needs a realistic
# override.
mock_provider "aws" {
  override_data {
    target = data.aws_iam_policy_document.deny_leave_organization
    values = {
      json = jsonencode({
        Version   = "2012-10-17"
        Statement = [{ Sid = "DenyLeaveOrganization", Effect = "Deny", Action = "organizations:LeaveOrganization", Resource = "*" }]
      })
    }
  }

  override_data {
    target = data.aws_iam_policy_document.deny_disable_detective_controls
    values = {
      json = jsonencode({
        Version   = "2012-10-17"
        Statement = [{ Sid = "DenyDisableDetectiveControls", Effect = "Deny", Action = ["cloudtrail:StopLogging"], Resource = "*" }]
      })
    }
  }

  override_data {
    target = data.aws_iam_policy_document.require_mfa_for_console
    values = {
      json = jsonencode({
        Version = "2012-10-17"
        Statement = [{
          Sid       = "DenyAllActionsWithoutMFA", Effect = "Deny", NotAction = ["iam:CreateVirtualMFADevice"], Resource = "*"
          Condition = { BoolIfExists = { "aws:MultiFactorAuthPresent" = "false" } }
        }]
      })
    }
  }

  override_data {
    target = data.aws_iam_policy_document.restrict_root_user_actions
    values = {
      json = jsonencode({
        Version = "2012-10-17"
        Statement = [{
          Sid       = "DenyRootUserActions", Effect = "Deny", Action = "*", Resource = "*"
          Condition = { StringLike = { "aws:PrincipalArn" = "arn:aws:iam::*:root" } }
        }]
      })
    }
  }
}

run "creates_four_policies_attached_to_all_targets" {
  command = plan

  module {
    source = "./modules/scp-guardrails"
  }

  variables {
    target_ids = ["ou-root-security", "ou-root-infra", "ou-root-workloads"]
  }

  assert {
    condition     = aws_organizations_policy.deny_leave_organization.type == "SERVICE_CONTROL_POLICY"
    error_message = "expected an SCP-type policy"
  }

  assert {
    condition     = length(aws_organizations_policy_attachment.deny_leave_organization) == 3
    error_message = "expected the deny-leave-organization SCP attached to all 3 target OUs"
  }

  assert {
    condition     = length(aws_organizations_policy_attachment.deny_disable_detective_controls) == 3
    error_message = "expected the deny-disable-detective-controls SCP attached to all 3 target OUs"
  }

  assert {
    condition     = length(aws_organizations_policy_attachment.require_mfa_for_console) == 3
    error_message = "expected the require-mfa SCP attached to all 3 target OUs"
  }

  assert {
    condition     = length(aws_organizations_policy_attachment.restrict_root_user_actions) == 3
    error_message = "expected the restrict-root-user SCP attached to all 3 target OUs"
  }
}

run "rejects_empty_target_ids" {
  command = plan

  module {
    source = "./modules/scp-guardrails"
  }

  variables {
    target_ids = []
  }

  expect_failures = [
    var.target_ids,
  ]
}
