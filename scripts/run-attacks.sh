#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
EVIDENCE="$ROOT/livrables/preuves"
UNSIGNED_FILE="$ROOT/livrables/unsigned-digest.txt"
TAMPERED_FILE="$ROOT/livrables/tampered-digest.txt"

mkdir -p "$EVIDENCE"

expect_rejected() {
  local name=$1
  shift
  local output="$EVIDENCE/kyverno-${name}.txt"

  if "$@" >"$output" 2>&1; then
    echo "ECHEC: ${name} a été accepté alors qu'un refus était attendu." >&2
    return 1
  fi

  echo "OK: ${name} refusé"
  sed -n '1,12p' "$output"
}

[[ -s "$UNSIGNED_FILE" ]] || { echo "Digest non signé absent: $UNSIGNED_FILE" >&2; exit 1; }
[[ -s "$TAMPERED_FILE" ]] || { echo "Digest altéré absent: $TAMPERED_FILE" >&2; exit 1; }

UNSIGNED_DIGEST=$(<"$UNSIGNED_FILE")
TAMPERED_DIGEST=$(<"$TAMPERED_FILE")

expect_rejected unsigned kubectl run pirate --image="$UNSIGNED_DIGEST" -n app --restart=Never
expect_rejected tampered kubectl run tampered --image="$TAMPERED_DIGEST" -n app --restart=Never
expect_rejected registry kubectl run fromdockerhub --image="docker.io/library/nginx@sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa" -n app --restart=Never
expect_rejected latest kubectl run uselatest --image="ghcr.io/dexteria78/demo:latest" -n app --restart=Never

kubectl -n app get deployment/scs-demo-app
kubectl -n app get pods -o wide
echo "Toutes les attaques ont été bloquées; preuves dans $EVIDENCE."
