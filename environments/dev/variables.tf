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
