provider "google" {
  project = var.project
  region  = var.region

  user_project_override = false

  compute_custom_endpoint = "${var.floci_endpoint}/compute/v1/"
  sql_custom_endpoint     = "${var.floci_endpoint}/sql/v1beta4/"
}
