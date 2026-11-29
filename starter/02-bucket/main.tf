terraform {
  required_version = ">= 1.12.2, < 2.0.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.0"
    }
  }
}

variable "project_id" {
  type = string
}

variable "bucket_name" {
  type = string
}

variable "region" {
  type    = string
  default = "us-central1"
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# Dùng IAM cấp bucket và chặn công khai dữ liệu lab.
resource "google_storage_bucket" "lab" {
  name                        = var.bucket_name
  location                    = var.region
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  # Dọn object thử nghiệm trước khi destroy để không xóa nhầm dữ liệu.
  force_destroy = false

  # Bucket dùng thử có dữ liệu giả, giúp dọn ngay sau lab.
  soft_delete_policy {
    retention_duration_seconds = 0
  }

  labels = {
    environment = "lab"
    course      = "terraform-platform"
  }
}

output "bucket_name" {
  value = google_storage_bucket.lab.name
}
