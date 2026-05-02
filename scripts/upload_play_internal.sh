#!/usr/bin/env bash
# Загрузка APK или AAB на дорожку Google Play (internal / alpha / beta).
# Это не заменяет публикацию по SSH, но даёт:
#   — автоматические проверки Play Console (pre-launch / политики);
#   — установку тестировщикам «из Play», без тех же предупреждений, что у чистого sideload.
#
# Важно: предупреждение Play Protect при установке APK с вашего сайта может оставаться —
# это нормально для приложений вне магазина. Полностью убирается только установка из Play.
#
# Требования:
#   1) Установить fastlane: https://docs.fastlane.tools/getting-started/android/setup/
#   2) Play Console → Настройки → Доступ к API → связать проект → создать сервис-аккаунт → JSON ключ.
#   3) Выдать сервис-аккаунту роль «Релиз приложений» для приложения в Play Console.
#   4) Тот же upload-ключ подписи, что зарегистрирован в Play App Signing (ваш release keystore).
#
# Env:
#   GOOGLE_PLAY_JSON_KEY — путь к JSON сервис-аккаунта (обязательно)
#   PACKAGE_NAME         — applicationId (по умолчанию из проекта: com.familychat.app)
#   TRACK                — internal | alpha | beta (по умолчанию internal)
#   ARTIFACT             — путь к .apk или .aab (по умолчанию: dist/app-arm64-v8a-release.apk)
#
# Пример:
#   GOOGLE_PLAY_JSON_KEY=~/secure/play-api.json ./scripts/upload_play_internal.sh
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$PROJECT_ROOT"

LOG_FILE="${LOG_FILE:-$PROJECT_ROOT/.cursor-play-upload.log}"
: >"$LOG_FILE"

JSON_KEY="${GOOGLE_PLAY_JSON_KEY:-}"
PACKAGE_NAME="${PACKAGE_NAME:-com.familychat.app}"
TRACK="${TRACK:-internal}"
DIST_DIR="${DIST_DIR:-$PROJECT_ROOT/dist}"
ARTIFACT="${ARTIFACT:-}"

if [[ -z "$JSON_KEY" ]]; then
  echo "error: set GOOGLE_PLAY_JSON_KEY to the Play Console service account JSON path" | tee -a "$LOG_FILE"
  exit 1
fi
if [[ ! -f "$JSON_KEY" ]]; then
  echo "error: GOOGLE_PLAY_JSON_KEY file not found: $JSON_KEY" | tee -a "$LOG_FILE"
  exit 1
fi

if [[ -z "$ARTIFACT" ]]; then
  for cand in \
    "$DIST_DIR/app-arm64-v8a-release.apk" \
    "$DIST_DIR/app-release.apk"; do
    if [[ -f "$cand" ]]; then
      ARTIFACT="$cand"
      break
    fi
  done
fi
if [[ -z "$ARTIFACT" || ! -f "$ARTIFACT" ]]; then
  echo "error: set ARTIFACT to an existing .apk or .aab, or build into dist/ first" | tee -a "$LOG_FILE"
  exit 1
fi

if ! command -v fastlane >/dev/null 2>&1; then
  echo "error: fastlane not found. Install: https://docs.fastlane.tools/getting-started/android/setup/" | tee -a "$LOG_FILE"
  exit 1
fi

echo "Uploading to Play ($TRACK): $ARTIFACT" | tee -a "$LOG_FILE"
echo "Package: $PACKAGE_NAME" | tee -a "$LOG_FILE"

ARGS=(
  supply
  --json_key "$JSON_KEY"
  --package_name "$PACKAGE_NAME"
  --track "$TRACK"
  --skip_upload_metadata
  --skip_upload_images
  --skip_upload_screenshots
)

case "$ARTIFACT" in
  *.aab)
    ARGS+=(--aab "$ARTIFACT")
    ;;
  *.apk)
    ARGS+=(--apk "$ARTIFACT")
    ;;
  *)
    echo "error: ARTIFACT must be .apk or .aab" | tee -a "$LOG_FILE"
    exit 1
    ;;
esac

fastlane "${ARGS[@]}" >>"$LOG_FILE" 2>&1

echo "Done. Log: $LOG_FILE"
echo "Play Console → Тестирование → Internal testing — назначьте пользователей и установите из Play."
