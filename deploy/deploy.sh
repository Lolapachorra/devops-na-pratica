#!/usr/bin/env bash
# Deploy da API usando containers, com health check e rollback automático.
# Uso: ./deploy/deploy.sh <imagem> [porta]
#   ex: ./deploy/deploy.sh ghcr.io/lolapachorra/devops-na-pratica:latest 3000
set -euo pipefail

IMAGE="${1:?informe a imagem, ex: ghcr.io/lolapachorra/devops-na-pratica:latest}"
PORT="${2:-3000}"
NAME="devops-api"

echo ">> Baixando $IMAGE"
docker pull "$IMAGE" 2>/dev/null || echo "   (usando imagem local)"

# Guarda a imagem em execução para rollback
PREVIOUS="$(docker inspect --format '{{.Config.Image}}' "$NAME" 2>/dev/null || true)"

start() {
  docker rm -f "$NAME" >/dev/null 2>&1 || true
  docker run -d --name "$NAME" --restart unless-stopped \
    -p "$PORT:3000" --log-opt max-size=10m --log-opt max-file=3 "$1" >/dev/null
}

healthy() {
  for _ in $(seq 1 15); do
    curl -fs "http://localhost:$PORT/health" >/dev/null && return 0
    sleep 2
  done
  return 1
}

echo ">> Subindo container $NAME na porta $PORT"
start "$IMAGE"

if healthy; then
  echo ">> Deploy OK: $(curl -s "http://localhost:$PORT/health")"
  exit 0
fi

echo "!! Health check falhou. Logs:"
docker logs --tail 50 "$NAME" || true
if [ -n "$PREVIOUS" ] && [ "$PREVIOUS" != "$IMAGE" ]; then
  echo "!! Rollback para $PREVIOUS"
  start "$PREVIOUS"
  healthy && echo ">> Rollback OK"
fi
exit 1
