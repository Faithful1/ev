resource "google_project_iam_member" "user_roles" {
  for_each = {
    for binding in flatten([
      for email, roles in var.iam_user_roles : [
        for role in roles : {
          key    = "${email}-${role}"
          email  = email
          role   = role
          prefix = endswith(email, ".iam.gserviceaccount.com") ? "serviceAccount" : "user"
        }
      ]
    ]) : binding.key => binding
  }

  project = var.project_id
  role    = each.value.role
  member  = "${each.value.prefix}:${each.value.email}"
}
