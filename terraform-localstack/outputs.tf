output "bucket_name" {
  description = "Nome do bucket S3"
  value       = aws_s3_bucket.files.id
}

output "dynamodb_table_name" {
  description = "Nome da tabela DynamoDB"
  value       = aws_dynamodb_table.islands.name
}

output "instance_id" {
  description = "ID da instância EC2"
  value       = aws_instance.api.id
}

output "instance_public_ip" {
  description = "IP público da instância EC2"
  value       = aws_instance.api.public_ip
}
