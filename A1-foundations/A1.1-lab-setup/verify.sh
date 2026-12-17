#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
{
  echo "===== DEVOPS LAB VERIFICATION ====="
  date -Iseconds
  cat /etc/os-release
  git --version
  curl --version
  vim --version | sed -n '1p'
  unzip -v | sed -n '1p'
  java -version
  node -v
  docker version --format '{{.Server.Version}}'
  docker run --rm hello-world
  kubectl version --client
  kind version
  helm version --short
  echo "===== VERIFICATION COMPLETED ====="
} 2>&1 | tee setup-check.txt
