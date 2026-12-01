variable "project_description" {
  description = "Public Cloud project description"
  type        = string
}

variable "ovh_subsidiary" {
  description = "OVHcloud subsidiary"
  type        = string
  default     = "fr"
}

variable "vrack_service_name" {
  description = "vRack service name"
  type        = string
}

variable "plan_duration" {
  description = "Cloud project plan duration"
  type        = string
}

variable "plan_code" {
  description = "Cloud project plan code"
  type        = string
}

variable "pricing_mode" {
  description = "Cloud project pricing mode"
  type        = string
  default     = "default"
}