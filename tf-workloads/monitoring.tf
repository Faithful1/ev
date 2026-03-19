resource "google_monitoring_notification_channel" "email" {
  for_each     = toset(var.alert_emails)
  display_name = "${local.prefix}-alerting-${each.value}-${var.env}"
  type         = "email"
  project      = var.project_id

  labels = {
    email_address = each.value
  }
}

# -------------------------------------------------------------
# Uptime check — keycloak.trial.envdevel.com
# -------------------------------------------------------------
resource "google_monitoring_uptime_check_config" "keycloak" {
  display_name = "${local.prefix}-keycloak-uptime-${var.env}"
  project      = var.project_id
  timeout      = "10s"
  period       = "60s"

  http_check {
    path         = "/"
    port         = 443
    use_ssl      = true
    validate_ssl = true
  }

  monitored_resource {
    type = "uptime_url"
    labels = {
      project_id = var.project_id
      host       = "keycloak.trial.envdevel.com"
    }
  }
}

# Alert on uptime check failure
resource "google_monitoring_alert_policy" "keycloak_uptime" {
  display_name = "${local.prefix}-keycloak-uptime-alert-${var.env}"
  project      = var.project_id
  combiner     = "OR"

  conditions {
    display_name = "Keycloak uptime check failure"

    condition_threshold {
      filter          = "resource.type = \"uptime_url\" AND metric.type = \"monitoring.googleapis.com/uptime_check/check_passed\" AND metric.labels.check_id = \"${google_monitoring_uptime_check_config.keycloak.uptime_check_id}\""
      comparison      = "COMPARISON_GT"
      threshold_value = 1
      duration        = "120s"

      aggregations {
        alignment_period     = "60s"
        per_series_aligner   = "ALIGN_NEXT_OLDER"
        cross_series_reducer = "REDUCE_COUNT_FALSE"
        group_by_fields      = ["resource.label.project_id"]
      }

      trigger {
        count = 1
      }
    }
  }

  notification_channels = [for ch in google_monitoring_notification_channel.email : ch.name]
}

# -------------------------------------------------------------
# Log-based metric — failed Keycloak logins
# -------------------------------------------------------------
resource "google_logging_metric" "keycloak_failed_logins" {
  name    = "${local.prefix}-keycloak-failed-logins-${var.env}"
  project = var.project_id
  filter  = "resource.type=\"k8s_container\" resource.labels.namespace_name=\"${local.prefix}-keycloak-${var.env}\" textPayload=~\"LOGIN_ERROR\""

  metric_descriptor {
    metric_kind = "DELTA"
    value_type  = "INT64"
  }
}

# Alert on >10 failed logins per minute
resource "google_monitoring_alert_policy" "keycloak_failed_logins" {
  display_name = "${local.prefix}-keycloak-failed-logins-alert-${var.env}"
  project      = var.project_id
  combiner     = "OR"

  conditions {
    display_name = "More than 10 failed logins per minute"

    condition_threshold {
      filter          = "resource.type = \"k8s_container\" AND metric.type = \"logging.googleapis.com/user/${google_logging_metric.keycloak_failed_logins.name}\""
      comparison      = "COMPARISON_GT"
      threshold_value = 10
      duration        = "60s"

      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_RATE"
      }

      trigger {
        count = 1
      }
    }
  }

  notification_channels = [for ch in google_monitoring_notification_channel.email : ch.name]
}
