output "vrack_service_name" {
  value = data.terraform_remote_state.shared_network.outputs.vrack_service_name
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
