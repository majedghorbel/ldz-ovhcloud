terraform {
  required_version = ">= 1.6.0"

  required_providers {
    ovh = {
      source  = "ovh/ovh"
      version = "~> 2.25"
    }
  }
}

provider "ovh" {
  endpoint = var.ovh_endpoint
}

variable "ovh_endpoint" {
  description = "OVHcloud API endpoint"
  type        = string
  default     = "ovh-eu"
}

data "ovh_order_cart" "project" {
  ovh_subsidiary = var.ovh_subsidiary
  description    = "${var.project_name} order cart"
}

data "ovh_order_cart_product_plan" "project" {
  cart_id        = data.ovh_order_cart.project.id
  price_capacity = "renew"
  product        = "cloud"
  plan_code      = var.project_plan_code
}

module "project" {
  source = "../../modules/ovh-project"

  ovh_subsidiary     = var.ovh_subsidiary
  project_description = var.project_name

  # Existing vRack created by the Dev/bootstrap environment.
  vrack_service_name = var.vrack_service_name

  plan_duration = data.ovh_order_cart_product_plan.project.selected_price[0].duration
  plan_code     = data.ovh_order_cart_product_plan.project.plan_code
  pricing_mode  = data.ovh_order_cart_product_plan.project.selected_price[0].pricing_mode
}