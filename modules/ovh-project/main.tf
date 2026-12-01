resource "ovh_cloud_project" "this" {
  ovh_subsidiary = var.ovh_subsidiary
  description    = var.project_description

  plan {
    duration     = var.plan_duration
    plan_code    = var.plan_code
    pricing_mode = var.pricing_mode

    configuration {
      label = "vrack"
      value = var.vrack_service_name
    }
  }

  timeouts {
    create = "1h"
  }
}