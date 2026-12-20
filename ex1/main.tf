resource "local_file" "boas_vindas" {
  content  = "Olá, GAIA MLOps!"
  filename = "${path.module}/boas_vindas.txt"
}