terraform {
  required_providers {
    google = {
      source = "hashicorp/google"
    }
  }
}

variable "region" {
  type = string
}

variable "name" {
  type = string
}

resource "google_compute_network" "lab" {
  name                    = var.name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "lab" {
  name                     = var.name
  region                   = var.region
  network                  = google_compute_network.lab.id
  ip_cidr_range            = "10.22.0.0/24"
  private_ip_google_access = true

  # GKE VPC-native dùng hai dải riêng cho Pod và Service.
  secondary_ip_range {
    range_name    = "pods"
    ip_cidr_range = "10.24.0.0/16"
  }

  secondary_ip_range {
    range_name    = "services"
    ip_cidr_range = "10.25.0.0/20"
  }
}

output "network_id" {
  value = google_compute_network.lab.id
}

output "subnet_id" {
  value = google_compute_subnetwork.lab.id
}

output "pod_range_name" {
  value = "pods"
}

output "service_range_name" {
  value = "services"
}

output "subnet_self_link" {
  value = google_compute_subnetwork.lab.self_link
}
