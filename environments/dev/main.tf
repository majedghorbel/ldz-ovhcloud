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

data "ovh_me" "account" {}

data "ovh_order_cart" "vrack" {
  ovh_subsidiary = var.ovh_subsidiary
  description    = "${var.vrack_name} order cart"
}

data "ovh_order_cart_product_plan" "vrack" {
  cart_id        = data.ovh_order_cart.vrack.id
  price_capacity = "renew"
  product        = "vrack"
  plan_code      = "vrack"
}

resource "ovh_vrack" "siteinstitutionnel" {
  ovh_subsidiary = data.ovh_order_cart.vrack.ovh_subsidiary

  name        = var.vrack_name
  description = var.vrack_description
  payment_mean = var.payment_mean

  plan {
    duration     = data.ovh_order_cart_product_plan.vrack.selected_price[0].duration
    plan_code    = data.ovh_order_cart_product_plan.vrack.plan_code
    pricing_mode = data.ovh_order_cart_product_plan.vrack.selected_price[0].pricing_mode
  }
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

  ovh_subsidiary    = var.ovh_subsidiary
  project_description = var.project_name

  vrack_service_name = ovh_vrack.siteinstitutionnel.service_name

  plan_duration = data.ovh_order_cart_product_plan.project.selected_price[0].duration
  plan_code     = data.ovh_order_cart_product_plan.project.plan_code
  pricing_mode  = data.ovh_order_cart_product_plan.project.selected_price[0].pricing_mode

  depends_on = [
    ovh_vrack.siteinstitutionnel
  ]
}

module "iam" {
  source = "../../modules/iam"

  group_name        = var.iam_group_name
  user_login        = var.iam_user_login
  user_email        = var.iam_user_email
  user_password     = var.iam_user_password
  user_description  = "DevOps administrator for SiteInstitutionnel"
}