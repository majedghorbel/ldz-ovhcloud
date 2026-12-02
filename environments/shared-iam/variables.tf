variable "ovh_endpoint" {
  description = "OVHcloud API endpoint"
  type        = string
  default     = "ovh-eu"
}

variable "user_passwords" {
  description = "Initial passwords for newly created IAM users, keyed by login"
  type        = map(string)
  sensitive   = true
  default     = {}
}