terraform {
  required_version = ">= 1.10.0"

  backend "s3" {
    bucket = "sacem-ovh-sites-institutionnels-tfstates"
    key    = "siteinstitutionnel/dev/terraform.tfstate"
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

variable "ovh_endpoint" {
  description = "OVHcloud API endpoint"
  type        = string
  default     = "ovh-eu"
}

data "ovh_me" "account" {}

data "terraform_remote_state" "shared_network" {
  backend = "s3"

  config = {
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

  ovh_subsidiary      = var.ovh_subsidiary
  project_description = var.project_name

  vrack_service_name = data.terraform_remote_state.shared_network.outputs.vrack_service_name

  plan_duration = data.ovh_order_cart_product_plan.project.selected_price[0].duration
  plan_code     = data.ovh_order_cart_product_plan.project.plan_code
  pricing_mode  = data.ovh_order_cart_product_plan.project.selected_price[0].pricing_mode
}
