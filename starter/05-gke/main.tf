variable "zone" {
  type = string
}

variable "network" {
  type = object({
    id                 = string
    subnet_id          = string
    pod_range_name     = string
    service_range_name = string
  })
}

variable "operator_cidr" {
  type        = string
  description = "CIDR của máy chạy Terraform, kubectl và Lens nhìn từ Internet."

  validation {
    condition     = can(cidrnetmask(var.operator_cidr)) && endswith(var.operator_cidr, "/32")
    error_message = "Dùng một địa chỉ IPv4 nguồn dạng /32 cho lab."
  }
}

resource "google_service_account" "nodes" {
  account_id   = "tpl-gke-node"
  display_name = "Terraform Platform Lab GKE nodes"
}

resource "google_project_iam_member" "node_baseline" {
  project = var.project_id
  role    = "roles/container.defaultNodeServiceAccount"
  member  = "serviceAccount:${google_service_account.nodes.email}"
}

resource "google_container_cluster" "lab" {
  name       = "tpl-gke"
  location   = var.zone
  network    = var.network.id
  subnetwork = var.network.subnet_id

  # Để lab dọn được trong buổi học. Bật bảo vệ xóa cho hệ thống cần giữ lâu dài.
  deletion_protection      = false
  remove_default_node_pool = true
  initial_node_count       = 1

  release_channel {
    channel = "REGULAR"
  }

  ip_allocation_policy {
    cluster_secondary_range_name  = var.network.pod_range_name
    services_secondary_range_name = var.network.service_range_name
  }

  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false
  }

  master_authorized_networks_config {
    cidr_blocks {
      cidr_block   = var.operator_cidr
      display_name = "Máy thực hành"
    }
  }

  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  logging_config {
    enable_components = ["SYSTEM_COMPONENTS", "WORKLOADS"]
  }

  gateway_api_config {
    channel = "CHANNEL_STANDARD"
  }

  addons_config {
    gce_persistent_disk_csi_driver_config {
      enabled = true
    }
  }

  # GKE tạo node pool tạm khi khởi tạo Standard cluster.
  node_config {
    service_account = google_service_account.nodes.email
    oauth_scopes    = ["https://www.googleapis.com/auth/cloud-platform"]
  }

  depends_on = [google_project_iam_member.node_baseline]
}

resource "google_container_node_pool" "lab" {
  name       = "tpl-pool"
  location   = var.zone
  cluster    = google_container_cluster.lab.name
  node_count = 1

  node_config {
    machine_type    = "e2-standard-2"
    disk_type       = "pd-standard"
    disk_size_gb    = 30
    service_account = google_service_account.nodes.email
    oauth_scopes    = ["https://www.googleapis.com/auth/cloud-platform"]

    workload_metadata_config {
      mode = "GKE_METADATA"
    }
  }
}

output "cluster_name" {
  value = google_container_cluster.lab.name
}

output "node_service_account" {
  value = google_service_account.nodes.email
}
