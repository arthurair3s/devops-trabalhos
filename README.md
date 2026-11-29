# Trabalhos de DevOps

Quatro trabalhos, cada um numa pasta própria, usando a mesma API
(`one-map-interactive-api`, .NET/EF Core/PostgreSQL — repo `one-map-interactive`).

| Trabalho | Onde |
|---|---|
| [k3s](k3s/) | [k3s/README.md](k3s/README.md) |
| [minikube](minikube/) | [minikube/README.md](minikube/README.md) |
| [terraform-floci](terraform-floci/) | [terraform-floci/README.md](terraform-floci/README.md) |
| [terraform-localstack](terraform-localstack/) | [terraform-localstack/README.md](terraform-localstack/README.md) |

`shared/init.sql` é o script de criação de tabelas (gerado via
`dotnet ef migrations script --idempotent`), reaproveitado no ConfigMap do trabalho de
k3s.
