variable "region" {
  description = "Região AWS onde o bucket será provisionado."
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Prefixo do bucket e da fila. O ID da conta é acrescentado ao bucket."
  type        = string
  default     = "demo-reports"
}
