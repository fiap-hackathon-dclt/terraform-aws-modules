# Módulo Terraform – S3

Provisiona um bucket S3 seguro por padrão:
- sem acesso público e sem ACLs;
- criptografado e acessível só por TLS;
- com limpeza por lifecycle e, opcionalmente, notificação de eventos para filas SQS.

## Recursos criados

- `aws_s3_bucket` – o bucket
- `aws_s3_bucket_ownership_controls` – desliga as ACLs (`BucketOwnerEnforced`)
- `aws_s3_bucket_public_access_block` – bloqueia todo acesso público
- `aws_s3_bucket_server_side_encryption_configuration` – SSE-S3, ou SSE-KMS com `kms_key_arn`
- `aws_s3_bucket_versioning` – versionamento (opcional)
- `aws_s3_bucket_lifecycle_configuration` – expiração dos objetos e descarte de uploads incompletos
- `aws_s3_bucket_policy` – nega acesso sem TLS, mais os statements de `additional_policy_json`
- `aws_s3_bucket_notification` – eventos para filas SQS (opcional)

## Uso

```hcl
module "reports" {
  source = "github.com/fiap-hackathon-dclt/terraform-aws-modules//s3?ref=v1.1.0"

  bucket_name   = "meus-relatorios-${data.aws_caller_identity.current.account_id}"
  force_destroy = true

  expiration_days = 30

  notification_queues = [
    { queue_arn = module.reports_queue.queue_arn },
  ]

  depends_on = [module.reports_queue]
}
```

Um exemplo completo e copiável está em [`example/`](./example).

## Notificação para SQS

O S3 testa a fila no momento em que a notificação é configurada, e recusa a configuração se a access policy da fila ainda não permitir `s3.amazonaws.com`. Por isso o módulo precisa de `depends_on` no recurso que cria essa policy.

Na condição da policy, monte o ARN do bucket a partir do nome (`arn:aws:s3:::<nome>`), e não do output do módulo: isso evita dependência circular.

## Criptografia

| Configuração | Chave | Custo |
|---|---|---|
| padrão (`kms_key_arn` nulo) | SSE-S3, gerenciada pela AWS | nenhum |
| `kms_key_arn = "..."` | KMS key informada, com *bucket key* ligada | cobrança da chave; a *bucket key* reduz as chamadas ao KMS |

## Requisitos

| Nome      | Versão   |
|-----------|----------|
| terraform | >= 1.5   |
| aws       | >= 6.0   |

## Variáveis de entrada

| Nome | Descrição | Tipo | Padrão | Obrigatória |
|------|-----------|------|--------|:-----------:|
| `bucket_name` | Nome do bucket, global na AWS. | `string` | — | sim |
| `force_destroy` | Permite destruir com objetos dentro. | `bool` | `false` | não |
| `versioning_enabled` | Guarda versões anteriores. | `bool` | `false` | não |
| `kms_key_arn` | KMS key para SSE-KMS; nulo usa SSE-S3. | `string` | `null` | não |
| `require_tls` | Nega acesso sem TLS. | `bool` | `true` | não |
| `additional_policy_json` | Statements somados à bucket policy. | `string` | `null` | não |
| `expiration_days` | Dias até apagar os objetos. | `number` | `null` | não |
| `noncurrent_version_expiration_days` | Dias até apagar versões anteriores. | `number` | `null` | não |
| `abort_incomplete_multipart_upload_days` | Dias até descartar uploads incompletos. | `number` | `7` | não |
| `notification_queues` | Filas SQS avisadas a cada evento. | `list(object)` | `[]` | não |
| `tags` | Tags aplicadas a todos os recursos. | `map(string)` | `{}` | não |

## Outputs

| Nome | Descrição |
|------|-----------|
| `bucket_id` | Nome do bucket. |
| `bucket_arn` | ARN do bucket. |
| `bucket_regional_domain_name` | Endereço regional do bucket. |
