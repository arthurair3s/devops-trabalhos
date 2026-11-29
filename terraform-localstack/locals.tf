locals {
  name_prefix = "${var.environment}-onemap"
  bucket_name = "${local.name_prefix}-files"
}
