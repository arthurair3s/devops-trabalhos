resource "aws_dynamodb_table" "islands" {
  name         = "${local.name_prefix}-islands"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  attribute {
    name = "id"
    type = "S"
  }
}
