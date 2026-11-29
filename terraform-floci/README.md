# Trabalho: Terraform + Floci (GCP simulado)

Infraestrutura GCP simulada no [floci-gcp](https://github.com/floci-io/floci-gcp): VPC +
subnet, VM do Compute Engine rodando a API `one-map-interactive-api` (via
`gce-container-declaration`) e Cloud SQL Postgres, com firewall e `authorized_networks`
restringindo o acesso ao banco só à VM.

## 1. Subir o Floci GCP

```bash
docker compose up -d
```

## 2. Credenciais / projeto

```bash
export GOOGLE_OAUTH_ACCESS_TOKEN=fake-token-floci
export TF_VAR_db_password=<sua-senha>
```

`project`, `region` etc. vêm de `environments/*.tfvars`.

## 3. Dois ambientes via Terraform workspaces

```bash
terraform init

terraform workspace new dev
terraform apply -var-file=environments/dev.tfvars

terraform workspace new hom
export TF_VAR_db_password=<outra-senha>
terraform apply -var-file=environments/hom.tfvars
```

Nomes de recursos levam o prefixo do ambiente (`dev-onemap-*` / `hom-onemap-*`).

## 4. Outputs

```bash
terraform workspace select dev
terraform output
# vm_ip, cloudsql_ip, ssh_private_key_path, ssh_command
```

## 5. Acessar a VM por SSH

```bash
docker ps --filter "name=floci-gcp-compute" --format "table {{.Names}}\t{{.Ports}}"
ssh -i $(terraform output -raw ssh_private_key_path) -p <porta-22-publicada> devops@localhost
```

## 6. API rodando na VM

```bash
curl http://localhost:<porta-8080-publicada>/health
curl http://localhost:<porta-8080-publicada>/ready
```

## Decisões de design

- Container-VM (`gce-container-declaration`) em vez de `startup-script` com Docker na mão.
- `google_compute_address` separado pro IP da VM, pra evitar ciclo de dependência com o
  Cloud SQL.
- `db_password` só via `TF_VAR_db_password`, nunca em `.tfvars`.
