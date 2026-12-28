#!/usr/bin/env bash
# Render compact release notes for all ten variants from dist/*.env.
# Required env: GITHUB_SHA, GITHUB_REPOSITORY, GITHUB_SERVER_URL.
# Writes release-notes.md in the current directory.
set -euo pipefail

: "${GITHUB_SHA:?}" "${GITHUB_REPOSITORY:?}" "${GITHUB_SERVER_URL:?}"
BUILD_SHORT="${GITHUB_SHA:0:7}"
short7() { local v="${1:-unknown}"; printf '%s' "${v:0:7}"; }
short12() { local v="${1:-unknown}"; printf '%s' "${v:0:12}"; }
commit_link() {
  local repo="${1%.git}" head="${2:-unknown}"
  if [[ "$head" =~ ^[0-9a-f]{40}$ ]]; then
    printf '[%s](%s/commit/%s)' "${head:0:7}" "$repo" "$head"
  else
    printf '%s' "${head:0:7}"
  fi
}
file_link() {
  local label="$1" repo="$2" head="${3:-unknown}" path="$4"
  if [[ "$head" =~ ^[0-9a-f]{40}$ ]]; then
    printf '[%s](%s/blob/%s/%s)' "$label" "$repo" "$head" "$path"
  else
    printf '%s' "$label"
  fi
}

BRANCHES=(sixteen sixteen-qpr1 sixteen-qpr2 seventeen seventeen-qpr2)
LABELS=(16 16qpr1 16qpr2 17 17qpr2)
CHOOSE=""
DETAILS=""
CHECKSUMS=""
TOOLCHAIN=""
GCC=""
AK3=""

for i in "${!BRANCHES[@]}"; do
  branch="${BRANCHES[$i]}"
  label="${LABELS[$i]}"

  # shellcheck disable=SC1090
  source "dist/${label}-KSU.env"
  CHOOSE+="- \`${ZIP_NAME}\` — PixelOS \`${branch}\`, BakaSU + SUSFS + NoMount + LN8000."$'\n'
  CHECKSUMS+="${ZIP_SHA256}  ${ZIP_NAME}"$'\n'
  DETAILS+="- \`${label}\`: kernel \`${KERNEL_VERSION}\`, source [${branch}@$(short7 "$KERNEL_HEAD")](https://github.com/PixelOS-Devices/android_kernel_xiaomi_sm6150/commit/${KERNEL_HEAD}); BakaSU ${KSU_NAME%-dirty} (code ${KSU_CODE}) @ $(commit_link "${KSU_REPO:-https://github.com/Baka-SU/BakaSU}" "${KSU_HEAD:-}"); SUSFS ${SUSFS_VER} @ $(commit_link https://github.com/JackA1ltman/NonGKI_Kernel_Build_2nd "${SUSFS_UPSTREAM_HEAD:-}"), $(file_link "patch $(short12 "${SUSFS_PATCH_SHA256:-}")" https://github.com/JackA1ltman/NonGKI_Kernel_Build_2nd "${SUSFS_UPSTREAM_HEAD:-}" Patches/Patch/susfs_patch_to_4.14.patch), $(file_link "hooks $(short12 "${INLINE_HOOK_SHA256:-}")" https://github.com/JackA1ltman/NonGKI_Kernel_Build_2nd "${SUSFS_UPSTREAM_HEAD:-}" Patches/susfs_inline_hook_patches.sh); NoMount ${NOMOUNT_VER} @ $(commit_link https://github.com/maxsteeel/nomount "${NOMOUNT_HEAD:-}")"$'\n'

  if [ -z "$TOOLCHAIN" ]; then
    if [[ "$CLANG_COMMIT" =~ ^[0-9a-f]{40}$ ]]; then
      TOOLCHAIN="[ZyC Clang ${CLANG_VERSION}](https://github.com/ZyCromerZ/Clang/releases/tag/17.0.0-20230725-release) ([llvm-project@${CLANG_COMMIT:0:7}](https://github.com/llvm/llvm-project/commit/${CLANG_COMMIT}))"
    else
      TOOLCHAIN="[ZyC Clang ${CLANG_VERSION}](https://github.com/ZyCromerZ/Clang/releases/tag/17.0.0-20230725-release)"
    fi
    GCC="arm64 $(commit_link https://github.com/greenforce-project/gcc-arm64 "${GCC64_HEAD:-}"), arm $(commit_link https://github.com/greenforce-project/gcc-arm "${GCC32_HEAD:-}")"
    AK3="$(commit_link https://github.com/osm0sis/AnyKernel3 "${AK3_HEAD:-}")"
  fi

  # shellcheck disable=SC1090
  source "dist/${label}-noKSU.env"
  CHOOSE+="- \`${ZIP_NAME}\` — PixelOS \`${branch}\`, original kernel + LN8000 fix, no root stack."$'\n'
  CHECKSUMS+="${ZIP_SHA256}  ${ZIP_NAME}"$'\n'
done

cat > release-notes.md <<EOF
## VantomKernel for Redmi Note 10 Pro (\`sweet\`)

PixelOS Android 16 and 17, ten builds: \`16\`, \`16qpr1\`, \`16qpr2\`, \`17\`, or \`17qpr2\`, each with **KSU** or **noKSU**. Flash the ZIP matching your ROM branch and root choice.

> [!WARNING]
> Only for \`sweet\` on the matching PixelOS branch. Not for MIUI/HyperOS, other ROMs, or other devices. Back up your boot image first.

### Choose your ZIP

${CHOOSE}
Both editions include the LN8000 charge-pump driver ([source@8ad4a0a](https://github.com/MasMasBertelur/los_kernel_xiaomi_sm6150/commit/8ad4a0adf65f7c56d777981cf4f9ae2652edea7f)). **KSU** adds BakaSU, SUSFS, NoMount, and this repo's tuning. **noKSU** otherwise stays original: no root stack and no tuning changes.

### Build details

${DETAILS}- Toolchain: $TOOLCHAIN; GCC $GCC; AnyKernel3 $AK3
- Build commit: [$GITHUB_REPOSITORY@$BUILD_SHORT]($GITHUB_SERVER_URL/$GITHUB_REPOSITORY/commit/$GITHUB_SHA)

### SHA-256

\`\`\`text
${CHECKSUMS}\`\`\`

### Install

1. Back up your current boot image.
2. Flash the matching ZIP in a compatible custom recovery, then reboot.
3. KSU only: install the matching [BakaSU Manager](https://github.com/Baka-SU/BakaSU/releases). The [NoMount metamodule](https://github.com/maxsteeel/nomount/releases) is optional and separate.

Kernel only: no ROM, vendor, recovery, or manager app is included. If it does not boot, restore the backed-up boot image. Details: [README]($GITHUB_SERVER_URL/$GITHUB_REPOSITORY/blob/$GITHUB_SHA/README.md)
EOF
echo "Wrote release-notes.md"
