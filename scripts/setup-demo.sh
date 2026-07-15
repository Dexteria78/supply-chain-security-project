#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
CLUSTER=${CLUSTER:-scs}
KYVERNO_VERSION=${KYVERNO_VERSION:-v1.18.1}

cd "$ROOT"

if ! kind get clusters 2>/dev/null | grep -qx "$CLUSTER"; then
  kind create cluster --name "$CLUSTER" --config cluster/kind-config.yaml
fi

kubectl cluster-info --context "kind-$CLUSTER" >/dev/null

if ! kubectl get namespace kyverno >/dev/null 2>&1; then
  kubectl create -f "https://github.com/kyverno/kyverno/releases/download/${KYVERNO_VERSION}/install.yaml"
fi

kubectl -n kyverno rollout status deploy/kyverno-admission-controller --timeout=180s
kubectl create namespace app --dry-run=client -o yaml | kubectl apply -f -

# Pour un package GHCR privé, fournir un PAT read:packages sans l'écrire sur disque.
if [[ -n "${GHCR_TOKEN:-}" ]]; then
  kubectl -n app create secret docker-registry ghcr-creds \
    --docker-server=ghcr.io \
    --docker-username="${GHCR_USER:-Dexteria78}" \
    --docker-password="$GHCR_TOKEN" \
    --dry-run=client -o yaml | kubectl apply -f -
fi

kubectl apply -f policies/kyverno/
kubectl wait --for=condition=Ready clusterpolicy --all --timeout=180s
kubectl get clusterpolicy

if grep -q 'REMPLACEZ_PAR_VOTRE_DIGEST' k8s/deployment.yaml; then
  echo "k8s/deployment.yaml ne contient pas encore le digest CI." >&2
  exit 1
fi

kubectl apply -f k8s/deployment.yaml
kubectl -n app rollout status deployment/scs-demo-app --timeout=180s
kubectl -n app get pods -o wide

echo "Cas nominal accepté. API disponible sur http://localhost:8080/health"
