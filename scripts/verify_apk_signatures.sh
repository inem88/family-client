#!/usr/bin/env bash
# Проверка подписи APK и совпадения сертификата между split-артефактами.
#
# Порядок:
#   1) apksigner на хосте (ANDROID_HOME / PATH), если VERIFY_IN_DOCKER не always
#   2) иначе — apksigner в Docker (SDK в образе Flutter или VERIFY_DOCKER_IMAGE)
#   3) иначе — keytool + unzip на хосте
#
# Почему не «из контейнера сборки» автоматически: verify_apk_signatures.sh выполняется
# на хосте после docker cp; SDK в Dockerfile частично в BuildKit cache и может не попасть
# в финальный слой — надёжнее явный docker run с образом, где есть build-tools.
#
# Env:
#   OUTPUT_DIR, LOG_FILE, IMAGE_TAG, VERIFY_DOCKER_IMAGE, VERIFY_IN_DOCKER (never|auto|always)
set -euo pipefail
set -o pipefail

SCRIPT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUTPUT_DIR="${OUTPUT_DIR:-$SCRIPT_ROOT/dist}"
VERIFY_IN_DOCKER="${VERIFY_IN_DOCKER:-auto}"

log() {
  if [[ -n "${LOG_FILE:-}" ]]; then
    echo "$@" | tee -a "$LOG_FILE"
  else
    echo "$@"
  fi
}

resolve_apksigner() {
  if command -v apksigner >/dev/null 2>&1; then
    command -v apksigner
    return 0
  fi
  local home="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
  if [[ -n "$home" && -d "$home/build-tools" ]]; then
    local newest
    newest="$(find "$home/build-tools" -maxdepth 2 -type f -name apksigner 2>/dev/null | sort -V | tail -1)"
    if [[ -n "$newest" && -x "$newest" ]]; then
      echo "$newest"
      return 0
    fi
  fi
  return 1
}

resolve_verify_docker_image() {
  if [[ -n "${VERIFY_DOCKER_IMAGE:-}" ]]; then
    echo "$VERIFY_DOCKER_IMAGE"
    return 0
  fi
  if [[ -n "${IMAGE_TAG:-}" ]] && docker image inspect "$IMAGE_TAG" &>/dev/null; then
    echo "$IMAGE_TAG"
    return 0
  fi
  echo "ghcr.io/cirruslabs/flutter:stable"
}

cert_digest_line_host() {
  local apk="$1"
  local out
  out="$("$APKSIGNER" verify --print-certs "$apk" 2>&1)" || return 1
  echo "$out" | grep -iF 'SHA-256 digest' | head -1 | tr -d '\r'
}

cert_digest_line_keytool() {
  local apk="$1"
  local rsa_tmp inner
  rsa_tmp="$(mktemp)"
  trap 'rm -f "$rsa_tmp"' RETURN

  if ! unzip -p "$apk" 'META-INF/CERT.RSA' >"$rsa_tmp" 2>/dev/null; then
    inner="$(unzip -l "$apk" 2>/dev/null | awk '/META-INF\/.*\.RSA$/ { print $4; exit }')"
    [[ -z "${inner:-}" ]] && return 1
    unzip -p "$apk" "$inner" >"$rsa_tmp" || return 1
  fi

  if command -v keytool >/dev/null 2>&1; then
    keytool -printcert -file "$rsa_tmp" 2>/dev/null | grep -i 'SHA256:' | head -1 | tr -d '\r'
    return 0
  fi
  return 1
}

verify_in_docker() {
  if [[ "$VERIFY_IN_DOCKER" == "never" ]]; then
    return 1
  fi
  if ! command -v docker >/dev/null 2>&1; then
    log "[verify] Docker недоступен."
    return 1
  fi

  local img
  img="$(resolve_verify_docker_image)"
  log "[verify] Проверка в контейнере: $img"

  if ! docker image inspect "$img" &>/dev/null; then
    log "[verify] Образ не найден локально: docker pull $img"
    return 1
  fi

  local status
  if [[ -n "${LOG_FILE:-}" ]]; then
    docker run --rm -v "$OUTPUT_DIR:/apk:ro" "$img" bash -ce "$(docker_verify_inner)" 2>&1 | tee -a "$LOG_FILE"
    status="${PIPESTATUS[0]}"
  else
    docker run --rm -v "$OUTPUT_DIR:/apk:ro" "$img" bash -ce "$(docker_verify_inner)"
    status=$?
  fi
  [[ "$status" -eq 0 ]]
}

