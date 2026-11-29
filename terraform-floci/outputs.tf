output "vm_ip" {
  description = "IP externo da VM da API"
  value       = google_compute_address.vm_ip.address
}

output "cloudsql_ip" {
  description = "IP da instância Cloud SQL"
  value       = google_sql_database_instance.main.ip_address[0].ip_address
}

output "ssh_private_key_path" {
  description = "Caminho da chave privada SSH gerada"
  value       = local_file.vm_private_key.filename
}

output "ssh_command" {
  description = "Comando pronto pra conectar na VM"
  value       = "ssh -i ${local_file.vm_private_key.filename} ${var.ssh_user}@${google_compute_address.vm_ip.address}"
}
