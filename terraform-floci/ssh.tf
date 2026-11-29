resource "tls_private_key" "vm" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "local_file" "vm_private_key" {
  content         = tls_private_key.vm.private_key_pem
  filename        = "${path.module}/.ssh/${var.environment}-vm-key.pem"
  file_permission = "0600"
}
