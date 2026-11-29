resource "google_compute_network" "main" {
  name                    = "${local.name_prefix}-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "main" {
  name          = "${local.name_prefix}-subnet"
  network       = google_compute_network.main.id
  ip_cidr_range = "10.20.0.0/24"
  region        = var.region
}

resource "google_compute_address" "vm_ip" {
  name   = "${local.name_prefix}-vm-ip"
  region = var.region
}

resource "google_compute_firewall" "allow_ssh_and_api" {
  name    = "${local.name_prefix}-allow-ssh-api"
  network = google_compute_network.main.id

  allow {
    protocol = "tcp"
    ports    = ["22", tostring(var.api_port)]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = local.network_tags
}
