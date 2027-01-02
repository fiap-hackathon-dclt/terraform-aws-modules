# terraform-aws-modules

Biblioteca de módulos Terraform para AWS da **SolidaryTech**, versionada por tag e consumida pelo [`solidarytech-iac`](https://github.com/fiap-hackathon-dclt/solidarytech-iac).

Um módulo aqui encapsula **como** um recurso é criado: criptografia, rede, IAM e padrões de segurança que valem para qualquer ambiente. O **quê** e **onde** ficam no repositório de infraestrutura, que chama estes módulos passando valores.

## Origem

Esta biblioteca é a cópia da [biblioteca do ToggleMaster](https://github.com/fiap-tech-challenge-devops/terraform-aws-modules) na tag `v0.1.0`, onde os módulos foram construídos e validados ao longo das Fases 3 e 4. As adaptações para a SolidaryTech entram como tags novas, a partir da `v1.0.0`.

## Módulos

| Módulo | Provisiona |
|---|---|
| [`vpc`](vpc/) | VPC com subnets públicas e privadas em várias zonas, Internet Gateway, NAT Gateways e rotas |
| [`eks`](eks/) | Cluster EKS: control plane, managed node groups, add-ons, OIDC para IRSA, KMS para secrets, logs e access entries |
| [`eks-karpenter`](eks-karpenter/) | A parte AWS do Karpenter: role dos nós, IRSA do controller, fila de interrupção e regras do EventBridge |
| [`eks-aws-lb-controller`](eks-aws-lb-controller/) | A IRSA do AWS Load Balancer Controller, com a policy oficial |
| [`rds`](rds/) | Instância RDS, normal ou réplica de leitura, com subnet group, security group, KMS, senha no Secrets Manager e Enhanced Monitoring |
| [`dynamodb`](dynamodb/) | Tabela DynamoDB com GSI/LSI, TTL, cópia em outras regiões, Point-in-Time Recovery, Streams e KMS opcional |
| [`sqs`](sqs/) | Fila SQS Standard ou FIFO, com dead-letter queue e criptografia |
| [`elasticache`](elasticache/) | Redis ou Valkey em replication group, com criptografia em repouso e em trânsito |
| [`ecr`](ecr/) | Um ou mais repositórios de imagem com tag imutável, scan no push e lifecycle policy |
| [`s3`](s3/) | Bucket sem acesso público e sem ACLs, só TLS, com lifecycle e notificação para SQS |
| [`iam-irsa`](iam-irsa/) | Role IAM assumível por service accounts do cluster |
| [`secrets-manager`](secrets-manager/) | Segredo no Secrets Manager, como string ou mapa JSON |
| [`ec2`](ec2/) | Instância EC2 com IMDSv2, EBS criptografado e security group dedicado |

Cada módulo traz o próprio `README.md`, a pasta `doc/` e um `example/` executável, onde `terraform validate` verifica o contrato.

Os módulos de cluster **não instalam charts** e só exigem o provider `aws`. A instalação dos controladores fica com quem consome, pelo GitOps.

## Tags obrigatórias

O enunciado exige `Project=SolidaryTech`, `Environment=Production` e `CostCenter=NGO-Core` em **todos** os recursos de nuvem. Todo módulo aceita a variável `tags`, e o consumidor ainda pode declarar `default_tags` no provider.

Isso cobre o que o Terraform cria. Não cobre o que é criado depois, dentro do cluster: instâncias EC2 lançadas pelo Karpenter, volumes EBS do driver de disco e load balancers do Load Balancer Controller. Essas tags são configuradas nos próprios controladores, no repositório GitOps.

## Como consumir

Sempre por tag, nunca por `main`. Um módulo referenciado por branch muda sem aviso no próximo `plan`.

```hcl
module "vpc" {
  source = "git::https://github.com/fiap-hackathon-dclt/terraform-aws-modules.git//vpc?ref=vX.Y.Z"
  # ...
}
```

## Versionamento

Uma tag por repositório, em versionamento semântico, começando em **`v1.0.0`**, a primeira adaptada à SolidaryTech. A numeração do ToggleMaster (`v0.1.0`) não continua aqui ([ADR 0026](https://github.com/fiap-hackathon-dclt/.github/blob/main/docs/decisoes/0026-provider-aws-6-e-modulos-v1.md)).

**Uma tag publicada não muda.** O ruleset `tags-imutaveis` bloqueia mover e apagar qualquer tag `v*`; criar continua livre. É o que permite ao `solidarytech-iac` referenciar os módulos por tag, e não por hash de commit, sem que o Checkov precise reprovar ([ADR 0027](https://github.com/fiap-hackathon-dclt/.github/blob/main/docs/decisoes/0027-esteira-de-iac-e-stage-foundation.md)). Corrigir uma versão é publicar a próxima.

### O que mudou na v1.5.0

O que a recuperação de desastre em outra região precisa. Sem as opções novas, `rds` e `dynamodb` criam os mesmos recursos de antes.

| Mudança | Por quê |
|---|---|
| **`rds`: a variável `replicate_source_db`** | O banco nasce como réplica de leitura de outro, em outra região, e vira independente quando a variável volta a `null` ([ADR 0123](https://github.com/fiap-hackathon-dclt/.github/blob/main/docs/decisoes/0123-replica-do-banco-em-ohio-com-rpo-de-1-min-e-rto-de-1-h.md)) |
| **`dynamodb`: a variável `replica_regions`** | A tabela ganha uma cópia em cada região informada, com a mesma proteção contra exclusão ([ADR 0125](https://github.com/fiap-hackathon-dclt/.github/blob/main/docs/decisoes/0125-tabelas-do-dynamodb-globais.md)). O módulo passa a exigir o provider AWS `>= 6.9`, a primeira versão que protege a cópia |
| **`eks`: a role dos nós nasce mesmo sem node groups** | O cluster pode ser criado sem máquinas e ganhar os nós depois, desde que o `coredns` e o EBS CSI esperem por eles ([ADR 0126](https://github.com/fiap-hackathon-dclt/.github/blob/main/docs/decisoes/0126-cluster-de-ohio-pronto-sem-maquinas.md)). Quem já usa node groups não vê mudança; sem eles, a role passa a ser criada, a não ser com `create_node_iam_role = false` |

### O que mudou na v1.4.0

| Mudança | Por quê |
|---|---|
| **`eks`: a opção `before_compute` em `cluster_addons`** | O add-on marcado nasce antes dos nós. O `vpc-cni` era configurado depois deles, e os nós `t3.large` paravam em 29 pods, mesmo com prefix delegation ([desafio 0055](https://github.com/fiap-hackathon-dclt/.github/blob/main/docs/desafios/0055-nos-fixos-param-em-29-pods.md)). O padrão é `false`: sem a opção, nada muda |

### O que mudou na v1.3.0

| Mudança | Por quê |
|---|---|
| **`eks-aws-lb-controller`: a policy igual à oficial do controller v3.8.0** | A policy veio do ToggleMaster, da época do chart 1.8, e faltavam 11 ações: `ec2:DescribeIpamPools`, `ec2:DescribeRouteTables`, `ec2:GetSecurityGroupsForVpc`, `ec2:ValidateSecurityGroupQuotasForInterface`, `elasticloadbalancing:DescribeCapacityReservation`, `DescribeListenerAttributes`, `ModifyCapacityReservation`, `ModifyIpPools`, `ModifyListenerAttributes`, `SetRulePriorities` e `secretsmanager:CreateSecret`, restrita a segredos `elasticloadbalancing-nlb*` ([desafio 0035](https://github.com/fiap-hackathon-dclt/.github/blob/main/docs/desafios/0035-policy-do-lb-controller-desatualizada.md)). O arquivo volta a ser cópia literal do oficial, com a indentação original |

### O que mudou na v1.2.0

| Mudança | Por quê |
|---|---|
| **`eks-karpenter`: a policy do controller igual à oficial do Karpenter 1.15.3** | Faltavam 5 permissões de recursos posteriores à 1.3, de onde o módulo veio: `ec2:DescribeCapacityReservations`, `ec2:DescribeInstanceStatus`, `ec2:DescribePlacementGroups`, `ec2:RebootInstances` e `iam:ListInstanceProfiles`. Saiu o `ec2:DescribeAvailabilityZones`, que a oficial não usa ([desafio 0017](https://github.com/fiap-hackathon-dclt/.github/blob/main/docs/desafios/0017-policy-do-karpenter-da-era-1-3.md)). O Karpenter 1.15 é o exigido pelo EKS 1.37 |

### O que mudou na v1.1.0

| Mudança | Por quê |
|---|---|
| **Módulo novo, [`s3`](s3/)**, com provider AWS `>= 6.0` | O bucket de relatórios dos scanners da stage `infra` ([ADR 0019](https://github.com/fiap-hackathon-dclt/.github/blob/main/docs/decisoes/0019-relatorios-no-s3-importados-pelo-keda.md)), reaproveitável no DR. É o primeiro módulo escrito na SolidaryTech, e não copiado do ToggleMaster |
| **`rds`: sem regra de saída no security group** | O RDS não inicia conexões. O Trivy acusava `AWS-0104` (CRITICAL). Quem já aplicou a v1.0.0 vê a regra ser removida no próximo apply |
| **`vpc`: o security group padrão da VPC fica sem regras** | Ele não é usado. O Checkov acusava `CKV2_AWS_12` |

Os dois achados apareceram quando o `solidarytech-iac` passou a escanear o código dos módulos ([desafio 0015](https://github.com/fiap-hackathon-dclt/.github/blob/main/docs/desafios/0015-codigo-dos-modulos-sem-scan.md)).

### O que mudou na v1.0.0

Todos os módulos foram validados com o Terraform 1.17 e o provider AWS 6. Dois usavam `data.aws_region.current.name`, obsoleto no provider 6, e passaram para `data.aws_region.current.region`, que só existe a partir dele:

| Módulo | Provider AWS |
|---|---|
| `eks-aws-lb-controller`, `eks-karpenter` | `>= 6.0` |
| os demais | `>= 5.40` |
