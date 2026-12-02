output "group_name" {
  description = "IAM group name"
  value       = ovh_me_identity_group.groups["npsiovh_DevOps_Groupe"].name
}

output "group_urn" {
  description = "IAM group URN"
  value       = ovh_me_identity_group.groups["npsiovh_DevOps_Groupe"].urn
}

output "group_names" {
  description = "IAM group names"
  value       = keys(ovh_me_identity_group.groups)
}

output "group_urns" {
  description = "IAM group URNs keyed by group name"
  value       = { for name, group in ovh_me_identity_group.groups : name => group.urn }
}

output "user_logins" {
  description = "IAM user logins"
  value       = keys(ovh_me_identity_user.users)
}

output "user_urns" {
  description = "IAM user URNs keyed by login"
  value       = { for login, user in ovh_me_identity_user.users : login => user.urn }
}