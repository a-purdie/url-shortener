# Configures Terraform, specifies Google as a required provider
terraform {
  backend "gcs" {}
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "7.15.0"
    }
  }
}

# Tells the Google provider what project and region we're using
provider "google" {
  project = var.project_id
  region  = var.region
}

# Creates an artifact registry for the docker container image
resource "google_artifact_registry_repository" "repo" {
  location      = var.region
  repository_id = "repo"
  description   = "Artifact registry to hold the container image"
  format        = "DOCKER"
}

# TODO: configure Cloud Run.
resource "google_cloud_run_v2_service" "default" {
  name                = "cloudrun-service"
  location            = var.region
  deletion_protection = false
  ingress             = "INGRESS_TRAFFIC_ALL"

  template {
    service_account = google_service_account.cloud_run_sa.email
    containers {
      image = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.repo.repository_id}/url-shortener:latest"
    }
  }
}

# Creates a Firestore instance for storing the URL mappings
resource "google_firestore_database" "database" {
  project     = var.project_id
  name        = "(default)"
  location_id = var.region
  type        = "FIRESTORE_NATIVE"
}

# Creates a service account that will be used with Cloud Run
resource "google_service_account" "cloud_run_sa" {
  account_id   = "cloudrun"
  display_name = "Cloud Run Service Account"
  project      = var.project_id
}


# Gives the Cloud Run service account permissions to read and 
# write documents in the Firestore instance
resource "google_project_iam_member" "firestore_binding" {
  project = var.project_id
  role    = "roles/datastore.user"
  member  = "serviceAccount:${google_service_account.cloud_run_sa.email}"
}

# Creates a service account for the app pipeline that's allowed to 
# push images to the artifact registry and update Cloud Run

resource "google_service_account" "app_pipeline_sa" {
  account_id = "apppipeline"
  display_name = "App Pipeline Service Account"
  project = var.project_id
}

resource "google_project_iam_member" "cloud_run_developer" {
  project = var.project_id
  role    = "roles/run.developer"
  member  = "serviceAccount:${google_service_account.app_pipeline_sa.email}"
}

resource "google_project_iam_member" "artifact_registry_writer" {
  project = var.project_id
  role    = "roles/artifactregistry.writer"
  member  = "serviceAccount:${google_service_account.app_pipeline_sa.email}"
}

resource "google_service_account_iam_member" "app_pipeline_act_as_cloud_run" {
  service_account_id = google_service_account.cloud_run_sa.name
  role               = "roles/iam.serviceAccountUser"
  member             = "serviceAccount:${google_service_account.app_pipeline_sa.email}"
}

# Creates a service account for the infrastructure pipeline that's 
# allowed to make infrastructure changes to the artifact registry, 
# cloud run, firestore, etc.

resource "google_service_account" "infrastructure_pipeline_sa" {
  account_id = "infrapipeline"
  display_name = "Infrastructure Pipeline Service Account"
  project = var.project_id
}

resource "google_project_iam_member" "infrastructure_admin" {
  for_each = toset(var.infra_pipeline_roles)
  project = var.project_id
  role = each.value
  member = "serviceAccount:${google_service_account.infrastructure_pipeline_sa.email}"
}