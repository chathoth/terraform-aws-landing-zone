terraform {
  required_version = ">= 1.7.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.40"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

module "landing_zone" {
  source = "../.."

  feature_set = "ALL"

  enable_control_tower   = true
  governed_regions       = ["us-east-1", "us-west-2"]
  log_archive_account_id = "111111111111"
  audit_account_id       = "222222222222"

  enable_identity_center = true
  permission_sets = {
    admin = {
      name                = "AdministratorAccess"
      description         = "Full administrative access."
      managed_policy_arns = ["arn:aws:iam::aws:policy/AdministratorAccess"]
    }
    readonly = {
      name                = "ReadOnlyAccess"
      description         = "Read-only access for auditors."
      managed_policy_arns = ["arn:aws:iam::aws:policy/ReadOnlyAccess"]
    }
  }
  assignments = [
    {
      permission_set_key = "admin"
      principal_type     = "GROUP"
      principal_id       = "00000000-0000-0000-0000-000000000000"
      target_account_id  = "333333333333"
    }
  ]

  tags = {
    Project = "terraform-aws-landing-zone"
  }
}
