#!/usr/bin/env bash
set -euo pipefail

kind delete cluster --name "${CLUSTER:-scs}"
docker rm -f scs-registry >/dev/null 2>&1 || true
