terraform {
  required_version = ">= 1.10.0"

  backend "s3" {
    bucket = "sacem-ovh-sites-institutionnels-tfstates"
    key    = "siteinstitutionnel/shared-iam/terraform.tfstate"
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

variable "user_passwords" {
  description = "Initial passwords for newly created IAM users, keyed by login"
  type        = map(string)
  sensitive   = true
  default     = {}
}

module "iam" {
  source = "../../modules/iam"

  ovh_endpoint     = var.ovh_endpoint
  group_members    = jsondecode(file("${path.module}/iam-group-members.json")).groups
  user_description = "DevOps administrator for SiteInstitutionnel"
  user_passwords   = var.user_passwords
}
