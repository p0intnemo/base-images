#!/usr/bin/env bash
set -euo pipefail

mkdir -p reports
report_dir="$(realpath reports)"
date_tag="$(date +%F)"

images=(
  "aspnet local/base-images:aspnet"
  "aspnet-office local/base-images:aspnet-office"
  "kafka local/base-images:kafka"
  "kafka-ui local/base-images:kafka-ui"
  "keycloak local/base-images:keycloak"
  "nginx local/base-images:nginx"
  "wiremock local/base-images:wiremock"
)

for entry in "${images[@]}"; do
  read -r name image <<< "$entry"

  if ! docker image inspect "$image" >/dev/null 2>&1; then
    echo "Образ не найден: $image. Сначала соберите его." >&2
    exit 1
  fi

  echo "Сканирование $image..."
  docker run --rm \
    --mount "type=bind,source=$report_dir,target=/reports" \
    --mount "type=volume,source=trivy-cache-070,target=/root/.cache/trivy" \
    --mount "type=bind,source=/var/run/docker.sock,target=/var/run/docker.sock" \
    aquasec/trivy:0.70.0 image \
      --cache-dir /root/.cache/trivy \
      --image-src docker \
      --scanners vuln \
      --pkg-types os,library \
      --severity CRITICAL,HIGH \
      --exit-code 0 \
      --format table \
      --output "/reports/trivy-${name}-${date_tag}.txt" \
      "$image"
done

ls -lh "reports"/trivy-*-"$date_tag".txt