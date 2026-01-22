#!/usr/bin/env bash
set -euo pipefail

DOCKERHUB_NAMESPACE="${DOCKERHUB_NAMESPACE:-wwongpai}"
AGENT_TAG="${AGENT_TAG:-latest}"

echo "Pulling Datadog Agent image..."
docker pull "datadog/agent:${AGENT_TAG}"

echo "Tagging for ${DOCKERHUB_NAMESPACE}..."
docker tag "datadog/agent:${AGENT_TAG}" "${DOCKERHUB_NAMESPACE}/datadog-agent:${AGENT_TAG}"

echo "Pushing to Docker Hub..."
docker push "${DOCKERHUB_NAMESPACE}/datadog-agent:${AGENT_TAG}"
