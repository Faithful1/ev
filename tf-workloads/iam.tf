resource "google_project_iam_member" "user_roles" {
  for_each = {
    for binding in flatten([
      for email, roles in var.iam_user_roles : [
        for role in roles : {
          key    = "${email}-${role}"
          email  = email
          role   = role
          prefix = endswith(email, ".iam.gserviceaccount.com") ? "serviceAccount" : "user"
        }
      ]
    ]) : binding.key => binding
  }

  project = var.project_id
  role    = each.value.role
  member  = "${each.value.prefix}:${each.value.email}"
}

# -------------------------------------------------------------
# Keycloak GCP service account (used by CloudSQL Auth Proxy)
# -------------------------------------------------------------
resource "google_service_account" "keycloak" {
  account_id   = "${local.prefix}-keycloak-${var.env}"
  display_name = "${local.prefix}-keycloak-${var.env}"
  project      = var.project_id
}

# CloudSQL client — allows proxy to connect to the instance
resource "google_project_iam_member" "keycloak_cloudsql_client" {
  project = var.project_id
  role    = "roles/cloudsql.client"
  member  = google_service_account.keycloak.member
}

# Secret Manager accessor — allows reading the DB password
resource "google_project_iam_member" "keycloak_secret_accessor" {
  project = var.project_id
  role    = "roles/secretmanager.secretAccessor"
  member  = google_service_account.keycloak.member
}

# -------------------------------------------------------------
# Workload Identity binding (GKE SA ↔ GCP SA)
# -------------------------------------------------------------
resource "google_service_account_iam_member" "keycloak_workload_identity" {
  service_account_id = google_service_account.keycloak.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[${local.prefix}-keycloak-${var.env}/${local.prefix}-keycloak-${var.env}]"
}
