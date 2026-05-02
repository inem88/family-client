#!/usr/bin/env bash
# Публикация APK и app.json на сервер по SSH.
#
# Требует: ssh/scp доступ к хосту (по умолчанию target — hostname из ~/.ssh/config).
#
# Env:
#   SSH_TARGET   — хост из ssh (по умолчанию: lab)
#   REMOTE_DIR   — каталог на сервере (по умолчанию: /opt/apps/distr/prod/messenger/files)
#   PUBLIC_BASE_URL — базовый URL для ссылок в app.json (по умолчанию: …/update-service)
#   DIST_DIR     — локальная папка с apk (по умолчанию: ./dist)
#   PUBSPEC      — путь к pubspec для чтения version (по умолчанию: ./pubspec.yaml)
#   PLAY_INTERNAL_UPLOAD=1 — после SSH загрузить тот же билд в Google Play Internal (нужны fastlane + GOOGLE_PLAY_JSON_KEY; см. scripts/upload_play_internal.sh)
#
# Пример:
#   ./publish.sh
#   PUBLIC_BASE_URL=https://example.com/files ./publish.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

LOG_FILE="${LOG_FILE:-$SCRIPT_DIR/.cursor-publish.log}"
: >"$LOG_FILE"

SSH_TARGET="${SSH_TARGET:-lab}"
REMOTE_DIR="${REMOTE_DIR:-/opt/apps/distr/prod/messenger/files}"
DIST_DIR="${DIST_DIR:-$SCRIPT_DIR/dist}"
PUBSPEC="${PUBSPEC:-$SCRIPT_DIR/pubspec.yaml}"

PUBLIC_BASE_URL="${PUBLIC_BASE_URL:-https://messenger.bewised.ru/update-service}"
PUBLIC_BASE_URL="${PUBLIC_BASE_URL%/}"

shopt -s nullglob
APK_FILES=("$DIST_DIR"/*.apk)
shopt -u nullglob
if [[ ${#APK_FILES[@]} -eq 0 ]]; then
  echo "error: no APK in $DIST_DIR (run build-apk.sh first)" | tee -a "$LOG_FILE"
  exit 1
fi

META="$(
  python3 - <<'PY' "$PUBSPEC"
import re, json, sys
path = sys.argv[1]
with open(path, encoding="utf-8") as f:
    m = re.search(r"^version:\s*([^\s#]+)", f.read(), re.M)
if not m:
    raise SystemExit("no version: in pubspec")
full = m.group(1).strip()
if "+" in full:
    name, build = full.split("+", 1)
    print(json.dumps({"version": name.strip(), "version_code": int(build.strip())}))
else:
    print(json.dumps({"version": full, "version_code": 0}))
PY
)"

VERSION_NAME="$(echo "$META" | python3 -c "import json,sys; print(json.load(sys.stdin)['version'])")"
VERSION_CODE="$(echo "$META" | python3 -c "import json,sys; print(json.load(sys.stdin)['version_code'])")"

echo "[1/3] Uploading APK(s) to ${SSH_TARGET}:${REMOTE_DIR}/" | tee -a "$LOG_FILE"
ssh "$SSH_TARGET" "mkdir -p '$REMOTE_DIR'" >>"$LOG_FILE" 2>&1
for f in "${APK_FILES[@]}"; do
  base="$(basename "$f")"
  scp "$f" "$SSH_TARGET:$REMOTE_DIR/$base" >>"$LOG_FILE" 2>&1
done

JSON_LOCAL="$(mktemp)"
trap 'rm -f "$JSON_LOCAL"' EXIT

python3 - "$JSON_LOCAL" "$PUBLIC_BASE_URL" "$VERSION_NAME" "$VERSION_CODE" "$DIST_DIR" <<'PY' >>"$LOG_FILE" 2>&1
import json, os, sys

path, base, version, code, dist = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4]), sys.argv[5]
payload = {
    "version": version,
    "version_code": code,
    "url": f"{base}/app-arm64-v8a-release.apk",
    "urls": {
        "arm64-v8a": f"{base}/app-arm64-v8a-release.apk",
        "armeabi-v7a": f"{base}/app-armeabi-v7a-release.apk",
        "x86_64": f"{base}/app-x86_64-release.apk",
    },
}
only_fat = os.path.isfile(os.path.join(dist, "app-release.apk")) and not os.path.isfile(
    os.path.join(dist, "app-arm64-v8a-release.apk")
)
if only_fat:
    payload["url"] = f"{base}/app-release.apk"
    del payload["urls"]
with open(path, "w", encoding="utf-8") as f:
    json.dump(payload, f, indent=2, ensure_ascii=False)
    f.write("\n")
PY

echo "[2/3] Uploading app.json" | tee -a "$LOG_FILE"
scp "$JSON_LOCAL" "$SSH_TARGET:$REMOTE_DIR/app.json" >>"$LOG_FILE" 2>&1

echo "[3/3] Published version ${VERSION_NAME}+${VERSION_CODE}" | tee -a "$LOG_FILE"
cat "$JSON_LOCAL" | tee -a "$LOG_FILE"

if [[ "${PLAY_INTERNAL_UPLOAD:-0}" == "1" ]]; then
  echo "[4/4] PLAY_INTERNAL_UPLOAD=1 → Google Play Internal (optional)" | tee -a "$LOG_FILE"
  if [[ -z "${GOOGLE_PLAY_JSON_KEY:-}" ]]; then
    echo "warning: GOOGLE_PLAY_JSON_KEY not set; skip Play upload. See scripts/upload_play_internal.sh" | tee -a "$LOG_FILE"
  else
    bash "$SCRIPT_DIR/scripts/upload_play_internal.sh" >>"$LOG_FILE" 2>&1 || {
      echo "warning: Play upload failed (see log). SSH publish already completed." | tee -a "$LOG_FILE"
    }
  fi
fi

echo "Log: $LOG_FILE"
