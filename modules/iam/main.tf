locals {
  group_records_by_name = {
    for group in var.group_members : group.name => group...
  }

  groups = {
    for name, records in local.group_records_by_name : name => records[0]
  }

  user_records = flatten([
    for group in var.group_members : [
      for user in group.users : {
        username    = user.username
        email       = user.email
        group       = group.name
        create      = user.create
        description = user.description
      }
    ]
  ])

  user_records_by_login = {
    for user in local.user_records : user.username => user...
  }

  users = {
    for username, records in local.user_records_by_login : username => {
      email       = records[0].email
      groups      = distinct([for record in records : record.group])
      create      = records[0].create
      description = records[0].description
    }
  }

  membership_records_by_pair = {
    for record in local.user_records :
    jsonencode([record.group, record.username]) => record...
  }

  additional_memberships = {
    for key, records in local.membership_records_by_pair : key => records[0]
    if records[0].group != local.users[records[0].username].groups[0]
  }
}

moved {
  from = ovh_me_identity_group.devops
  to   = ovh_me_identity_group.groups["npsiovh_DevOps_Groupe"]
}

moved {
  from = ovh_me_identity_user.mounaim
  to   = ovh_me_identity_user.users["mounaim"]
}

resource "ovh_me_identity_group" "groups" {
  for_each = local.groups

  name        = each.key
  description = coalesce(each.value.description, var.group_description)
  role        = var.group_role
}

data "ovh_me_identity_user" "existing" {
  for_each = {
    for username, user in local.users : username => user
    if !user.create
  }

  user = each.key
}

resource "ovh_me_identity_user" "users" {
  for_each = local.users

  login    = each.key
  email    = each.value.email
  password = each.value.create ? lookup(var.user_passwords, each.key, "") : "ignored-for-imported-users"
  group    = each.value.groups[0]
  description = coalesce(
    each.value.description,
    var.user_description
  )

  depends_on = [
    ovh_me_identity_group.groups,
    data.ovh_me_identity_user.existing
  ]

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [password]

    precondition {
      condition = !each.value.create || (
        contains(keys(var.user_passwords), each.key) &&
        trimspace(lookup(var.user_passwords, each.key, "")) != ""
      )
      error_message = "A non-empty sensitive user_passwords entry is required for every user marked create=true."
    }
  }
}

resource "terraform_data" "additional_group_memberships" {
  for_each = local.additional_memberships

  triggers_replace = [
    var.ovh_endpoint,
    filesha256("${path.module}/scripts/manage_iam_group_membership.py")
  ]

  input = {
    group_name = each.value.group
    username   = each.value.username
    endpoint   = var.ovh_endpoint
    script     = "${path.module}/scripts/manage_iam_group_membership.py"
  }

  depends_on = [
    ovh_me_identity_group.groups,
    ovh_me_identity_user.users
  ]

  provisioner "local-exec" {
    command = "python3 \"${self.input.script}\" add"

    environment = {
      OVH_API_ENDPOINT_ALIAS = self.input.endpoint
      OVH_IAM_GROUP          = self.input.group_name
      OVH_IAM_USER           = self.input.username
    }
  }

  provisioner "local-exec" {
    when    = destroy
    command = "python3 \"${self.input.script}\" remove"

    environment = {
      OVH_API_ENDPOINT_ALIAS = self.input.endpoint
      OVH_IAM_GROUP          = self.input.group_name
      OVH_IAM_USER           = self.input.username
    }
  }
}

resource "ovh_iam_policy" "public_cloud_admin" {
  name        = "npsiovh-public-cloud-admin"
  description = "Full administrative access to OVHcloud Public Cloud"

  identities = [
    ovh_me_identity_group.groups["npsiovh_DevOps_Groupe"].urn,
    ovh_me_identity_group.groups["npsiovh_Platform_Users"].urn,
  ]

  resources = [
    "urn:v1:eu:resource:publicCloudProject:*"
  ]

  allow = [
    "publicCloudProject:apiovh:*"
  ]
}
