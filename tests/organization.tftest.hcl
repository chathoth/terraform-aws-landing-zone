# aws_organizations_organization.roots is AWS-computed and comes back
# as an EMPTY list under the mocked provider by default (even with
# command = apply) - that breaks the module's own OU resources, which
# index into it (roots[0].id) to get their parent_id. override_resource
# supplies a realistic non-empty value.
mock_provider "aws" {
  override_resource {
    target = aws_organizations_organization.this
    values = {
      id  = "o-exampleorgid"
      arn = "arn:aws:organizations::123456789012:organization/o-exampleorgid"
      roots = [
        {
          id   = "r-exampleroot"
          name = "Root"
          arn  = "arn:aws:organizations::123456789012:root/o-exampleorgid/r-exampleroot"
          policy_types = [
            {
              type   = "SERVICE_CONTROL_POLICY"
              status = "ENABLED"
            }
          ]
        }
      ]
    }
  }
}

run "creates_three_ous" {
  # aws_organizations_organization.roots is AWS-computed, not knowable
  # at plan time under a mocked provider - apply is still fully
  # mocked, no real AWS call happens.
  command = apply

  module {
    source = "./modules/organization"
  }

  assert {
    condition     = aws_organizations_organizational_unit.security.name == "Security"
    error_message = "expected an OU named Security"
  }

  assert {
    condition     = aws_organizations_organizational_unit.infrastructure.name == "Infrastructure"
    error_message = "expected an OU named Infrastructure"
  }

  assert {
    condition     = aws_organizations_organizational_unit.workloads.name == "Workloads"
    error_message = "expected an OU named Workloads"
  }
}

run "enables_scp_policy_type" {
  command = plan

  module {
    source = "./modules/organization"
  }

  assert {
    condition     = contains(aws_organizations_organization.this.enabled_policy_types, "SERVICE_CONTROL_POLICY")
    error_message = "SCPs must be enabled - without this, the scp-guardrails module has nothing to attach to"
  }
}
