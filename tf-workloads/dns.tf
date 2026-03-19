resource "google_compute_global_address" "keycloak_ingress" {
  name    = "${local.prefix}-keycloak-ingress-${var.env}"
  project = var.project_id
}

resource "google_dns_record_set" "keycloak" {
  name         = "keycloak.${data.google_dns_managed_zone.trial_envdevel.dns_name}"
  type         = "A"
  ttl          = 300
  managed_zone = data.google_dns_managed_zone.trial_envdevel.name
  project      = var.project_id
  rrdatas      = [google_compute_global_address.keycloak_ingress.address]
}

resource "google_compute_managed_ssl_certificate" "keycloak" {
  name    = "${local.prefix}-keycloak-cert-${var.env}"
  project = var.project_id

  managed {
    domains = ["keycloak.trial.envdevel.com"]
  }
}
