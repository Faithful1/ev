resource "google_sql_database_instance" "main" {
  name             = "${local.prefix}-cloudsql-${var.env}"
  project          = var.project_id
  region           = var.region
  database_version = var.cloudsql_version

  settings {
    tier              = var.cloudsql_tier
    availability_type = var.cloudsql_ha ? "REGIONAL" : "ZONAL"
    disk_size         = var.cloudsql_disk_size
    disk_type         = "PD_SSD"
    disk_autoresize   = true

    ip_configuration {
      ipv4_enabled                                  = false
      private_network                               = google_compute_network.main.id
      enable_private_path_for_google_cloud_services = true
    }

    backup_configuration {
      enabled                        = true
      point_in_time_recovery_enabled = true
      start_time                     = "02:00" # 3:00 AM CET / 4:00 AM CEST
      transaction_log_retention_days = 7       # keep transaction logs for 7 days

      backup_retention_settings {
        retained_backups = 30 # keep daily backups for 14 days
      }
    }

    maintenance_window {
      day          = 3       # Wednesday (1=Mon, 7=Sun)
      hour         = 3       # 3:00 AM UTC = 4:00 AM CET / 5:00 AM CEST
    }

    database_flags {
      name  = "cloudsql.iam_authentication"
      value = "on"
    }
  }

  deletion_protection = var.env == "prod" ? true : false

  depends_on = [
    google_service_networking_connection.private_vpc_connection,
  ]
}

resource "google_sql_database" "keycloak" {
  name     = "${local.prefix}-keycloak-${var.env}"
  project  = var.project_id
  instance = google_sql_database_instance.main.name
}

resource "random_password" "cloudsql_keycloak_password" {
  length  = 16
  special = false
}

resource "google_secret_manager_secret" "cloudsql_keycloak_password" {
  secret_id = "${local.prefix}-cloudsql-keycloak-password-${var.env}"
  project   = var.project_id

  replication {
    auto {}
  }

  depends_on = [google_project_service.main]
}

resource "google_secret_manager_secret_version" "cloudsql_keycloak_password" {
  secret      = google_secret_manager_secret.cloudsql_keycloak_password.id
  secret_data = random_password.cloudsql_keycloak_password.result
}

resource "google_sql_user" "keycloak" {
  name     = "${local.prefix}-keycloak-${var.env}"
  project  = var.project_id
  instance = google_sql_database_instance.main.name
  password = google_secret_manager_secret_version.cloudsql_keycloak_password.secret_data
}
