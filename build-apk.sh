#!/usr/bin/env bash
# Сборка release APK в Docker. Перед сборкой обновляет pubspec из удалённого app.json
# (patch +1, version_code +1), если не задано SKIP_VERSION_BUMP=1.
#
# Env:
#   MANIFEST_URL          — URL app.json (по умолчанию kAndroidUpdateManifestUrl / тот же хост)
#   ALLOW_MISSING_MANIFEST=1 — если JSON недоступен, взять версию из локального pubspec и +1
#   SKIP_VERSION_BUMP=1   — не трогать pubspec
#   SPLIT_PER_ABI=1       — передаётся в Docker (по умолчанию 1): split APK по ABI
#   OUTPUT_DIR            — куда копировать артефакты (по умолчанию ./dist)
#   IMAGE_TAG, DOCKERFILE, TMP_CONTAINER — как раньше
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

LOG_FILE="${LOG_FILE:-$SCRIPT_DIR/.cursor-build-apk.log}"
: >"$LOG_FILE"

MANIFEST_URL="${MANIFEST_URL:-https://messenger.bewised.ru/update-service/app.json}"
ALLOW_MISSING_MANIFEST="${ALLOW_MISSING_MANIFEST:-0}"
SKIP_VERSION_BUMP="${SKIP_VERSION_BUMP:-0}"
SPLIT_PER_ABI="${SPLIT_PER_ABI:-1}"
OUTPUT_DIR="${OUTPUT_DIR:-$SCRIPT_DIR/dist}"
IMAGE_TAG="${IMAGE_TAG:-vocechat-client-apk}"
DOCKERFILE="${DOCKERFILE:-Dockerfile.android}"
TMP_CONTAINER="${TMP_CONTAINER:-voce-apk-tmp}"

if [[ "$SKIP_VERSION_BUMP" != "1" ]]; then
  echo "[0/4] Bumping version (manifest: $MANIFEST_URL)" | tee -a "$LOG_FILE"
  export MANIFEST_URL
  if [[ "$ALLOW_MISSING_MANIFEST" == "1" ]]; then
    export ALLOW_MISSING_MANIFEST=1
  else
    unset ALLOW_MISSING_MANIFEST 2>/dev/null || true
  fi
  BUMP_LOG="$(
    python3 "$SCRIPT_DIR/scripts/bump_pubspec_from_manifest.py" \
      --manifest "$MANIFEST_URL" \
      --pubspec "$SCRIPT_DIR/pubspec.yaml" 2>&1
  )" || {
    echo "$BUMP_LOG" | tee -a "$LOG_FILE"
    exit 1
  }
  echo "$BUMP_LOG" | tee -a "$LOG_FILE"
  eval "$(echo "$BUMP_LOG" | grep '^NEW_')"
else
  echo "[0/4] Skip version bump (SKIP_VERSION_BUMP=1)" | tee -a "$LOG_FILE"
fi

echo "[1/4] Building Docker image: $IMAGE_TAG (SPLIT_PER_ABI=$SPLIT_PER_ABI)" | tee -a "$LOG_FILE"
DOCKER_BUILDKIT=1 docker build --network=host \
  --build-arg "SPLIT_PER_ABI=$SPLIT_PER_ABI" \
  -f "$DOCKERFILE" -t "$IMAGE_TAG" . >>"$LOG_FILE" 2>&1

echo "[2/4] Extracting APK(s) from image → $OUTPUT_DIR" | tee -a "$LOG_FILE"
mkdir -p "$OUTPUT_DIR"
docker rm -f "$TMP_CONTAINER" >/dev/null 2>&1 || true
docker create --name "$TMP_CONTAINER" "$IMAGE_TAG" >/dev/null

if [[ "$SPLIT_PER_ABI" == "1" ]]; then
  for name in \
    app-armeabi-v7a-release.apk \
    app-arm64-v8a-release.apk \
    app-x86_64-release.apk; do
    docker cp "$TMP_CONTAINER:/build/build/app/outputs/flutter-apk/$name" "$OUTPUT_DIR/$name"
  done
else
  docker cp "$TMP_CONTAINER:/build/build/app/outputs/flutter-apk/app-release.apk" "$OUTPUT_DIR/app-release.apk"
fi
docker rm "$TMP_CONTAINER" >/dev/null

echo "[3/4] Done" | tee -a "$LOG_FILE"
ls -lh "$OUTPUT_DIR"/*.apk | tee -a "$LOG_FILE"
if command -v sha256sum >/dev/null 2>&1; then
  (cd "$OUTPUT_DIR" && sha256sum ./*.apk) | tee -a "$LOG_FILE"
fi

echo "[4/4] Log: $LOG_FILE"
