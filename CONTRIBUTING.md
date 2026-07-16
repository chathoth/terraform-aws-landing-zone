# Contributing

Issues and PRs are welcome. Same discipline as `terraform-aws-secure-baseline`:

## Verify before claiming

- `terraform fmt -check -recursive`
- `terraform validate` (root and `examples/complete`)
- `tflint --recursive`
- `checkov -d .`
- `terraform test`

The CI workflow (`.github/workflows/ci.yml`) runs the same checks -
run them locally before opening a PR.

## No real AWS in tests or CI

Verified entirely statically - no `terraform apply` against a real AWS
account, ever. `terraform test` uses `mock_provider` throughout.
Several data sources and computed attributes in this repo
(`aws_organizations_organization.roots`, `data.aws_ssoadmin_instances`,
the `aws_iam_policy_document` outputs feeding the SCPs) need
`override_data`/`override_resource` blocks to get realistic mocked
values - see the top of each `tests/*.tftest.hcl` file for why. If you
add a resource that consumes another resource's or data source's
computed output, check whether it needs the same treatment.

## Be honest about what can't be verified

`modules/control-tower` and `modules/identity-center` have real,
structural limitations documented in the root README (Control Tower's
singleton nature, Identity Center's instance-must-already-exist
requirement). If you extend either module, keep documenting what's
actually been checked versus what's structurally-correct-but-unverified
- don't quietly imply more confidence than the verification actually
supports.

## Module structure

Each submodule under `modules/` has its own `versions.tf`,
`variables.tf`, `main.tf`, `outputs.tf`, and a corresponding
`tests/*.tftest.hcl` file. New submodules should follow the same shape.
