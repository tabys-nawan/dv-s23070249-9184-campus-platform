# Research Datasets Platform

CSS4003 DevOps 2 final project. The service is based on the official course starter template. See the course assignment and report requirements before submission.

## Local development

```bash
cp .env.example .env
# Set APP_OWNER and generate a strong SECRET_KEY before starting.
docker compose up --build
curl http://localhost:8000/readyz
```

Never commit `.env`, cloud credentials, private keys, Terraform state, or real passwords.

## Project configuration

- Application: Research datasets
- PostgreSQL as the self-hosted relational database
- ClickHouse analytics enabled
- Kubernetes: two-node k3s
- Logging: Loki + Alloy
- HPA CPU target: 70%
- Alert thresholds: error rate above 5%; p95 latency above 700 ms
- Scheduled backup: 03:44 UTC daily; retention: 14 days
- Password minimum length: 12; symbol not required

## Repository layout

`app/` service; `tests/` automated tests; `deploy/` local observability; `infra/` Terraform; `k8s/` Kubernetes; `ops/` backup and operations; `docs/` architecture and report evidence.

## Validation

```bash
make venv
make test
make lint
```
