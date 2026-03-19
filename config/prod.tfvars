project_id = "trial-study-5c462522"
region     = "europe-west3"
env        = "prod"

gcp_service_list = [
  "compute.googleapis.com",
  "container.googleapis.com",
  "sqladmin.googleapis.com",
  "servicenetworking.googleapis.com",
  "dns.googleapis.com",
  "monitoring.googleapis.com",
  "logging.googleapis.com",
  "iam.googleapis.com",
  "cloudresourcemanager.googleapis.com",
  "certificatemanager.googleapis.com",
]

iam_user_roles = {
  "faithfulanere@gmail.com" = [
    "roles/servicenetworking.networksAdmin",
  ]
}