# See terraform-aws-secure-baseline's tests for why this override is
# needed - data.aws_ssoadmin_instances is AWS-computed (it looks up an
# existing instance), so under a mocked provider its "arns" would
# otherwise be an empty/unrealistic list, breaking the tolist(...)[0]
# lookup every resource in this module depends on.
mock_provider "aws" {
  override_data {
    target = data.aws_ssoadmin_instances.this
    values = {
      arns               = ["arn:aws:sso:::instance/ssoins-1234567890abcdef"]
      identity_store_ids = ["d-1234567890"]
    }
  }
}

run "creates_permission_set_and_assignment" {
  command = plan

  module {
    source = "./modules/identity-center"
  }

  variables {
    permission_sets = {
      admin = {
        name                = "AdministratorAccess"
        description         = "Full administrative access."
        managed_policy_arns = ["arn:aws:iam::aws:policy/AdministratorAccess"]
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
  }

  assert {
    condition     = aws_ssoadmin_permission_set.this["admin"].name == "AdministratorAccess"
    error_message = "expected the admin permission set to be named AdministratorAccess"
  }

  assert {
    condition     = length(aws_ssoadmin_account_assignment.this) == 1
    error_message = "expected exactly 1 account assignment"
  }
}

run "rejects_invalid_principal_type" {
  command = plan

  module {
    source = "./modules/identity-center"
  }

  variables {
    permission_sets = {
      admin = {
        name                = "AdministratorAccess"
        description         = "Full administrative access."
        managed_policy_arns = []
      }
    }
    assignments = [
      {
        permission_set_key = "admin"
        principal_type     = "ROBOT"
        principal_id       = "x"
        target_account_id  = "333333333333"
      }
    ]
  }

  expect_failures = [
    var.assignments,
  ]
}
