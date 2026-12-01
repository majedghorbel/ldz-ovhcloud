resource "ovh_me_identity_group" "devops" {
  name        = var.group_name
  description = var.group_description
  role        = var.group_role
}

resource "ovh_me_identity_user" "mounaim" {
  login       = var.user_login
  email       = var.user_email
  password    = var.user_password
  group       = ovh_me_identity_group.devops.name
  description = var.user_description

  depends_on = [
    ovh_me_identity_group.devops
  ]
}

resource "ovh_iam_policy" "public_cloud_admin" {
  name        = "npsiovh-public-cloud-admin"
  description = "Full administrative access to OVHcloud Public Cloud"

  identities = [
    ovh_me_identity_group.devops.urn
  ]

  resources = [
    "urn:v1:eu:resource:publicCloudProject:*"
  ]

  allow = [
    "publicCloudProject:apiovh:*"
  ]
}