docker_verify_inner() {
  cat <<'INNER'
set -euo pipefail
APKSIGNER="$(find /opt/android-sdk-linux/build-tools -type f -name apksigner 2>/dev/null | sort -V | tail -1)"
if [[ -z "$APKSIGNER" ]]; then
  APKSIGNER="$(find /usr/lib/android-sdk/build-tools -type f -name apksigner 2>/dev/null | sort -V | tail -1)"
fi
if [[ -z "$APKSIGNER" || ! -x "$APKSIGNER" ]]; then
  echo "[verify] В образе нет apksigner (ожидался /opt/android-sdk-linux/build-tools)." >&2
  exit 1
fi
shopt -s nullglob
APKS=(/apk/*.apk)
if [[ ${#APKS[@]} -eq 0 ]]; then
  echo "[verify] Нет APK в /apk" >&2
  exit 1
fi
declare -a DIGESTS=()
for apk in "${APKS[@]}"; do
  base=$(basename "$apk")
  if ! "$APKSIGNER" verify "$apk" >/dev/null 2>&1; then
    echo "[verify] apksigner verify не прошёл: $base" >&2
    "$APKSIGNER" verify "$apk" >&2 || true
    exit 1
  fi
  d="$("$APKSIGNER" verify --print-certs "$apk" 2>&1 | grep -iF 'SHA-256 digest' | head -1 | tr -d '\r')"
  if [[ -z "${d// /}" ]]; then
    echo "[verify] Нет отпечатка для $base" >&2
    exit 1
  fi
  echo "[verify] OK $base"
  echo "         $d"
  DIGESTS+=("$d")
done
if [[ ${#DIGESTS[@]} -gt 1 ]]; then
  ref="${DIGESTS[0]}"
  for d in "${DIGESTS[@]}"; do
    if [[ "$d" != "$ref" ]]; then
      echo "[verify] Разные сертификаты между split APK." >&2
      exit 1
    fi
  done
  echo "[verify] Все APK подписаны одним ключом."
fi
echo "[verify] Готово (контейнер)."
INNER
}

shopt -s nullglob
APKS=("$OUTPUT_DIR"/*.apk)
shopt -u nullglob

if [[ ${#APKS[@]} -eq 0 ]]; then
  log "[verify] ОШИБКА: нет APK в $OUTPUT_DIR"
  exit 1
fi

APKSIGNER=""
APKSIGNER="$(resolve_apksigner || true)"

host_apksigner_first=false
if [[ -n "$APKSIGNER" && "$VERIFY_IN_DOCKER" != "always" ]]; then
  host_apksigner_first=true
fi

if [[ "$host_apksigner_first" == "true" ]]; then
  log ""
  log "[verify] apksigner на хосте: $APKSIGNER"
  declare -a DIGESTS=()
  for apk in "${APKS[@]}"; do
    base="$(basename "$apk")"
    if ! "$APKSIGNER" verify "$apk" >/dev/null 2>&1; then
      log "[verify] ОШИБКА: apksigner verify не прошёл для $base"
      "$APKSIGNER" verify "$apk" 2>&1 | while IFS= read -r line; do log "    $line"; done || true
      exit 1
    fi
    if ! d="$(cert_digest_line_host "$apk")" || [[ -z "${d// /}" ]]; then
      log "[verify] ОШИБКА: не удалось получить SHA-256 для $base"
      exit 1
    fi
    log "[verify] OK $base"
    log "         $d"
    DIGESTS+=("$d")
  done
elif [[ "$VERIFY_IN_DOCKER" != "never" ]] && verify_in_docker; then
  exit 0
else
  APKSIGNER=""
  log ""
  log "[verify] keytool на хосте (нет apksigner / Docker не прошёл)"
  declare -a DIGESTS=()
  for apk in "${APKS[@]}"; do
    base="$(basename "$apk")"
    if ! d="$(cert_digest_line_keytool "$apk")" || [[ -z "${d// /}" ]]; then
      log "[verify] ОШИБКА: нужны apksigner, Docker с SDK или keytool+unzip"
      exit 1
    fi
    log "[verify] OK $base"
    log "         $d"
    DIGESTS+=("$d")
  done
fi

if [[ ${#DIGESTS[@]} -gt 1 ]]; then
  ref="${DIGESTS[0]}"
  for d in "${DIGESTS[@]}"; do
    if [[ "$d" != "$ref" ]]; then
      log "[verify] ОШИБКА: разные сертификаты между split APK."
      exit 1
    fi
  done
  log "[verify] Все APK подписаны одним ключом."
fi

log "[verify] Готово."
exit 0
