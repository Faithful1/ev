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

# GKE ManagedCertificate CRD (not a GCP compute SSL cert)
resource "kubernetes_manifest" "keycloak_managed_cert" {
  manifest = {
    apiVersion = "networking.gke.io/v1"
    kind       = "ManagedCertificate"
    metadata = {
      name      = "${local.prefix}-keycloak-cert-${var.env}"
      namespace = "${local.prefix}-keycloak-${var.env}"
    }
    spec = {
      domains = ["keycloak.trial.envdevel.com"]
    }
  }

  depends_on = [kubernetes_namespace.keycloak]
}
