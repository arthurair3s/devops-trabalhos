resource "google_sql_database_instance" "main" {
  name             = "${local.name_prefix}-db"
  region           = var.region
  database_version = "POSTGRES_17"

  settings {
    tier = "db-f1-micro"

    location_preference {
      zone = local.zone
    }

    ip_configuration {
      ipv4_enabled = true

      authorized_networks {
        name  = "${local.name_prefix}-vm"
        value = "${google_compute_address.vm_ip.address}/32"
      }
    }
  }

  deletion_protection = false
}

resource "google_sql_database" "main" {
  name     = var.db_name
  instance = google_sql_database_instance.main.name
}

resource "google_sql_user" "app" {
  name     = var.db_user
  instance = google_sql_database_instance.main.name
  password = var.db_password
}
