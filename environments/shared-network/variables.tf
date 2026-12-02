variable "ovh_endpoint" {
  description = "OVHcloud API endpoint"
  type        = string
  default     = "ovh-eu"
}

variable "ovh_subsidiary" {
  description = "OVHcloud subsidiary"
  type        = string
  default     = "fr"
}

variable "vrack_name" {
  description = "Shared vRack name"
  type        = string
  default     = "SiteInstitutionnel-vRack"
}

variable "vrack_description" {
  description = "Shared vRack description"
  type        = string
  default     = "vRack du SiteInstitutionnel Dev"
}

variable "payment_mean" {
  description = "Legacy OVHcloud payment mean field; the API currently uses the default payment mean"
  type        = string
  default     = "default-payment-mean"
}
