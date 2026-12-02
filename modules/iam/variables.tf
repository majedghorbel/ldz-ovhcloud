variable "group_description" {
  description = "OVHcloud IAM group description"
  type        = string
  default     = "DevOps administrators"
}

variable "group_members" {
  description = "IAM groups and their assigned existing or Terraform-created users"
  type = list(object({
    name        = string
    description = optional(string)
    users = list(object({
      username    = string
      email       = string
      create      = optional(bool, false)
      description = optional(string)
    }))
  }))

  validation {
    condition = (
      length(var.group_members) > 0 &&
      length(distinct([for group in var.group_members : group.name])) == length(var.group_members) &&
      contains([for group in var.group_members : group.name], "npsiovh_DevOps_Groupe") &&
      length(distinct(flatten([
        for group in var.group_members : [
          for user in group.users : jsonencode([group.name, user.username])
        ]
        ]))) == length(flatten([
        for group in var.group_members : [
          for user in group.users : jsonencode([group.name, user.username])
        ]
      ])) &&
      length(flatten([
        for group in var.group_members : [for user in group.users : user.username]
      ])) > 0 &&
      alltrue([
        for group in var.group_members : trimspace(group.name) != "" &&
        alltrue([
          for user in group.users : trimspace(user.username) != "" && trimspace(user.email) != ""
        ])
      ]) &&
      alltrue([
        for username in distinct(flatten([
          for group in var.group_members : [for user in group.users : user.username]
          ])) : length(distinct(flatten([
            for group in var.group_members : [
              for user in group.users : user.email if user.username == username
            ]
        ]))) == 1
      ]) &&
      alltrue([
        for username in distinct(flatten([
          for group in var.group_members : [for user in group.users : user.username]
          ])) : length(distinct(flatten([
            for group in var.group_members : [
              for user in group.users : tostring(user.create) if user.username == username
            ]
        ]))) == 1
      ])
    )

    error_message = "group_members must include npsiovh_DevOps_Groupe, contain uniquely named groups and non-empty usernames/emails, use the same email for a username across groups, and use a consistent create flag for each user."
  }
}

variable "ovh_endpoint" {
  description = "OVHcloud API endpoint alias used by the membership helper"
  type        = string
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

variable "user_description" {
  description = "IAM user description"
  type        = string
  default     = "DevOps administrator"
}

variable "user_passwords" {
  description = "Initial passwords for newly created IAM users, keyed by login"
  type        = map(string)
  sensitive   = true
  default     = {}
}