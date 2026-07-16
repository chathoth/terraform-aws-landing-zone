# REFERENCE ONLY - see the root README's "Known limitations" section.
#
# AWS Control Tower's landing zone is a singleton: an AWS Organization
# can have exactly one, it's normally set up once by hand or via a
# single careful apply, and it can't be meaningfully re-applied or
# torn down/recreated for testing the way the rest of this repo's
# resources can. This module is structurally correct Terraform (it
# validates and lints cleanly, and has a terraform test using a mocked
# provider) but has never been - and can't be, from this machine -
# applied against a real AWS Organization. Treat it as a documented
# starting point, not a verified one.
#
# The manifest schema below follows AWS's published Control Tower
# Landing Zone manifest structure as of when this was written; AWS has
# changed this schema across landing zone versions before, so verify
# it against current AWS documentation before any real use.
locals {
  manifest = {
    governedRegions = var.governed_regions
    organizationStructure = {
      security = {
        name = var.security_ou_name
      }
      sandbox = {
        name = var.sandbox_ou_name
      }
    }
    centralizedLogging = {
      accountId = var.log_archive_account_id
      configurations = {
        loggingBucket = {
          retentionDays = var.log_retention_days
        }
        accessLoggingBucket = {
          retentionDays = var.log_retention_days
        }
      }
      enabled = true
    }
    securityRoles = {
      accountId = var.audit_account_id
    }
    accessManagement = {
      enabled = true
    }
  }
}

resource "aws_controltower_landing_zone" "this" {
  manifest_json = jsonencode(local.manifest)
  version       = var.landing_zone_version

  tags = var.tags
}
