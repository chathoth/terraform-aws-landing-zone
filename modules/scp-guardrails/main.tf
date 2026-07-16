# 4 representative guardrail SCPs. Deliberately not an exhaustive
# guardrail library - these tie directly to what
# terraform-aws-secure-baseline builds per-account, so a member
# account literally can't defeat its own baseline.

data "aws_iam_policy_document" "deny_leave_organization" {
  statement {
    sid       = "DenyLeaveOrganization"
    effect    = "Deny"
    actions   = ["organizations:LeaveOrganization"]
    resources = ["*"]
  }
}

resource "aws_organizations_policy" "deny_leave_organization" {
  name        = "deny-leave-organization"
  description = "Prevents any account from leaving the organization."
  type        = "SERVICE_CONTROL_POLICY"
  content     = data.aws_iam_policy_document.deny_leave_organization.json

  tags = var.tags
}

resource "aws_organizations_policy_attachment" "deny_leave_organization" {
  for_each = toset(var.target_ids)

  policy_id = aws_organizations_policy.deny_leave_organization.id
  target_id = each.value
}

# Ties directly to terraform-aws-secure-baseline's cloudtrail/config/
# guardduty/security-hub submodules - a member account can't turn off
# what the baseline turned on.
data "aws_iam_policy_document" "deny_disable_detective_controls" {
  statement {
    sid    = "DenyDisableDetectiveControls"
    effect = "Deny"
    actions = [
      "cloudtrail:StopLogging",
      "cloudtrail:DeleteTrail",
      "cloudtrail:UpdateTrail",
      "config:DeleteConfigurationRecorder",
      "config:StopConfigurationRecorder",
      "config:DeleteDeliveryChannel",
      "guardduty:DeleteDetector",
      "guardduty:DisassociateFromMasterAccount",
      "guardduty:UpdateDetector",
      "securityhub:DisableSecurityHub",
      "securityhub:DisassociateFromMasterAccount",
    ]
    resources = ["*"]
  }
}

resource "aws_organizations_policy" "deny_disable_detective_controls" {
  name        = "deny-disable-detective-controls"
  description = "Prevents disabling CloudTrail, Config, GuardDuty, or Security Hub."
  type        = "SERVICE_CONTROL_POLICY"
  content     = data.aws_iam_policy_document.deny_disable_detective_controls.json

  tags = var.tags
}

resource "aws_organizations_policy_attachment" "deny_disable_detective_controls" {
  for_each = toset(var.target_ids)

  policy_id = aws_organizations_policy.deny_disable_detective_controls.id
  target_id = each.value
}

# Standard AWS-documented MFA-enforcement pattern: deny everything
# except the minimal set of actions needed to actually set up MFA in
# the first place, when MFA isn't present. BoolIfExists is required
# here (not Bool) - without it, principals that never send the
# aws:MultiFactorAuthPresent key at all (most non-console/API calls)
# would incorrectly evaluate the condition as not matching and skip
# the deny entirely.
data "aws_iam_policy_document" "require_mfa_for_console" {
  statement {
    sid    = "DenyAllActionsWithoutMFA"
    effect = "Deny"
    not_actions = [
      "iam:CreateVirtualMFADevice",
      "iam:EnableMFADevice",
      "iam:GetUser",
      "iam:ListMFADevices",
      "iam:ListVirtualMFADevices",
      "iam:ResyncMFADevice",
      "sts:GetSessionToken",
    ]
    resources = ["*"]

    condition {
      test     = "BoolIfExists"
      variable = "aws:MultiFactorAuthPresent"
      values   = ["false"]
    }
  }
}

resource "aws_organizations_policy" "require_mfa_for_console" {
  name        = "require-mfa"
  description = "Denies almost all actions unless MFA is present, with an exception for MFA setup itself."
  type        = "SERVICE_CONTROL_POLICY"
  content     = data.aws_iam_policy_document.require_mfa_for_console.json

  tags = var.tags
}

resource "aws_organizations_policy_attachment" "require_mfa_for_console" {
  for_each = toset(var.target_ids)

  policy_id = aws_organizations_policy.require_mfa_for_console.id
  target_id = each.value
}

# A strict, simple version of the well-known "lock down root user"
# pattern. Real-world usage sometimes carves out narrow exceptions
# (e.g. initial billing setup) - kept strict here for clarity as a
# reference example.
data "aws_iam_policy_document" "restrict_root_user_actions" {
  statement {
    sid       = "DenyRootUserActions"
    effect    = "Deny"
    actions   = ["*"]
    resources = ["*"]

    condition {
      test     = "StringLike"
      variable = "aws:PrincipalArn"
      values   = ["arn:aws:iam::*:root"]
    }
  }
}

resource "aws_organizations_policy" "restrict_root_user_actions" {
  name        = "restrict-root-user"
  description = "Denies all actions taken as the root user."
  type        = "SERVICE_CONTROL_POLICY"
  content     = data.aws_iam_policy_document.restrict_root_user_actions.json

  tags = var.tags
}

resource "aws_organizations_policy_attachment" "restrict_root_user_actions" {
  for_each = toset(var.target_ids)

  policy_id = aws_organizations_policy.restrict_root_user_actions.id
  target_id = each.value
}
