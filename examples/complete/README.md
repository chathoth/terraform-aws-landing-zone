# Complete example

Calls the root module with every submodule enabled - organization +
OUs + SCPs always on, plus Control Tower and Identity Center turned
on (both off by default in the root module) so `checkov`/`tflint`/
`terraform validate` all exercise every resource in this repo.

```bash
cd examples/complete
terraform init
terraform validate
```

Not intended to be `terraform apply`'d - `log_archive_account_id`,
`audit_account_id`, and the Identity Center principal/account IDs are
placeholder values. See the root README's "Known limitations" section
for why Control Tower and Identity Center specifically can't be
verified beyond static analysis from this repo.
