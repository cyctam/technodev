#!/usr/bin/env bash
set -euo pipefail

aws sts get-caller-identity

aws ecr get-login-password --region "$AWS_REGION" | docker login --username AWS --password-stdin "$ECR_REGISTRY"

docker build --provenance=false --platform linux/amd64 -t "$USER_API_REPO:latest" ../lambda/user-api && docker push "$USER_API_REPO:latest"
docker build --provenance=false --platform linux/amd64 -t "$ORDER_API_REPO:latest" ../lambda/order-api && docker push "$ORDER_API_REPO:latest"
docker build --provenance=false --platform linux/amd64 -t "$NOTIF_WORKER_REPO:latest" ../lambda/notification-worker && docker push "$NOTIF_WORKER_REPO:latest"
docker build --provenance=false --platform linux/amd64 -t "$WEBSOCKET_API_REPO:latest" ../lambda/websocket-api && docker push "$WEBSOCKET_API_REPO:latest"

echo "All images pushed successfully."