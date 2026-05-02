#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

IMAGE_TAG="${IMAGE_TAG:-vocechat-client-apk}"
DOCKERFILE="${DOCKERFILE:-Dockerfile.android}"
OUTPUT_APK="${OUTPUT_APK:-app-release.apk}"
TMP_CONTAINER="${TMP_CONTAINER:-voce-apk-tmp}"

echo "[1/3] Building Docker image: $IMAGE_TAG"
DOCKER_BUILDKIT=1 docker build --network=host -f "$DOCKERFILE" -t "$IMAGE_TAG" .

echo "[2/3] Extracting APK from image"
docker rm -f "$TMP_CONTAINER" >/dev/null 2>&1 || true
docker create --name "$TMP_CONTAINER" "$IMAGE_TAG" >/dev/null
docker cp "$TMP_CONTAINER:/build/build/app/outputs/flutter-apk/app-release.apk" "$OUTPUT_APK"
docker rm "$TMP_CONTAINER" >/dev/null

echo "[3/3] Done"
ls -lh "$OUTPUT_APK"
if command -v sha256sum >/dev/null 2>&1; then
  sha256sum "$OUTPUT_APK"
fi
