# Trabalho: Terraform + LocalStack (AWS simulada)

Infraestrutura AWS simulada no [LocalStack](https://github.com/localstack/localstack):
tabela DynamoDB, bucket S3 com versionamento, instância EC2 e Security Group liberando
só SSH e a porta da API.

## 1. Subir o LocalStack

```bash
docker compose up -d
curl http://localhost:4566/_localstack/health
```

A imagem `:latest` do LocalStack exige `LOCALSTACK_AUTH_TOKEN`; o `docker-compose.yml`
usa `4.14.0`, a última versão community sem isso.

## 2. Credenciais

```bash
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
```

## 3. Dois ambientes via Terraform workspaces

```bash
terraform init

terraform workspace new dev
terraform apply -var-file=environments/dev.tfvars

terraform workspace new hom
terraform apply -var-file=environments/hom.tfvars
```

Nomes de recursos levam o prefixo do ambiente (`dev-onemap-*` / `hom-onemap-*`).

## 4. Outputs

```bash
terraform workspace select dev
terraform output
# bucket_name, dynamodb_table_name, instance_id, instance_public_ip
```

## Decisões de design

- DynamoDB como banco: único com suporte real na edição community do LocalStack.
- EC2 em vez de Lambda/ECS Fargate, que dependem da edição Pro.
- `data "aws_ami"` resolve a AMI por filtro de nome em vez de ID fixo.
