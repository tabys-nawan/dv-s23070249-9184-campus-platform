# Final project validation record

This is a record of the lab outputs observed during implementation, not a substitute for screenshots or a fresh deployment test.

| Area | Observed result | Evidence / caveat |
|---|---|---|
| Network | VPC 10.103.0.0/16 available | Terraform files in infra/ |
| Cluster | Two k3s nodes Ready | 10.103.1.254 and 10.103.2.99 |
| Databases | PostgreSQL and ClickHouse Running on worker | Two Bound PVCs, internal ClusterIP Services |
| App | Two replicas Running | Private ingress /healthz returned status ok |
| Tests | 8 passed, 2 warnings | Local pytest |
| CI | Lint and Unit Tests; Docker Build passed | [Actions run 50380473406](https://github.com/tabys-nawan/dv-s23070249-9184-campus-platform/actions/runs/50380473406) |
| Registry | ECR immutable repository, commit tags d335940 and f648103 | Both tags referred to the same image digest; not proof of distinct-version rollback |
| Monitoring | Prometheus and Grafana Running | Original p95 rule threshold 0.7 seconds shown after restore |
| IAM | Application assumed LabRole | STS response; no static credentials needed |
| Backup | PostgreSQL CronJob and manual backup Job Complete 1/1 | 44 3 * * *, Etc/UTC; job completion in 13 seconds |

## Pending verification

- Public health endpoint, HPA scale-out, Loki/Alloy ingestion, ClickHouse analytical query and dashboard/alert firing evidence.
- S3 object existence and lifecycle policy (14 days), successful restore and attachment storage backend.
- Export sanitized Kubernetes manifests to this repository; do not add any Secret values, Terraform state, kubeconfig, temporary credentials or join tokens.
- Automated CD, distinct-image rollback, secret management and security scan remain unverified.
- Document actual PRs and releases; do not fabricate historical activity.
