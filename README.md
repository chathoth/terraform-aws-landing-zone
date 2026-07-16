# terraform-aws-landing-zone

The org-level counterpart to
[`terraform-aws-secure-baseline`](https://github.com/chathoth/terraform-aws-secure-baseline).
That repo is deliberately account-level only (VPC, S3, IAM, detective
controls - applied once per AWS account). This repo is everything
above that: AWS Organizations, Service Control Policy guardrails,
Control Tower, and IAM Identity Center - the management-account, org-wide
layer that a fleet of `terraform-aws-secure-baseline` accounts sits
underneath.

```text
              terraform-aws-landing-zone (this repo)
              Organizations, OUs, SCPs, Control Tower, Identity Center
                              │
        ┌─────────────────────┼─────────────────────┐
        ▼                     ▼                     ▼
  Security OU          Infrastructure OU       Workloads OU
        │                     │                     │
        ▼                     ▼                     ▼
  terraform-aws-secure-baseline (one instance per AWS account)
```

## Why this is a separate repo, not more submodules in the last one

Organizations, Control Tower, SCPs, and Identity Center are **org-wide,
management-account, largely singleton** resources - an organization
has exactly one of each. That's fundamentally different from
account-level resources meant to be applied repeatedly, once per
account. Mixing the two would be bad Terraform practice.

## Verification approach: static only, no real AWS

Same principle as `terraform-aws-secure-baseline`, for the same
reason: the only AWS credentials on this machine belong to a client
account, so nothing here ever runs `terraform apply` against real
AWS. Verification is entirely static - `terraform validate`, `tflint`,
`checkov`, and `terraform test` with `mock_provider "aws"`.

## Structure

```
terraform-aws-landing-zone/
  main.tf, variables.tf, outputs.tf, versions.tf
  modules/
    organization/        # aws_organizations_organization + 3 OUs: Security, Infrastructure, Workloads
    scp-guardrails/        # 4 SCPs attached to those OUs
    control-tower/           # reference-only - see Known limitations
    identity-center/           # permission sets + assignments against an EXISTING SSO instance
  examples/complete/           # every submodule enabled, what CI validates against
  tests/                         # terraform test, one file per submodule, mock_provider throughout
```

`organization` and `scp-guardrails` are always on. `control-tower` and
`identity-center` are off by default (`var.enable_control_tower`,
`var.enable_identity_center`) - see below for why.

## The 4 SCP guardrails

Chosen to tie directly back to `terraform-aws-secure-baseline`: a
member account literally can't defeat its own baseline.

| SCP | Denies |
|---|---|
| `deny-leave-organization` | `organizations:LeaveOrganization` |
| `deny-disable-detective-controls` | Stopping/deleting CloudTrail, Config, GuardDuty, Security Hub - exactly what `terraform-aws-secure-baseline` turns on |
| `require-mfa` | Nearly everything, unless `aws:MultiFactorAuthPresent` is true (with a carved-out exception for setting up MFA itself) |
| `restrict-root-user` | All actions taken as the root user |

All 4 attach to the Security, Infrastructure, and Workloads OUs by
default (`var.target_ids` in `scp-guardrails` is caller-controlled).

## Known limitations (stated plainly, not buried)

**AWS Control Tower** can only be meaningfully deployed once, onto a
brand-new AWS Organization with zero existing member accounts - it
isn't a repeatable "apply N of these" module the way VPC/S3 are.
`modules/control-tower` is real, idiomatic Terraform - it validates,
lints, and has a passing `terraform test` - but it has never been, and
can't be from this machine, applied against a real AWS Organization.
Treat it as a documented starting point, not a verified one. The
manifest schema follows AWS's published Control Tower Landing Zone
structure as of when this was written; that schema has changed across
landing zone versions before, so verify it against current AWS
documentation before any real use.

**IAM Identity Center's SSO instance can't be created by Terraform at
all.** Enabling Identity Center is a one-time, manual console step.
`modules/identity-center` only manages permission sets and account
assignments against an instance that already exists (read via
`data "aws_ssoadmin_instances"`). Applying this against an account
where Identity Center isn't yet enabled fails at that data source -
that's a real prerequisite, not a bug.

## Usage

```hcl
module "landing_zone" {
  source = "github.com/chathoth/terraform-aws-landing-zone"

  feature_set = "ALL"

  # Control Tower and Identity Center default to off - see Known limitations
  enable_control_tower   = false
  enable_identity_center = false

  tags = {
    Project = "landing-zone"
  }
}
```

## Real verification output

**`terraform validate`** (root and `examples/complete`, the latter with Control Tower + Identity Center both enabled):
```
Success! The configuration is valid.
```

**`tflint --recursive`** (AWS ruleset, root + 4 submodules):
```
(no output - zero findings)
```

**`checkov -d .`**:
```
Passed checks: 47, Failed checks: 0, Skipped checks: 0
```
Clean on the first real run - no `#checkov:skip` needed anywhere in
this repo, unlike `terraform-aws-secure-baseline` which needed several
documented, justified skips.

**`terraform test`** (7 assertions across 4 test files, `mock_provider "aws"`, zero AWS credentials used):
```
tests/control_tower.tftest.hcl... pass
  run "manifest_includes_governed_regions_and_accounts"... pass
tests/identity_center.tftest.hcl... pass
  run "creates_permission_set_and_assignment"... pass
  run "rejects_invalid_principal_type"... pass
tests/organization.tftest.hcl... pass
  run "creates_three_ous"... pass
  run "enables_scp_policy_type"... pass
tests/scp_guardrails.tftest.hcl... pass
  run "creates_four_policies_attached_to_all_targets"... pass
  run "rejects_empty_target_ids"... pass

Success! 7 passed, 0 failed.
```

## Another real mock_provider lesson found while building this

`aws_organizations_organization.roots` is AWS-computed (a list of
root objects) - under `mock_provider`, it comes back as an **empty
list by default**, even with `command = apply`. That's a harder
failure than the earlier "unknown at plan time" cases from
`terraform-aws-secure-baseline`: it breaks the module's *own*
resources (`aws_organizations_organizational_unit.security` indexes
into `roots[0].id` to get its `parent_id`), not just a test assertion.
Fixed with `override_resource` supplying a realistic non-empty `roots`
value - see `tests/organization.tftest.hcl`.

## License

MIT
