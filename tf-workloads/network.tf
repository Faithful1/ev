resource "google_compute_network" "main" {
  name                    = "${local.prefix}-network-${var.env}"
  project                 = var.project_id
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"

  depends_on = [google_project_service.main]
}

resource "google_compute_subnetwork" "main" {
  name                     = "${local.prefix}-subnet-${var.env}"
  project                  = var.project_id
  region                   = var.region
  network                  = google_compute_network.main.id
  ip_cidr_range            = var.subnet_cidr
  private_ip_google_access = true

  secondary_ip_range {
    range_name    = "${local.prefix}-gke-pods"
    ip_cidr_range = var.pods_cidr
  }

  secondary_ip_range {
    range_name    = "${local.prefix}-gke-services"
    ip_cidr_range = var.services_cidr
  }
}

# -------------------------------------------------------------
# Cloud Router + NAT (outbound internet for private GKE nodes)
# -------------------------------------------------------------
resource "google_compute_router" "main" {
  name    = "${local.prefix}-router-${var.env}"
  project = var.project_id
  region  = var.region
  network = google_compute_network.main.id
}

resource "google_compute_router_nat" "main" {
  name                               = "${local.prefix}-nat-${var.env}"
  project                            = var.project_id
  region                             = var.region
  router                             = google_compute_router.main.name
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
}

# -------------------------------------------------------------
# Private Services Access (VPC peering for CloudSQL private IP)
# -------------------------------------------------------------
resource "google_compute_global_address" "private_services_range" {
  name          = "${local.prefix}-private-services-range-${var.env}"
  project       = var.project_id
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = google_compute_network.main.id
}

resource "google_service_networking_connection" "private_vpc_connection" {
  network                 = google_compute_network.main.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_services_range.name]

  depends_on = [
    google_project_service.main,
    google_project_iam_member.user_roles,
  ]
}
