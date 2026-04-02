#!/usr/bin/env bash
# docker-build-run.sh
# Build the Maven JAR, package into a Docker image, and run the container.
# Usage:
#   ./docker-build-run.sh            # development (default)
#   APP_ENV=production ./docker-build-run.sh

set -euo pipefail

IMAGE_NAME="huangrui-app:local"
CONTAINER_NAME="huangrui-app"
APP_ENV="${APP_ENV:-development}"

echo "==> [1/3] Building JAR with Maven..."
mvn package -DskipTests -q

echo "==> [2/3] Building Docker image: ${IMAGE_NAME}..."
docker build -t "${IMAGE_NAME}" .

echo "==> [3/3] Running container: ${CONTAINER_NAME}  (APP_ENV=${APP_ENV})..."
docker rm -f "${CONTAINER_NAME}" 2>/dev/null || true
docker run --rm \
  --name "${CONTAINER_NAME}" \
  -e "APP_ENV=${APP_ENV}" \
  "${IMAGE_NAME}"
