variable "governed_regions" {
  description = "AWS regions Control Tower governs."
  type        = list(string)
  default     = ["us-east-1"]
}

variable "landing_zone_version" {
  description = "Control Tower landing zone manifest version."
  type        = string
  default     = "3.3"
}

variable "security_ou_name" {
  description = "Name of the Security OU Control Tower manages."
  type        = string
  default     = "Security"
}

variable "sandbox_ou_name" {
  description = "Name of the Sandbox OU Control Tower manages."
  type        = string
  default     = "Sandbox"
}

variable "log_archive_account_id" {
  description = "Account ID of the pre-existing Log Archive account. Control Tower's landing zone setup expects an existing account here, not one it creates itself as part of this resource."
  type        = string
}

variable "audit_account_id" {
  description = "Account ID of the pre-existing Audit (security tooling) account."
  type        = string
}

variable "log_retention_days" {
  description = "Retention for the centralized logging and access logging buckets."
  type        = number
  default     = 365
}

variable "tags" {
  description = "Tags applied to the landing zone."
  type        = map(string)
  default     = {}
}
