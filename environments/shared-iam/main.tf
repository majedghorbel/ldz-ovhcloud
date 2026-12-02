module "iam" {
  source = "../../modules/iam"

  ovh_endpoint     = var.ovh_endpoint
  group_members    = jsondecode(file("${path.module}/iam-group-members.json")).groups
  user_description = "DevOps administrator for SiteInstitutionnel"
  user_passwords   = var.user_passwords
}
