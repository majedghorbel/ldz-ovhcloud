output "vrack_service_name" {
  value = ovh_vrack.siteinstitutionnel.service_name
}

output "public_cloud_project_id" {
  value = module.project.project_id
}

output "public_cloud_project_name" {
  value = module.project.project_name
}

output "public_cloud_project_urn" {
  value = module.project.project_urn
}

output "iam_group" {
  value = module.iam.group_name
}

output "iam_group_urn" {
  value = module.iam.group_urn
}

output "iam_user" {
  value = module.iam.user_login
}

output "iam_user_urn" {
  value = module.iam.user_urn
}