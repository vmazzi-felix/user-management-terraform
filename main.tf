terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# Cloud SQL instance for Postgres
resource "google_sql_database_instance" "postgres" {
  name             = "user-mgmt-db-instance"
  database_version = "POSTGRES_15"
  region           = var.region

  settings {
    tier = "db-f1-micro"
  }
  deletion_protection = false
}

resource "google_sql_database" "database" {
  name     = "users_db"
  instance = google_sql_database_instance.postgres.name
}

resource "google_sql_user" "users" {
  name     = "user_admin"
  instance = google_sql_database_instance.postgres.name
  password = var.db_password
}

# Cloud Run for Backend
resource "google_cloud_run_v2_service" "backend" {
  name     = "user-mgmt-backend"
  location = var.region
  ingress  = "INGRESS_TRAFFIC_ALL"

  template {
    containers {
      image = "gcr.io/${var.project_id}/user-management-backend:latest"
      env {
        name  = "DATABASE_URL"
        value = "postgres://user_admin:${var.db_password}@${google_sql_database_instance.postgres.public_ip_address}/users_db?sslmode=disable"
      }
      ports {
        container_port = 8080
      }
    }
  }
}

# Cloud Run for Frontend
resource "google_cloud_run_v2_service" "frontend" {
  name     = "user-mgmt-frontend"
  location = var.region
  ingress  = "INGRESS_TRAFFIC_ALL"

  template {
    containers {
      image = "gcr.io/${var.project_id}/user-management-frontend:latest"
      ports {
        container_port = 80
      }
    }
  }
}

# Allow unauthenticated access
resource "google_cloud_run_service_iam_member" "backend_public" {
  service  = google_cloud_run_v2_service.backend.name
  location = google_cloud_run_v2_service.backend.location
  role     = "roles/run.invoker"
  member   = "allUsers"
}

resource "google_cloud_run_service_iam_member" "frontend_public" {
  service  = google_cloud_run_v2_service.frontend.name
  location = google_cloud_run_v2_service.frontend.location
  role     = "roles/run.invoker"
  member   = "allUsers"
}
