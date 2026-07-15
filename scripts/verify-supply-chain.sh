#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
REF_FILE=${REF_FILE:-"$ROOT/livrables/image-digest.txt"}
IDENTITY='https://github.com/Dexteria78/supply-chain-security-project/.github/workflows/supply-chain.yml@refs/heads/main'
ISSUER='https://token.actions.githubusercontent.com'

[[ -s "$REF_FILE" ]] || { echo "Digest absent: $REF_FILE" >&2; exit 1; }
REF=$(<"$REF_FILE")

cosign verify \
  --certificate-identity "$IDENTITY" \
  --certificate-oidc-issuer "$ISSUER" \
  "$REF" | jq 'map({digest: .critical.image["docker-manifest-digest"], subject: .optional.Subject, issuer: .optional.Issuer})'

cosign verify-attestation \
  --certificate-identity "$IDENTITY" \
  --certificate-oidc-issuer "$ISSUER" \
  --type cyclonedx \
  "$REF" | jq -r '.payload' | base64 -d | jq '{predicateType, subject}'

cosign verify-attestation \
  --certificate-identity "$IDENTITY" \
  --certificate-oidc-issuer "$ISSUER" \
  --type slsaprovenance02 \
  "$REF" | jq -r '.payload' | base64 -d | jq '{predicateType, builder: .predicate.builder, source: .predicate.invocation.configSource}'

cosign tree "$REF"
