variable "bucket_name" {
  description = "Nome do bucket. É global na AWS: inclua algo único, como o ID da conta."
  type        = string
}

variable "force_destroy" {
  description = "Permite destruir o bucket com objetos dentro. Útil em ambientes efêmeros; perigoso em dados que não se recriam."
  type        = bool
  default     = false
}

variable "versioning_enabled" {
  description = "Guarda as versões anteriores de cada objeto."
  type        = bool
  default     = false
}

# ── Criptografia ──────────────────────────────────────────────────────────────

variable "kms_key_arn" {
  description = "ARN de uma KMS key para criptografar os objetos (SSE-KMS). Nulo usa SSE-S3, sem custo de chave."
  type        = string
  default     = null
}

# ── Políticas ─────────────────────────────────────────────────────────────────

variable "require_tls" {
  description = "Nega qualquer acesso feito sem TLS."
  type        = bool
  default     = true
}

variable "additional_policy_json" {
  description = "Documento JSON com statements somados à bucket policy, como acesso de outra conta."
  type        = string
  default     = null
}

# ── Lifecycle ─────────────────────────────────────────────────────────────────

variable "expiration_days" {
  description = "Dias até apagar os objetos. Nulo mantém para sempre."
  type        = number
  default     = null
}

variable "noncurrent_version_expiration_days" {
  description = "Dias até apagar as versões anteriores. Só tem efeito com versionamento."
  type        = number
  default     = null
}

variable "abort_incomplete_multipart_upload_days" {
  description = "Dias até descartar uploads em partes que nunca terminaram. Eles ocupam espaço cobrado sem aparecer na listagem."
  type        = number
  default     = 7
}

# ── Notificações ──────────────────────────────────────────────────────────────

variable "notification_queues" {
  description = "Filas SQS avisadas a cada evento do bucket. A access policy da fila precisa permitir s3.amazonaws.com antes de o bucket ser configurado."
  type = list(object({
    queue_arn     = string
    events        = optional(list(string), ["s3:ObjectCreated:*"])
    filter_prefix = optional(string)
    filter_suffix = optional(string)
  }))
  default = []
}

variable "tags" {
  description = "Tags aplicadas a todos os recursos criados pelo módulo."
  type        = map(string)
  default     = {}
}
