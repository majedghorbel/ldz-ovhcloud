output "group_name" {
  description = "IAM group name"
  value       = ovh_me_identity_group.devops.name
}

output "group_urn" {
  description = "IAM group URN"
  value       = ovh_me_identity_group.devops.urn
}

output "user_login" {
  description = "IAM user login"
  value       = ovh_me_identity_user.mounaim.login
}

output "user_urn" {
  description = "IAM user URN"
  value       = ovh_me_identity_user.mounaim.urn
}