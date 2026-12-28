#!/usr/bin/env bash
# Telegram build notification. No-op without credentials.
# Required env: BUILD_STATUS, RUN_URL, RELEASE_URL, RELEASE_TAG.
set -euo pipefail

: "${BUILD_STATUS:?}" "${RUN_URL:?}" "${RELEASE_URL:?}" "${RELEASE_TAG:?}"

if [ -z "${BOT_TOKEN:-}" ] || [ -z "${CHAT_ID:-}" ]; then
  echo "Telegram credentials not configured. Skipping."
  exit 0
fi

if [ "$BUILD_STATUS" = "success" ]; then
  MSG="<b>VantomKernel ${RELEASE_TAG}</b>
Redmi Note 10 Pro (sweet)
PixelOS 16 · 16qpr1 · 16qpr2 · 17 · 17qpr2
KSU + noKSU · LN8000 included

<a href=\"${RELEASE_URL}\">Download release</a> · <a href=\"${RUN_URL}\">Build log</a>"
else
  MSG="<b>VantomKernel build failed</b>
Redmi Note 10 Pro (sweet)
PixelOS 16 · 16qpr1 · 16qpr2 · 17 · 17qpr2
Status: ${BUILD_STATUS}

<a href=\"${RUN_URL}\">View build log</a>"
fi

curl -fsS -X POST "https://api.telegram.org/bot${BOT_TOKEN}/sendMessage" \
  -d "chat_id=${CHAT_ID}" \
  -d "parse_mode=HTML" \
  -d "disable_web_page_preview=true" \
  --data-urlencode "text=${MSG}"
