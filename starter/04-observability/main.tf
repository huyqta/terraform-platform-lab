variable "public_host" {
  type        = string
  description = "Địa chỉ IPv4 công cộng hoặc tên miền của Gateway. Không gồm giao thức hoặc path."
}

variable "notification_channel_ids" {
  type        = list(string)
  default     = []
  description = "ID đầy đủ của các kênh Monitoring đã được xác nhận."
}

resource "google_logging_metric" "synthetic_503" {
  name = "tpl_synthetic_503"

  # Giữ request_id trong log để điều tra. Không đưa vào tập nhãn metric.
  filter = join(" AND ", [
    "resource.type=\"k8s_container\"",
    "resource.labels.namespace_name=\"lab\"",
    "resource.labels.container_name=\"health\"",
    "jsonPayload.route=\"/demo-error\"",
    "jsonPayload.status=503",
  ])

  metric_descriptor {
    metric_kind = "DELTA"
    value_type  = "INT64"
    unit        = "1"
  }
}

resource "google_monitoring_uptime_check_config" "health" {
  display_name = "Terraform Platform Lab /healthz"
  timeout      = "10s"
  period       = "60s"

  http_check {
    path    = "/healthz"
    port    = 80
    use_ssl = false
  }

  monitored_resource {
    type = "uptime_url"
    labels = {
      project_id = var.project_id
      host       = var.public_host
    }
  }
}

resource "google_monitoring_alert_policy" "synthetic_503" {
  display_name          = "Terraform Platform Lab - lỗi 503 mô phỏng"
  combiner              = "OR"
  notification_channels = var.notification_channel_ids

  conditions {
    display_name = "Có ít nhất một lỗi 503 mô phỏng"
    condition_threshold {
      filter          = "metric.type = \"logging.googleapis.com/user/${google_logging_metric.synthetic_503.name}\" AND resource.type = \"k8s_container\""
      comparison      = "COMPARISON_GT"
      threshold_value = 0
      duration        = "0s"

      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_SUM"
      }
    }
  }

  alert_strategy {
    auto_close = "1800s"
  }
}
