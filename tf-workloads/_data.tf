data "google_project" "this" {
  project_id = var.project_id
}

data "google_client_config" "this" {}

data "google_dns_managed_zone" "trial_envdevel" {
  name    = "trial-envdevel-com"
  project = var.project_id
}
