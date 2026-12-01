# Explicação detalhada — módulo S3

Este documento percorre o módulo explicando **por que cada peça existe**. O que o código faz, ele mesmo diz.

---

## O bucket e as ACLs

```hcl
resource "aws_s3_bucket_ownership_controls" "main" {
  rule { object_ownership = "BucketOwnerEnforced" }
}
```

Com `BucketOwnerEnforced`, as ACLs deixam de valer: todo objeto pertence ao dono do bucket, e o acesso só é decidido por policy. É o padrão recomendado pela AWS desde 2023, e elimina a classe de erro "objeto público por ACL esquecida".

O bloqueio de acesso público fica sempre ligado, sem variável para desligar. Um bucket que precise ser público não deveria usar este módulo.

## Criptografia

SSE-S3 é o padrão porque não custa nada e já criptografa tudo em repouso. Com `kms_key_arn`, o módulo passa a SSE-KMS e liga a *bucket key*. Sem ela, cada objeto gravado ou lido gera uma chamada ao KMS, cobrada por requisição. Com ela, o S3 deriva as chaves dos objetos de uma chave do bucket, e as chamadas caem drasticamente.

## A policy de TLS

```hcl
condition {
  test     = "Bool"
  variable = "aws:SecureTransport"
  values   = ["false"]
}
```

Um `Deny` para qualquer requisição sem TLS, de qualquer principal. Como é um `Deny`, ele vence qualquer `Allow`, inclusive de administradores. Os statements de `additional_policy_json` entram como `source_policy_documents`, somados no mesmo documento: um bucket só aceita uma policy.

O `depends_on` no bloqueio de acesso público evita uma corrida: aplicar a policy enquanto o bloqueio ainda está sendo configurado pode ser recusado.

## Lifecycle

A regra existe sempre, mesmo sem expiração, por causa do `abort_incomplete_multipart_upload`. Um upload em partes que nunca terminou não aparece na listagem do bucket, mas as partes ocupam espaço e são cobradas. Sete dias é tempo de sobra para qualquer upload legítimo terminar.

O `filter {}` vazio aplica a regra ao bucket inteiro. No provider 6, a regra sem `filter` gera aviso.

## Notificação

O ponto delicado está fora do módulo: o S3 envia uma mensagem de teste para a fila no momento em que a notificação é configurada, e falha se a fila não permitir `s3.amazonaws.com`. Por isso quem consome precisa de `depends_on` na policy da fila. O [exemplo](../example/main.tf) mostra a ordem.

`aws_s3_bucket_notification` é um recurso único por bucket: ele substitui toda a configuração de notificação. Por isso o módulo recebe uma lista de filas, em vez de deixar o consumidor criar notificações por fora.
