variable "feature_set" {
  description = "AWS Organizations feature set. ALL is required for SCPs to work."
  type        = string
  default     = "ALL"

  validation {
    condition     = contains(["ALL", "CONSOLIDATED_BILLING"], var.feature_set)
    error_message = "feature_set must be ALL or CONSOLIDATED_BILLING."
  }
}

variable "tags" {
  description = "Tags applied to the organizational units (the organization resource itself doesn't support tags)."
  type        = map(string)
  default     = {}
}
