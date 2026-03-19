project_id = "trial-study-5c462522"
region     = "europe-west3"
env        = "prod"

iam_user_roles = {
  "faithfulanere@gmail.com" = [
    "roles/servicenetworking.networksAdmin",
  ]
}

cloudsql_tier      = "db-custom-2-4096"
cloudsql_ha        = true
cloudsql_disk_size = 20

alert_emails = [
  "team.cloudplatform@engelvoelkers.com",
  "faithfulanere@gmail.com",
]