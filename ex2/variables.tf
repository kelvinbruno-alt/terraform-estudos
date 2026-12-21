variable "ambiente" {
  description = "O ambiente que o arquivo cria dev ou prod"
  type        = string

  validation {
    condition     = var.ambiente == "dev" || var.ambiente == "prod"
    error_message = "O ambiente deve ser dev ou prod."
  }
}