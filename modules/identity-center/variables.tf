variable "permission_sets" {
  description = "Map of permission sets to create. Key is a short local identifier used to reference the set in var.assignments."
  type = map(object({
    name                = string
    description         = string
    session_duration    = optional(string, "PT1H")
    managed_policy_arns = list(string)
  }))
}

variable "assignments" {
  description = "Account assignments binding a permission set to a principal (user or group) on a target account."
  type = list(object({
    permission_set_key = string
    principal_type     = string
    principal_id       = string
    target_account_id  = string
  }))
  default = []

  validation {
    condition     = alltrue([for a in var.assignments : contains(["USER", "GROUP"], a.principal_type)])
    error_message = "each assignment's principal_type must be USER or GROUP."
  }
}
