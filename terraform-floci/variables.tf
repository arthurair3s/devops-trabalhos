variable "project" {
  description = "ID do projeto GCP (simulado no floci-gcp)"
  type        = string
}

variable "region" {
  description = "Região GCP"
  type        = string
  default     = "us-central1"
}

variable "environment" {
  description = "Nome do ambiente (dev ou hom) — usado no prefixo dos recursos"
  type        = string

  validation {
    condition     = contains(["dev", "hom"], var.environment)
    error_message = "environment precisa ser \"dev\" ou \"hom\"."
  }
}

variable "floci_endpoint" {
  description = "Endpoint base do floci-gcp"
  type        = string
  default     = "http://localhost:4588"
}

variable "ssh_user" {
  description = "Usuário SSH criado na VM"
  type        = string
  default     = "devops"
}

variable "api_image" {
  description = "Imagem Docker da API publicada no Docker Hub"
  type        = string
  default     = "arthurair3s/one-map-interactive-api:v1"
}

variable "api_port" {
  description = "Porta HTTP que a API escuta dentro do container"
  type        = number
  default     = 8080
}

variable "db_name" {
  description = "Nome do banco de dados"
  type        = string
  default     = "onepiecemap"
}

variable "db_user" {
  description = "Usuário do banco de dados"
  type        = string
  default     = "onemap"
}

variable "db_password" {
  description = "Senha do usuário do banco de dados"
  type        = string
  sensitive   = true
}
