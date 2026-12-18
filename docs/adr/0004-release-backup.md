# ADR 0004: Image versioning, credentials and backups

## Context
Learner Lab uses temporary credentials and an existing instance role. The project requires a daily backup at 03:44 UTC with 14-day retention.

## Decision
Run lint, tests and image build in GitHub Actions. Store images in immutable ECR using commit-derived tags. Publish and deploy using the lab's AWS credentials and kubectl; do not commit credentials or Kubernetes Secret values. Use a PostgreSQL backup CronJob with schedule `44 3 * * *` and timezone `Etc/UTC`, uploading to the private S3 bucket. Set S3 lifecycle retention to 14 days for backup objects.

## Alternatives
Creating dedicated IAM roles and using OIDC would improve isolation, but may be unavailable in Learner Lab. A native backup service would add dependencies and cost.

## Consequences
CI, ECR image publication, role access and a manually triggered backup Job succeeded. Automated deployment, retention configuration, a verified restore, secret rotation and distinct-image rollback require independent evidence. LabRole access is broader than recommended for production. Temporary ECR pull credentials must be refreshed as needed.
