variable "feature_set" {
  description = "AWS Organizations feature set. ALL is required for SCPs to work."
  type        = string
  default     = "ALL"
}

variable "tags" {
  description = "Tags applied across the landing zone's resources (where the resource type supports tags)."
  type        = map(string)
  default     = {}
}

# --- Control Tower (off by default - see README's Known limitations) ---

variable "enable_control_tower" {
  description = "Enable the Control Tower submodule. Off by default - it's a singleton, reference-only resource, not something to enable casually."
  type        = bool
  default     = false
}

variable "governed_regions" {
  description = "AWS regions Control Tower governs. Only used if enable_control_tower is true."
  type        = list(string)
  default     = ["us-east-1"]
}

variable "log_archive_account_id" {
  description = "Account ID of the pre-existing Log Archive account. Required if enable_control_tower is true."
  type        = string
  default     = ""
}

variable "audit_account_id" {
  description = "Account ID of the pre-existing Audit account. Required if enable_control_tower is true."
  type        = string
  default     = ""
}

# --- IAM Identity Center (off by default - requires an existing SSO instance) ---

variable "enable_identity_center" {
  description = "Enable the Identity Center submodule. Off by default - requires IAM Identity Center to already be enabled via the AWS console first."
  type        = bool
  default     = false
}

variable "permission_sets" {
  description = "Map of permission sets to create. Only used if enable_identity_center is true."
  type = map(object({
    name                = string
    description         = string
    session_duration    = optional(string, "PT1H")
    managed_policy_arns = list(string)
  }))
  default = {}
}

variable "assignments" {
  description = "Account assignments binding a permission set to a principal. Only used if enable_identity_center is true."
  type = list(object({
    permission_set_key = string
    principal_type     = string
    principal_id       = string
    target_account_id  = string
  }))
  default = []
}
