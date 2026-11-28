# DevOps na Prática

![CI/CD](https://github.com/Lolapachorra/devops-na-pratica/actions/workflows/ci.yml/badge.svg)

API REST simples de tarefas (Node.js, sem dependências) usada para demonstrar CI, CD, containers e IaC.

| Item | Onde |
|---|---|
| Código da API | `src/` |
| Testes automatizados (`node:test`) | `test/` |
| Pipeline CI/CD (GitHub Actions) | `.github/workflows/ci.yml` |
| Container | `Dockerfile`, `docker-compose.yml` |
| Script de deploy (com rollback) | `deploy/deploy.sh` |
| Infraestrutura como Código (Terraform/AWS) | `infra/` |

## Rodar local
```bash
npm start                    # http://localhost:3000/health
npm test
docker compose up --build    # mesma API em container
```

## Endpoints
- `GET /health` → `{ "status": "ok" }`
- `GET /metrics` → uptime, total de requisições e de tarefas
- `GET /tasks` → lista tarefas
- `POST /tasks` `{ "title": "..." }` → cria tarefa

Cada requisição gera uma linha de log em JSON no stdout (coletada por `docker logs`).

## Pipeline
1. **CI**: lint e testes (Node 20 e 22) + `terraform fmt/validate`
2. **Build da imagem** Docker + teste de fumaça do container
3. **Segurança**: scan de vulnerabilidades com Trivy (falha em HIGH/CRITICAL)
4. **Entrega**: publica `ghcr.io/lolapachorra/devops-na-pratica:<sha>` e `:latest`
5. **Deploy em homologação** com `deploy/deploy.sh` + testes de aceitação

## Deploy
```bash
./deploy/deploy.sh ghcr.io/lolapachorra/devops-na-pratica:latest 3000
```
Faz pull, sobe o container, espera o `/health` e faz rollback para a versão anterior se falhar.

## Produção (AWS)
```bash
cd infra
terraform init && terraform apply   # VPC, subnet, SG e EC2 que roda o deploy.sh
terraform destroy
```
