#!/usr/bin/env bash
# Render compact release notes for all four variants from dist/*.env.
# Required env: GITHUB_SHA, GITHUB_REPOSITORY, GITHUB_SERVER_URL.
# Writes release-notes.md in the current directory.
set -euo pipefail

: "${GITHUB_SHA:?}" "${GITHUB_REPOSITORY:?}" "${GITHUB_SERVER_URL:?}"
BUILD_SHORT="${GITHUB_SHA:0:7}"
short7() { local v="${1:-unknown}"; printf '%s' "${v:0:7}"; }
short12() { local v="${1:-unknown}"; printf '%s' "${v:0:12}"; }

load_variant() {
  local prefix="$1" file="$2"
  # shellcheck disable=SC1090
  source "$file"
  printf -v "${prefix}_ZIP" '%s' "$ZIP_NAME"
  printf -v "${prefix}_SHA" '%s' "$ZIP_SHA256"
  printf -v "${prefix}_HEAD" '%s' "$KERNEL_HEAD"
  printf -v "${prefix}_KERNEL" '%s' "$KERNEL_VERSION"
  printf -v "${prefix}_KSU" '%s' \
    "$KSU_NAME (code $KSU_CODE) @ $(short7 "${KSU_HEAD:-}")"
  printf -v "${prefix}_SUSFS" '%s' \
    "$SUSFS_VER, patch $(short12 "${SUSFS_PATCH_SHA256:-}"), hooks $(short12 "${INLINE_HOOK_SHA256:-}")"
  printf -v "${prefix}_NOMOUNT" '%s' \
    "$NOMOUNT_VER @ $(short7 "${NOMOUNT_HEAD:-}")"
  printf -v "${prefix}_AK3" '%s' "$(short7 "${AK3_HEAD:-}")"
  printf -v "${prefix}_GCC" '%s' \
    "arm64 $(short7 "${GCC64_HEAD:-}"), arm $(short7 "${GCC32_HEAD:-}")"
  printf -v "${prefix}_CLANG_VERSION" '%s' "$CLANG_VERSION"
  printf -v "${prefix}_CLANG_COMMIT" '%s' "$CLANG_COMMIT"
}

load_variant S_KSU dist/17-KSU.env
load_variant S_NO dist/17-noKSU.env
load_variant Q_KSU dist/17qpr2-KSU.env
load_variant Q_NO dist/17qpr2-noKSU.env

if [[ "$S_KSU_CLANG_COMMIT" =~ ^[0-9a-f]{40}$ ]]; then
  TOOLCHAIN="ZyC Clang ${S_KSU_CLANG_VERSION} ([llvm-project@${S_KSU_CLANG_COMMIT:0:7}](https://github.com/llvm/llvm-project/commit/${S_KSU_CLANG_COMMIT}))"
else
  TOOLCHAIN="ZyC Clang ${S_KSU_CLANG_VERSION}"
fi

cat > release-notes.md <<EOF
## VantomKernel for Redmi Note 10 Pro (\`sweet\`)

PixelOS Android 17, four builds: \`17\` or \`17qpr2\`, with **KSU** or **noKSU**. Flash the ZIP matching your ROM branch and root choice.

> [!WARNING]
> Only for \`sweet\` on PixelOS Android 17. Not for MIUI/HyperOS, other Android releases, or other devices. Back up your boot image first.

### Choose your ZIP

- \`$S_KSU_ZIP\` — PixelOS \`seventeen\`, BakaSU + SUSFS + NoMount.
- \`$S_NO_ZIP\` — PixelOS \`seventeen\`, original upstream kernel, no root stack.
- \`$Q_KSU_ZIP\` — PixelOS \`seventeen-qpr2\`, BakaSU + SUSFS + NoMount.
- \`$Q_NO_ZIP\` — PixelOS \`seventeen-qpr2\`, original upstream kernel, no root stack.

**KSU** also includes the LN8000 charge-pump driver and this repo's tuning. **noKSU** is the original PixelOS source and defconfig with no patches or config changes from this repo, so LN8000 units keep upstream fast-charging behavior.

### Build details

- Kernel: \`$S_KSU_KERNEL\` (\`17\`), \`$Q_KSU_KERNEL\` (\`17qpr2\`)
- Source: [seventeen@${S_KSU_HEAD:0:7}](https://github.com/PixelOS-Devices/android_kernel_xiaomi_sm6150/commit/$S_KSU_HEAD), [seventeen-qpr2@${Q_KSU_HEAD:0:7}](https://github.com/PixelOS-Devices/android_kernel_xiaomi_sm6150/commit/$Q_KSU_HEAD)
- KSU components (\`17\`): BakaSU $S_KSU_KSU; SUSFS $S_KSU_SUSFS; NoMount $S_KSU_NOMOUNT
- KSU components (\`17qpr2\`): BakaSU $Q_KSU_KSU; SUSFS $Q_KSU_SUSFS; NoMount $Q_KSU_NOMOUNT
- Toolchain: $TOOLCHAIN; GCC $S_KSU_GCC; AnyKernel3 $S_KSU_AK3
- Build commit: [$GITHUB_REPOSITORY@$BUILD_SHORT]($GITHUB_SERVER_URL/$GITHUB_REPOSITORY/commit/$GITHUB_SHA)

### SHA-256

\`\`\`text
$S_KSU_SHA  $S_KSU_ZIP
$S_NO_SHA  $S_NO_ZIP
$Q_KSU_SHA  $Q_KSU_ZIP
$Q_NO_SHA  $Q_NO_ZIP
\`\`\`

### Install

1. Back up your current boot image.
2. Flash the matching ZIP in a compatible custom recovery, then reboot.
3. KSU only: install the matching [BakaSU Manager](https://github.com/Baka-SU/BakaSU/releases). The [NoMount metamodule](https://github.com/maxsteeel/nomount/releases) is optional and separate.

Kernel only: no ROM, vendor, recovery, or manager app is included. If it does not boot, restore the backed-up boot image. Details: [README]($GITHUB_SERVER_URL/$GITHUB_REPOSITORY/blob/main/README.md)
EOF
echo "Wrote release-notes.md"
