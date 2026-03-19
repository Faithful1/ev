project_id = "trial-study-5c462522"
region     = "europe-west3"
env        = "dev"

iam_user_roles = {
  "faithfulanere@gmail.com" = [
    "roles/servicenetworking.networksAdmin",
  ]
}

cloudsql_tier      = "db-f1-micro"
cloudsql_ha        = false
cloudsql_disk_size = 10

alert_emails = [
  "team.cloudplatform@engelvoelkers.com",
  "faithfulanere@gmail.com",
]