#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PKG_SRC_DIR="$ROOT_DIR/esurfing-go"

if [[ ! -d "$PKG_SRC_DIR" ]]; then
  echo "[ERROR] package source not found: $PKG_SRC_DIR" >&2
  exit 1
fi

if [[ $# -ge 1 ]]; then
  SDK_DIR="$1"
else
  SDK_DIR="$(find "$ROOT_DIR" -maxdepth 1 -type d -name 'openwrt-sdk-*' | head -n 1)"
fi

if [[ -z "${SDK_DIR:-}" ]]; then
  echo "[ERROR] no OpenWrt SDK found under repository root." >&2
  echo "        Put your SDK folder here, e.g. openwrt-sdk-24.xx..." >&2
  echo "        Or run: ./build.sh /path/to/openwrt-sdk" >&2
  exit 1
fi

if [[ ! -d "$SDK_DIR" ]]; then
  echo "[ERROR] SDK directory does not exist: $SDK_DIR" >&2
  exit 1
fi

if [[ ! -f "$SDK_DIR/Makefile" || ! -d "$SDK_DIR/package" ]]; then
  echo "[ERROR] invalid SDK directory: $SDK_DIR" >&2
  exit 1
fi

PKG_DST_DIR="$SDK_DIR/package/esurfing-go"

echo "[1/4] Sync package source to SDK..."
rm -rf "$PKG_DST_DIR"
cp -a "$PKG_SRC_DIR" "$PKG_DST_DIR"

echo "[2/4] Build package..."
make -C "$SDK_DIR" package/esurfing-go/compile V=s

echo "[3/4] Find output ipk..."
IPK_PATHS="$(find "$SDK_DIR/bin/packages" -type f -name 'esurfing-go_*.ipk' 2>/dev/null || true)"

if [[ -z "$IPK_PATHS" ]]; then
  echo "[ERROR] build finished but no ipk found." >&2
  exit 1
fi

echo "[4/4] Build done. Output(s):"
echo "$IPK_PATHS"
