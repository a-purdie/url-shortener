# TODO: configure Terraform itself.

provider "google" {
    project = "terraform-playground-478201"
    region = var.region
}

# TODO: configure Artifact Registry.
resource "google_artifact_registry_repository" "repo" {
    location = var.region
    repository_id = "repo"
    description = "Artifact registry to hold the container image"
    format = "DOCKER"
}

# TODO: configure Cloud Run.

# TODO: configure Firestore.
resource "google_firestore_instance" "instance" {
    name = "main-instance"
    location = var.region
    tier = "BASIC_HDD"

    file_shares {
        capacity_gb = 1
        name = "share1"
    }

    networks {
        network = "default"
        modes = ["MODE_IPV4"]
    }
}

# TODO: configure service account.

# TODO: configure IAM bindings.