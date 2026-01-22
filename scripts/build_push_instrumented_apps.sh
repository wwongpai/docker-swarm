#!/usr/bin/env bash
set -euo pipefail

DOCKERHUB_NAMESPACE="${DOCKERHUB_NAMESPACE:-wwongpai}"
PLATFORM="${PLATFORM:-linux/arm64}"

echo "Building and pushing Spring Boot instrumented image..."
docker buildx build \
  --platform "${PLATFORM}" \
  -t "${DOCKERHUB_NAMESPACE}/springboot-ssi-demo-instrumented:latest" \
  -f springboot-app/Dockerfile.instrumented springboot-app \
  --push

echo "Building and pushing Laravel instrumented image..."
docker buildx build \
  --platform "${PLATFORM}" \
  -t "${DOCKERHUB_NAMESPACE}/laravel-ssi-demo-instrumented:latest" \
  -f laravel-app/Dockerfile.instrumented laravel-app \
  --push
