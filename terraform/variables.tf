variable "region" {
  description = "The region used for all resources"
  type        = string
}

variable "project_id" {
  description = "The project ID"
  type        = string
}

variable "infra_pipeline_roles" {
  description = "The set of roles required by the infrastructure pipeline service acccount"
  default = [
    "roles/artifactregistry.admin",
    "roles/run.admin",
    "roles/datastore.owner",
    "roles/storage.admin",
    "roles/iam.serviceAccountAdmin",
    "roles/iam.serviceAccountUser",
    "roles/resourcemanager.projectIamAdmin"
  ]
}