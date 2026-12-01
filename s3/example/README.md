# Exemplo de consumo do módulo S3

Cria um bucket de relatórios que expira os objetos em 30 dias e avisa uma fila SQS a cada `.json` novo. O `source` aponta para o módulo local (`../`), então o `terraform validate` daqui verifica o código desta cópia, e não o de uma tag publicada.

## Estrutura

```
example/
├── main.tf                  # fila, permissão do S3 na fila e chamada do módulo
├── variables.tf
├── outputs.tf
├── versions.tf
└── terraform.tfvars.example
```

## Como usar

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

## O que provisiona

- Bucket `demo-reports-<conta>`: sem acesso público, sem ACLs, SSE-S3, só TLS, objetos apagados em 30 dias
- Fila `demo-reports-uploads`, avisada a cada objeto `.json` criado

## Observação

A ordem importa. O S3 testa a fila no momento em que a notificação é configurada, e recusa se a fila ainda não permitir `s3.amazonaws.com`. Por isso o módulo tem `depends_on` na policy da fila. O ARN do bucket na condição é montado a partir do nome, e não do output do módulo, para não criar dependência circular.
