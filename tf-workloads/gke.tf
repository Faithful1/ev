resource "google_container_cluster" "main" {
  name     = "${local.prefix}-gke-${var.env}"
  project  = var.project_id
  location = var.region

  network    = google_compute_network.main.id
  subnetwork = google_compute_subnetwork.main.id

  # Autopilot mode — managed nodes, built-in security
  enable_autopilot = true

  ip_allocation_policy {
    cluster_secondary_range_name  = "${local.prefix}-gke-pods"
    services_secondary_range_name = "${local.prefix}-gke-services"
  }

  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false
    master_ipv4_cidr_block  = var.master_cidr
  }

  release_channel {
    channel = "REGULAR"
  }

    # To avoid mondays and fridays
  maintenance_policy {
    recurring_window {
      start_time = "2026-01-01T02:00:00Z"
      end_time   = "2026-01-01T06:00:00Z"
      recurrence = "FREQ=WEEKLY;BYDAY=TU,WE,TH"
    }
  }

  depends_on = [
    google_project_service.main,
    google_compute_router_nat.main,
  ]
}
