#!/usr/bin/env bash
set -euo pipefail

docker compose up -d
echo "Janus gateway started. Demo pages: http://localhost:8086"
