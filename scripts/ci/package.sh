#!/usr/bin/env bash
# Package the built Image.gz as an AnyKernel3 ZIP in dist/.
# Required env: BRANCH_LABEL, EDITION, BUILD_TIME. Appends ZIP_NAME,
# ZIP_SHA256, and AK3_HEAD to dist/<branch-label>-<edition>.env.
set -euo pipefail

: "${BRANCH_LABEL:?}" "${EDITION:?}" "${BUILD_TIME:?}"
case "$EDITION" in
  KSU|noKSU) ;;
  *) echo "Unknown EDITION: $EDITION" >&2; exit 1 ;;
esac

VARIANT_ID="${BRANCH_LABEL}-${EDITION}"
ZIP_NAME="VantomKernel-sweet-${BRANCH_LABEL}-${EDITION}-${BUILD_TIME}.zip"

git clone --depth=1 https://github.com/osm0sis/AnyKernel3.git ak3
cp anykernel/anykernel.sh ak3/anykernel.sh
sed -i "s/^kernel\.string=.*/kernel.string=VantomKernel sweet ${BRANCH_LABEL} ${EDITION}/" \
  ak3/anykernel.sh
cp kernel/out/arch/arm64/boot/Image.gz ak3/Image.gz

mkdir -p dist
(cd ak3 && zip -r "../dist/${ZIP_NAME}" . -x '.git/*' README.md '*placeholder')

ZIP_SHA256=$(sha256sum "dist/${ZIP_NAME}" | awk '{print $1}')
AK3_HEAD=$(git -C ak3 rev-parse HEAD)
{
  echo "ZIP_NAME=${ZIP_NAME}"
  echo "ZIP_SHA256=${ZIP_SHA256}"
  echo "AK3_HEAD=${AK3_HEAD}"
} >> "dist/${VARIANT_ID}.env"
echo "Packaged dist/${ZIP_NAME} (${ZIP_SHA256})"
