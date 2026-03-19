resource "google_project_service" "main" {
  for_each           = toset(local.gcp_service_list)
  service            = each.key
  disable_on_destroy = false
  project            = var.project_id
}
