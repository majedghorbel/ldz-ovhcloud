variable "ovh_subsidiary" {
  description = "OVHcloud subsidiary"
  type        = string
  default     = "fr"
}

variable "project_name" {
  description = "Public Cloud project description/name"
  type        = string
  default     = "SiteInstitutionnel Dev"
}

variable "vrack_name" {
  description = "vRack name"
  type        = string
  default     = "SiteInstitutionnel-vRack"
}

variable "vrack_description" {
  description = "vRack description"
  type        = string
  default     = "vRack for SiteInstitutionnel environments"
}

variable "payment_mean" {
  description = "OVHcloud payment mean"
  type        = string
  default     = "default-payment-mean"
}

variable "project_plan_code" {
  description = "Public Cloud project plan code"
  type        = string
  default     = "project.2018"
}

variable "project_plan_duration" {
  description = "Public Cloud project plan duration"
  type        = string
  default     = "P1M"
}

variable "project_pricing_mode" {
  description = "Public Cloud project pricing mode"
  type        = string
  default     = "default"
}

variable "iam_group_name" {
  description = "DevOps IAM group"
  type        = string
  default     = "npsiovh_DevOps_Groupe"
}

variable "iam_user_login" {
  description = "IAM user login"
  type        = string
  default     = "mounaim"
}

variable "iam_user_email" {
  description = "IAM user email"
  type        = string
  default     = "mounaim@example.com"
}

variable "iam_user_password" {
  description = "Initial password for IAM user"
  type        = string
  sensitive   = true
}