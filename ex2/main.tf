resource "local_file" "arquivo_ambiente" {
  content  = "Olá, GAIA MLOps criamos um ambiente ${var.ambiente}"
  filename = "${path.module}/ambiente_${var.ambiente}.txt"
}
