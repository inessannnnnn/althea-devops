#!/usr/bin/env bash
# ===================================================================
# Deploiement Blue/Green - Althea Systems (DCT 5.6)
# Bascule du trafic vers la nouvelle version puis verification ;
# en cas d'echec, le script rollback.ps1 retablit la version stable.
# ===================================================================
set -euo pipefail

NEW_TAG="${1:-althea-prod:latest}"
HEALTH_URL="${HEALTH_URL:-http://localhost:8080/health}"

echo "Deploiement de la version : ${NEW_TAG}"
docker rm -f althea-prod 2>/dev/null || true
docker run -d --name althea-prod -p 8080:8080 "${NEW_TAG}"

echo "Verification de sante..."
sleep 3
if curl -fs "${HEALTH_URL}" >/dev/null; then
  echo "Deploiement Blue/Green reussi."
else
  echo "Echec du health check - declenchement du rollback."
  exit 1
fi
