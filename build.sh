#!/usr/bin/env bash
set -euo pipefail

VERSION=${1:-$(date +%Y%m%d)}
IMAGE="janus-webrtc-gateway:${VERSION}"

echo "Building ${IMAGE}..."
docker build -t "${IMAGE}" .
echo "Done: ${IMAGE}"
