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

## AWS Learner Lab architecture

- VPC: `10.103.0.0/16`; public subnet `10.103.1.0/24`; private subnet `10.103.2.0/24`.
- EC2: two t3.medium instances, public k3s control-plane/NAT and private worker; SSM administration.
- PostgreSQL and ClickHouse run on the private worker with persistent volumes; application exposure uses Traefik.
- CI: [Research Datasets CI](https://github.com/tabys-nawan/dv-s23070249-9184-campus-platform/actions). ECR holds immutable commit-tagged images.
- Backups: PostgreSQL CronJob at 03:44 UTC, targeting private S3; required retention 14 days.

## Architecture decision records and validation

- [AWS network](docs/adr/0001-aws-network.md)
- [Kubernetes and persistence](docs/adr/0002-k3s-persistence.md)
- [Observability](docs/adr/0003-observability.md)
- [Release and backup](docs/adr/0004-release-backup.md)
- [Observed results and outstanding checks](docs/validation.md)

The lab deployment is not a production HA system. See the validation record for what has and has not been independently verified.
