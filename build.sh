#!/usr/bin/env bash
# Сборка через build-apk.sh, затем проверка подписи APK в OUTPUT_DIR.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export LOG_FILE="${LOG_FILE:-$SCRIPT_DIR/.cursor-build-apk.log}"
export OUTPUT_DIR="${OUTPUT_DIR:-$SCRIPT_DIR/dist}"
export IMAGE_TAG="${IMAGE_TAG:-vocechat-client-apk}"
"$SCRIPT_DIR/build-apk.sh" "$@"
"$SCRIPT_DIR/scripts/verify_apk_signatures.sh"
