variable "ovh_subsidiary" {
  type    = string
  default = "fr"
}

variable "project_name" {
  type    = string
  default = "SiteInstitutionnel Prd"
}

variable "vrack_service_name" {
  description = "vRack created by the landing zone"
  type        = string
}

variable "project_plan_code" {
  type    = string
  default = "project.2018"
}