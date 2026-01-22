#!/usr/bin/env bash
set -euo pipefail

DOCKERHUB_NAMESPACE="${DOCKERHUB_NAMESPACE:-wwongpai}"

IMAGES=(
  "maven:3.9-eclipse-temurin-17"
  "eclipse-temurin:17-jre"
  "composer:2"
  "php:8.4-apache"
)

for image in "${IMAGES[@]}"; do
  echo "Pulling ${image}..."
  docker pull "${image}"
  echo "Tagging ${image} -> ${DOCKERHUB_NAMESPACE}/${image}"
  docker tag "${image}" "${DOCKERHUB_NAMESPACE}/${image}"
  echo "Pushing ${DOCKERHUB_NAMESPACE}/${image}..."
  docker push "${DOCKERHUB_NAMESPACE}/${image}"
done
