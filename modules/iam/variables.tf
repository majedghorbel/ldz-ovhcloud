variable "group_name" {
  description = "OVHcloud IAM group name"
  type        = string
}

variable "group_description" {
  description = "OVHcloud IAM group description"
  type        = string
  default     = "DevOps administrators"
}

variable "group_role" {
  description = "OVHcloud IAM group role"
  type        = string
  default     = "REGULAR"

  validation {
    condition = contains(
      ["ADMIN", "REGULAR", "UNPRIVILEGED", "NONE"],
      var.group_role
    )

    error_message = "group_role must be ADMIN, REGULAR, UNPRIVILEGED or NONE."
  }
}

variable "user_login" {
  description = "IAM login suffix"
  type        = string
}

variable "user_email" {
  description = "IAM user's email"
  type        = string
}

variable "user_password" {
  description = "Initial IAM user password"
  type        = string
  sensitive   = true
}

variable "user_description" {
  description = "IAM user description"
  type        = string
  default     = "DevOps administrator"
}