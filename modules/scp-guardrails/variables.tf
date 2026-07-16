variable "target_ids" {
  description = "OU (or account) IDs to attach all 4 guardrail SCPs to."
  type        = list(string)

  validation {
    condition     = length(var.target_ids) > 0
    error_message = "target_ids must not be empty - SCPs with nothing attached enforce nothing."
  }
}

variable "tags" {
  description = "Tags applied to the SCP policies."
  type        = map(string)
  default     = {}
}
