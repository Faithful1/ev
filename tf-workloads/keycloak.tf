resource "kubernetes_namespace" "keycloak" {
  metadata {
    name = "${local.prefix}-keycloak-${var.env}"
  }

  depends_on = [google_container_cluster.main]
}

# Kubernetes service account with Workload Identity annotation
resource "kubernetes_service_account" "keycloak" {
  metadata {
    name      = "${local.prefix}-keycloak-${var.env}"
    namespace = kubernetes_namespace.keycloak.metadata[0].name

    annotations = {
      "iam.gke.io/gcp-service-account" = google_service_account.keycloak.email
    }
  }
}

resource "helm_release" "keycloak" {
  name       = "${local.prefix}-keycloak-${var.env}"
  namespace  = kubernetes_namespace.keycloak.metadata[0].name
  repository = "https://codecentric.github.io/helm-charts"
  chart      = "keycloakx"
  version    = "7.1.9"
  timeout    = 600

  values = [
    templatefile("${path.module}/helm/keycloak-values.yaml.tpl", {
      service_account_name     = kubernetes_service_account.keycloak.metadata[0].name
      db_vendor                = "postgres"
      db_host                  = "127.0.0.1"
      db_port                  = 5432
      db_name                  = google_sql_database.keycloak.name
      db_user                  = google_sql_user.keycloak.name
      db_password              = google_secret_manager_secret_version.cloudsql_keycloak_password.secret_data
      cloudsql_connection_name = "${var.project_id}:${var.region}:${google_sql_database_instance.main.name}"
      hostname                 = "keycloak.trial.envdevel.com"
      static_ip_name           = google_compute_global_address.keycloak_ingress.name
      managed_cert_name        = "${local.prefix}-keycloak-cert-${var.env}"
    })
  ]

  depends_on = [
    kubernetes_service_account.keycloak,
    google_sql_database_instance.main,
    google_sql_database.keycloak,
    google_sql_user.keycloak,
    google_service_account_iam_member.keycloak_workload_identity,
  ]
}
