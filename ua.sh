#!/usr/bin/env bash
set -euo pipefail
BASE_DIR="$HOME/podman/upload-assistant"
ENV_FILE="$HOME/.secure/upload-assistant.env"
MEDIA_DIR="/mnt/c/Users/robsa/Encoding"
if [[ ! -f "$ENV_FILE" ]]; then
  echo "Missing secrets file: $ENV_FILE (chmod 600)" >&2
  exit 1
fi
if [[ ! -d "$MEDIA_DIR" ]]; then
  echo "Missing media directory: $MEDIA_DIR" >&2
  exit 1
fi
mkdir -p "$BASE_DIR/tmp"
ARGS=(--rm -it --cap-drop=ALL --security-opt=no-new-privileges:true)
ARGS+=(--env-file "$ENV_FILE")
ARGS+=(-v "$BASE_DIR/data/config.py:/Upload-Assistant/data/config.py:ro")
ARGS+=(-v "$BASE_DIR/tmp:/Upload-Assistant/tmp")
ARGS+=(-v "$MEDIA_DIR:/media:ro")
exec podman run "${ARGS[@]}" ghcr.io/audionut/upload-assistant:latest "$@"
