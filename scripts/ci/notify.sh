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
  MSG="<b>VantomKernel Build Succeeded</b>%0A<b>Device:</b> Redmi Note 10 Pro (sweet)%0A<b>Variants:</b> 16/16qpr1/16qpr2/17/17qpr2 KSU/noKSU%0A<b>Release:</b> <a href=\"${RELEASE_URL}\">${RELEASE_TAG}</a>%0A<a href=\"${RUN_URL}\">View GitHub Run</a>"
else
  MSG="<b>Kernel Build Failed</b>%0A<b>Device:</b> Redmi Note 10 Pro (sweet)%0A<b>Base:</b> PixelOS sixteen to seventeen-qpr2%0A<b>Status:</b> ${BUILD_STATUS}%0A<a href=\"${RUN_URL}\">View Error Log</a>"
fi

curl -s -X POST "https://api.telegram.org/bot${BOT_TOKEN}/sendMessage" \
  -d "chat_id=${CHAT_ID}" \
  -d "parse_mode=HTML" \
  -d "disable_web_page_preview=true" \
  -d "text=${MSG}"
