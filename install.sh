#!/usr/bin/env bash
# InfraPilot CLI installer (Linux / macOS)
# REFERENCE: GitHub CLI / Cloud Foundry CLI install UX — checksum verify, user-local default.
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/JuruSysadmin/infrapilot-cli/main/install.sh | bash
#   ./install.sh --version 0.4.0 --dir "$HOME/.local/bin"
#   ./install.sh --version 0.4.0-rc.1 --base-url file:///path/to/dist
#
# Environment:
#   INFRAPILOT_CLI_VERSION   Version without leading v (default: latest cli/v* release)
#   INFRAPILOT_CLI_DIR       Install directory (default: $HOME/.local/bin) — no sudo required
#   INFRAPILOT_CLI_BASE_URL  Release asset base URL
#   INFRAPILOT_CLI_REPO      owner/repo (default: JuruSysadmin/infrapilot-cli)
#
# Does not use sudo. Does not modify system paths outside --dir.
# Public distribution repo only — monorepo infra-fleet stays private.
set -euo pipefail

REPO="${INFRAPILOT_CLI_REPO:-JuruSysadmin/infrapilot-cli}"
BASE_URL="${INFRAPILOT_CLI_BASE_URL:-}"
VERSION="${INFRAPILOT_CLI_VERSION:-}"
DIR="${INFRAPILOT_CLI_DIR:-$HOME/.local/bin}"
VERIFY=1
TMP=

usage() {
  sed -n '2,18p' "$0" | sed 's/^# \{0,1\}//'
}

die() { echo "install.sh: $*" >&2; exit 1; }

while [[ $# -gt 0 ]]; do
  case "$1" in
    --version) VERSION="${2:?}"; shift 2 ;;
    --dir) DIR="${2:?}"; shift 2 ;;
    --base-url) BASE_URL="${2:?}"; shift 2 ;;
    --repo) REPO="${2:?}"; shift 2 ;;
    --no-verify) VERIFY=0; shift ;;
    -h|--help) usage; exit 0 ;;
    *) die "unknown arg: $1" ;;
  esac
done

need() { command -v "$1" >/dev/null 2>&1 || die "missing required tool: $1"; }
need curl
need tar
need uname

OS=$(uname -s | tr '[:upper:]' '[:lower:]')
ARCH=$(uname -m)
case "$ARCH" in
  x86_64|amd64) ARCH=x86_64 ;;
  aarch64|arm64) ARCH=arm64 ;;
  *) die "unsupported arch: $ARCH" ;;
esac
case "$OS" in
  linux) OS_TITLE=Linux ;;
  darwin) OS_TITLE=Darwin ;;
  *) die "unsupported OS: $OS (Windows: see docs/cli/INSTALL.md)" ;;
esac

resolve_latest_version() {
  local json tag
  json=$(curl -fsSL "https://api.github.com/repos/${REPO}/releases?per_page=30") || die "failed to list releases"
  tag=$(printf '%s' "$json" | sed -n 's/.*"tag_name": *"\(cli\/v[^"]*\)".*/\1/p' | head -n1)
  [[ -n "$tag" ]] || die "no cli/v* release found; pass --version"
  tag="${tag#cli/v}"
  printf '%s\n' "$tag"
}

if [[ -z "$VERSION" ]]; then
  VERSION=$(resolve_latest_version)
fi
VERSION="${VERSION#v}"
VERSION="${VERSION#cli/v}"
VERSION="${VERSION#cli/}"

TAG="cli/v${VERSION}"
if [[ -z "$BASE_URL" ]]; then
  BASE_URL="https://github.com/${REPO}/releases/download/${TAG}"
fi

ARCHIVE="infra_${VERSION}_${OS_TITLE}_${ARCH}.tar.gz"
CHECKSUMS="checksums.txt"

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

echo "install.sh: version=${VERSION} os=${OS_TITLE} arch=${ARCH}"
echo "install.sh: downloading ${ARCHIVE}"

download() {
  local url="$1" out="$2"
  case "$url" in
    file://*)
      local path="${url#file://}"
      if [[ -d "$path" ]]; then
        cp -f "${path}/$(basename "$out")" "$out"
      else
        cp -f "$path" "$out"
      fi
      ;;
    *)
      curl -fsSL "$url" -o "$out"
      ;;
  esac
}

download "${BASE_URL}/${ARCHIVE}" "${TMP}/${ARCHIVE}"
download "${BASE_URL}/${CHECKSUMS}" "${TMP}/${CHECKSUMS}"

if [[ "$VERIFY" -eq 1 ]]; then
  need awk
  # GoReleaser checksums.txt: "<sha256>  <filename>"
  expected=$(awk -v f="$ARCHIVE" '$2 == f {print $1; exit}' "${TMP}/${CHECKSUMS}")
  [[ -n "$expected" ]] || die "checksum entry not found for ${ARCHIVE}"
  if command -v sha256sum >/dev/null 2>&1; then
    actual=$(sha256sum "${TMP}/${ARCHIVE}" | awk '{print $1}')
  else
    need shasum
    actual=$(shasum -a 256 "${TMP}/${ARCHIVE}" | awk '{print $1}')
  fi
  [[ "$actual" == "$expected" ]] || die "checksum mismatch for ${ARCHIVE} (got ${actual}, want ${expected})"
  echo "install.sh: checksum OK"
fi

tar -xzf "${TMP}/${ARCHIVE}" -C "$TMP"
[[ -x "${TMP}/infra" ]] || die "archive missing infra binary"
mkdir -p "$DIR"
install -m 0755 "${TMP}/infra" "${DIR}/infra"
echo "install.sh: installed ${DIR}/infra"
echo "install.sh: ensure ${DIR} is on your PATH"
"${DIR}/infra" version || true
