#!/usr/bin/env bash
# Render compact release notes for all ten variants from dist/*.env.
# Required env: GITHUB_SHA, GITHUB_REPOSITORY, GITHUB_SERVER_URL, TAG.
# Writes release-notes.md in the current directory.
set -euo pipefail

: "${GITHUB_SHA:?}" "${GITHUB_REPOSITORY:?}" "${GITHUB_SERVER_URL:?}" "${TAG:?}"
BUILD_SHORT="${GITHUB_SHA:0:7}"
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
add_unique() {
  local list_name="$1" item="$2" existing
  local -n list_ref="$list_name"
  for existing in "${list_ref[@]:-}"; do
    [ "$existing" = "$item" ] && return
  done
  list_ref+=("$item")
}

BRANCHES=(sixteen sixteen-qpr1 sixteen-qpr2 seventeen seventeen-qpr2)
LABELS=(16 16qpr1 16qpr2 17 17qpr2)
DOWNLOADS=""
SOURCES=""
CHECKSUMS=""
COMPONENTS=()
TOOLCHAINS=()
KERNELS=()

for i in "${!BRANCHES[@]}"; do
  branch="${BRANCHES[$i]}"
  label="${LABELS[$i]}"

  # shellcheck disable=SC1090
  source "dist/${label}-KSU.env"
  ksu_zip="$ZIP_NAME"
  CHECKSUMS+="${ZIP_SHA256}  ${ZIP_NAME}"$'\n'
  SOURCES+="${label} [${KERNEL_HEAD:0:7}](https://github.com/PixelOS-Devices/android_kernel_xiaomi_sm6150/commit/${KERNEL_HEAD}) · "
  add_unique KERNELS "$KERNEL_VERSION"
  add_unique COMPONENTS "BakaSU ${KSU_NAME%-dirty} (${KSU_CODE}) @ $(commit_link "${KSU_REPO:-https://github.com/Baka-SU/BakaSU}" "${KSU_HEAD:-}") · SUSFS ${SUSFS_VER} @ $(commit_link https://github.com/JackA1ltman/NonGKI_Kernel_Build_2nd "${SUSFS_UPSTREAM_HEAD:-}") ($(file_link "patch $(short12 "${SUSFS_PATCH_SHA256:-}")" https://github.com/JackA1ltman/NonGKI_Kernel_Build_2nd "${SUSFS_UPSTREAM_HEAD:-}" Patches/Patch/susfs_patch_to_4.14.patch), $(file_link "hooks $(short12 "${INLINE_HOOK_SHA256:-}")" https://github.com/JackA1ltman/NonGKI_Kernel_Build_2nd "${SUSFS_UPSTREAM_HEAD:-}" Patches/susfs_inline_hook_patches.sh)) · NoMount ${NOMOUNT_VER} @ $(commit_link https://github.com/maxsteeel/nomount "${NOMOUNT_HEAD:-}")"
  if [[ "$CLANG_COMMIT" =~ ^[0-9a-f]{40}$ ]]; then
    clang="[ZyC Clang ${CLANG_VERSION}](https://github.com/ZyCromerZ/Clang/releases/tag/17.0.0-20230725-release) ([llvm@${CLANG_COMMIT:0:7}](https://github.com/llvm/llvm-project/commit/${CLANG_COMMIT}))"
  else
    clang="[ZyC Clang ${CLANG_VERSION}](https://github.com/ZyCromerZ/Clang/releases/tag/17.0.0-20230725-release)"
  fi
  add_unique TOOLCHAINS "$clang · GCC arm64 $(commit_link https://github.com/greenforce-project/gcc-arm64 "${GCC64_HEAD:-}") · GCC arm $(commit_link https://github.com/greenforce-project/gcc-arm "${GCC32_HEAD:-}") · AnyKernel3 $(commit_link https://github.com/osm0sis/AnyKernel3 "${AK3_HEAD:-}")"

  # shellcheck disable=SC1090
  source "dist/${label}-noKSU.env"
  CHECKSUMS+="${ZIP_SHA256}  ${ZIP_NAME}"$'\n'
  DOWNLOADS+="- **${label}** · [KSU]($GITHUB_SERVER_URL/$GITHUB_REPOSITORY/releases/download/$TAG/$ksu_zip) · [noKSU]($GITHUB_SERVER_URL/$GITHUB_REPOSITORY/releases/download/$TAG/$ZIP_NAME)"$'\n'
done

SOURCES="${SOURCES% · }"
KERNEL_LIST=""
for kernel in "${KERNELS[@]}"; do KERNEL_LIST+="\`${kernel}\` · "; done
KERNEL_LIST="${KERNEL_LIST% · }"
COMPONENT_LIST=""
for component in "${COMPONENTS[@]}"; do COMPONENT_LIST+="- ${component}"$'\n'; done
TOOLCHAIN_LIST=""
for toolchain in "${TOOLCHAINS[@]}"; do TOOLCHAIN_LIST+="- ${toolchain}"$'\n'; done

cat > release-notes.md <<EOF
## VantomKernel · Redmi Note 10 Pro (\`sweet\`)

PixelOS 16/17 · 10 builds · KSU/noKSU · LN8000 included

> [!WARNING]
> Flash only the build matching your PixelOS branch. Back up your boot image first.

### Download

${DOWNLOADS}
**KSU** = BakaSU + SUSFS + NoMount + LN8000 + tuning.
**noKSU** = original kernel + LN8000 only.

<details>
<summary><b>Build details</b></summary>

- Kernel: ${KERNEL_LIST}
- PixelOS source: ${SOURCES}
${COMPONENT_LIST}- LN8000 driver: [source@8ad4a0a](https://github.com/MasMasBertelur/los_kernel_xiaomi_sm6150/commit/8ad4a0adf65f7c56d777981cf4f9ae2652edea7f)
${TOOLCHAIN_LIST}- Build: [$GITHUB_REPOSITORY@$BUILD_SHORT]($GITHUB_SERVER_URL/$GITHUB_REPOSITORY/commit/$GITHUB_SHA)

</details>

<details>
<summary><b>SHA-256</b></summary>

\`\`\`text
${CHECKSUMS}\`\`\`

</details>

### Install

1. Back up boot.
2. Flash the matching ZIP in recovery, then reboot.
3. KSU only: install the matching [BakaSU Manager](https://github.com/Baka-SU/BakaSU/releases). [NoMount metamodule](https://github.com/maxsteeel/nomount/releases) is separate.

Kernel only. If it does not boot, restore your boot backup. [README]($GITHUB_SERVER_URL/$GITHUB_REPOSITORY/blob/$GITHUB_SHA/README.md)
EOF
echo "Wrote release-notes.md"
