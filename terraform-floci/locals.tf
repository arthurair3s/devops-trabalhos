locals {
  name_prefix  = "${var.environment}-onemap"
  network_tags = ["${var.environment}-ssh", "${var.environment}-api"]
}
