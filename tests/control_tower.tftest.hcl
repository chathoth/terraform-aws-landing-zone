mock_provider "aws" {}

run "manifest_includes_governed_regions_and_accounts" {
  # manifest_json is built entirely from directly-configured variables
  # (jsonencode of a local, not an AWS-computed value), so it's
  # knowable at plan time without any override.
  command = plan

  module {
    source = "./modules/control-tower"
  }

  variables {
    governed_regions       = ["us-east-1", "us-west-2"]
    log_archive_account_id = "111111111111"
    audit_account_id       = "222222222222"
  }

  assert {
    condition     = strcontains(aws_controltower_landing_zone.this.manifest_json, "us-west-2")
    error_message = "manifest should include every governed region"
  }

  assert {
    condition     = strcontains(aws_controltower_landing_zone.this.manifest_json, "222222222222")
    error_message = "manifest should reference the audit account ID"
  }

  assert {
    condition     = strcontains(aws_controltower_landing_zone.this.manifest_json, "111111111111")
    error_message = "manifest should reference the log archive account ID"
  }
}
