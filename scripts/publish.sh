#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

AWS_REGION=us-east-1
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
ECR_REPO=dv-s23070249-9184-campus-platform
ECR_REGISTRY="$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com"
IMAGE_TAG=$(git rev-parse --short HEAD)
IMAGE_URI="$ECR_REGISTRY/$ECR_REPO:$IMAGE_TAG"

aws ecr get-login-password --region "$AWS_REGION" |
  docker login --username AWS --password-stdin "$ECR_REGISTRY"

if aws ecr describe-images \
  --region "$AWS_REGION" \
  --repository-name "$ECR_REPO" \
  --image-ids imageTag="$IMAGE_TAG" >/dev/null 2>&1; then
  echo "Image already exists: $IMAGE_URI"
else
  docker build -t "$IMAGE_URI" .
  docker push "$IMAGE_URI"
fi

echo "Release image: $IMAGE_URI"
