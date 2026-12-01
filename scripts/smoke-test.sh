#!/usr/bin/env bash
set -euo pipefail
EXPECTED="${1:?Usage : smoke-test.sh <version attendue>}"
URL="http://localhost:8000/health"
echo "Test de fumée sur ${URL} (version attendue : ${EXPECTED})"
for i in $(seq 1 20); do
  # -s sans -S : pas de message d'erreur pendant que l'application démarre
  if BODY=$(curl -fs "$URL"); then
    echo "Réponse reçue (tentative ${i}) : ${BODY}"
    if echo "$BODY" | grep -q "\"version\":\"${EXPECTED}\""; then
      echo "OK : version ${EXPECTED} déployée"
      exit 0
    fi
    echo "Version inattendue : attendu ${EXPECTED}"; exit 1
  fi
  echo "Tentative ${i}/20 : l'application ne répond pas encore"
  sleep 2
done
echo "L'application ne répond pas"; exit 1
