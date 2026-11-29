data "google_compute_zones" "available" {
  region = var.region
}

data "google_compute_image" "cos" {
  family  = "cos-stable"
  project = "cos-cloud"
}

locals {
  zone = data.google_compute_zones.available.names[0]

  container_declaration = yamlencode({
    spec = {
      containers = [
        {
          name  = "api"
          image = var.api_image
          env = [
            { name = "ASPNETCORE_URLS", value = "http://+:${var.api_port}" },
            { name = "ASPNETCORE_ENVIRONMENT", value = "Production" },
            { name = "Https__RedirectEnabled", value = "false" },
            { name = "App__Name", value = "one-map-interactive-api" },
            { name = "App__Env", value = var.environment },
            { name = "App__Version", value = "v1" },
            {
              name  = "ConnectionStrings__DefaultConnection"
              value = "Host=${google_sql_database_instance.main.ip_address[0].ip_address};Port=5432;Database=${var.db_name};Username=${var.db_user};Password=${var.db_password}"
            },
          ]
        },
      ]
      restartPolicy = "Always"
    }
  })
}

resource "google_compute_instance" "api_vm" {
  name         = "${local.name_prefix}-vm"
  machine_type = "e2-medium"
  zone         = local.zone
  tags         = local.network_tags

  boot_disk {
    initialize_params {
      image = data.google_compute_image.cos.self_link
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.main.id
    access_config {
      nat_ip = google_compute_address.vm_ip.address
    }
  }

  metadata = {
    ssh-keys                  = "${var.ssh_user}:${trimspace(tls_private_key.vm.public_key_openssh)}"
    gce-container-declaration = local.container_declaration
  }
}
