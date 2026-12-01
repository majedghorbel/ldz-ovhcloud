output "service_name" {
  description = "OVHcloud Public Cloud project service name"
  value       = ovh_cloud_project.this.project_id
}

output "project_id" {
  description = "Public Cloud project ID"
  value       = ovh_cloud_project.this.project_id
}

output "project_name" {
  description = "Public Cloud project name"
  value       = ovh_cloud_project.this.project_name
}

output "project_urn" {
  description = "IAM URN of the Public Cloud project"
  value       = ovh_cloud_project.this.urn
}

output "description" {
  description = "Project description"
  value       = ovh_cloud_project.this.description
}