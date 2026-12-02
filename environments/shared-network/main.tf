terraform {
  required_version = ">= 1.10.0"

  backend "s3" {
    bucket = "sacem-ovh-sites-institutionnels-tfstates"
    key    = "siteinstitutionnel/shared-network/terraform.tfstate"
    region = "gra"

    endpoints = {
      s3 = "https://s3.gra.io.cloud.ovh.net"
    }

    encrypt                     = true
    use_lockfile                = true
    use_path_style              = true
    skip_credentials_validation = true
    skip_region_validation      = true
    skip_metadata_api_check     = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
  }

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

  name         = var.vrack_name
  description  = var.vrack_description
  payment_mean = var.payment_mean

  plan {
    duration     = data.ovh_order_cart_product_plan.vrack.selected_price[0].duration
    plan_code    = data.ovh_order_cart_product_plan.vrack.plan_code
    pricing_mode = data.ovh_order_cart_product_plan.vrack.selected_price[0].pricing_mode
  }

  lifecycle {
    # Import does not reliably populate these create-time fields in the provider state.
    ignore_changes = [
      ovh_subsidiary,
      payment_mean,
      plan,
    ]
  }
}
