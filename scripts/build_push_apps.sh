#!/usr/bin/env bash
set -euo pipefail

DOCKERHUB_NAMESPACE="${DOCKERHUB_NAMESPACE:-wwongpai}"
PLATFORM="${PLATFORM:-linux/arm64}"

echo "Building and pushing Spring Boot base image..."
docker buildx build \
  --platform "${PLATFORM}" \
  -t "${DOCKERHUB_NAMESPACE}/springboot-ssi-demo:latest" \
  -f springboot-app/Dockerfile springboot-app \
  --push

echo "Building and pushing Laravel base image..."
docker buildx build \
  --platform "${PLATFORM}" \
  -t "${DOCKERHUB_NAMESPACE}/laravel-ssi-demo:latest" \
  -f laravel-app/Dockerfile laravel-app \
  --push
