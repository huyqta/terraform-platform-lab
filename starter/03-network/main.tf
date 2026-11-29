module "network" {
  source = "./modules/network"

  region = var.region
  name   = "tpl-lab"
}

resource "google_compute_router" "lab" {
  name    = "tpl-router"
  region  = var.region
  network = module.network.network_id
}

resource "google_compute_router_nat" "lab" {
  name                               = "tpl-nat"
  region                             = var.region
  router                             = google_compute_router.lab.name
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  subnetwork {
    name                    = module.network.subnet_self_link
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}

output "network" {
  value = {
    id                 = module.network.network_id
    subnet_id          = module.network.subnet_id
    pod_range_name     = module.network.pod_range_name
    service_range_name = module.network.service_range_name
  }
}
