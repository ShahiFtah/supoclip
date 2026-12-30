#!/usr/bin/env bash
# Gratis lokal SupoClip (Whisper + Ollama) for Mac og Linux.
set -euo pipefail
cd "$(dirname "$0")/.."
MODEL="${1:-llama3.2}"

stopp() { echo "STOPP: $1" >&2; exit 1; }
command -v docker >/dev/null || stopp "Installer Docker Desktop: https://www.docker.com/products/docker-desktop/"
docker info >/dev/null 2>&1 || stopp "Start Docker Desktop og prøv igjen."
command -v ollama >/dev/null || stopp "Installer Ollama: https://ollama.com"
command -v openssl >/dev/null || stopp "openssl mangler."

echo "Henter modellen $MODEL ..."
ollama pull "$MODEL" || stopp "Kunne ikke hente modellen. Er Ollama startet?"

if [[ -f .env ]]; then
  echo ".env finnes fra før og blir ikke endret."
else
  tmp=$(mktemp .env.XXXXXX)
  trap 'rm -f "$tmp"' EXIT
  sed -e "s|^BETTER_AUTH_SECRET=.*|BETTER_AUTH_SECRET=$(openssl rand -hex 32)|" \
      -e "s|^BACKEND_AUTH_SECRET=.*|BACKEND_AUTH_SECRET=$(openssl rand -hex 32)|" \
      -e "s|^APP_SETTINGS_ENCRYPTION_KEY=.*|APP_SETTINGS_ENCRYPTION_KEY=$(openssl rand -hex 32)|" \
      -e "s|^TRANSCRIPTION_PROVIDER=.*|TRANSCRIPTION_PROVIDER=whisper|" \
      -e "s|^WHISPER_MODEL_SIZE=.*|WHISPER_MODEL_SIZE=small|" \
      -e "s|^LLM=.*|LLM=ollama:$MODEL|" \
      -e "s|^YOUTUBE_PREFLIGHT_TIMEOUT_SECONDS=.*|YOUTUBE_PREFLIGHT_TIMEOUT_SECONDS=60|" \
      .env.example > "$tmp"
  chmod 600 "$tmp"
  mv "$tmp" .env
  echo "Laget .env med nye, hemmelige nøkler."
fi

echo "Bygger og starter SupoClip. Første gang tar det en stund."
docker compose up -d --build --wait || stopp "Oppstart feilet. Kjør: docker compose ps og docker compose logs --tail=80"
echo "Ferdig! Åpne http://localhost:3107"
