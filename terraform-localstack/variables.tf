variable "environment" {
  description = "Nome do ambiente (dev ou hom) — usado no prefixo dos recursos"
  type        = string

  validation {
    condition     = contains(["dev", "hom"], var.environment)
    error_message = "environment precisa ser \"dev\" ou \"hom\"."
  }
}

variable "region" {
  description = "Região AWS"
  type        = string
  default     = "us-east-1"
}

variable "localstack_endpoint" {
  description = "Endpoint do LocalStack"
  type        = string
  default     = "http://localhost:4566"
}

variable "api_port" {
  description = "Porta HTTP da API, liberada no Security Group"
  type        = number
  default     = 8080
}

variable "instance_type" {
  description = "Tipo da instância EC2"
  type        = string
  default     = "t3.micro"
}
