#!/usr/bin/env bash
# Usage: ensure_cached_hs_bin <pkg-name> <exe-name> <watch-path> [<watch-path> ...]
# Prints the absolute path to the up-to-date compiled binary on stdout.
# All build/diagnostic logs MUST go to stderr (>&2).

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

find_cached_hs_bin() {
  local pkg="$1"
  local exe="$2"
  local ghc_ver=""
  if command -v ghc &>/dev/null; then
    ghc_ver=$(ghc --numeric-version 2>/dev/null || true)
  fi

  shopt -s nullglob
  local candidates=()
  if [ -n "$ghc_ver" ]; then
    candidates=("$ROOT_DIR"/dist-newstyle/build/*/ghc-"$ghc_ver"/"$pkg"-*/x/"$exe"/build/"$exe"/"$exe")
  fi
  if [ ${#candidates[@]} -eq 0 ]; then
    candidates=("$ROOT_DIR"/dist-newstyle/build/*/ghc-*/"$pkg"-*/x/"$exe"/build/"$exe"/"$exe")
  fi

  local newest=""
  for c in "${candidates[@]}"; do
    if [ -z "$newest" ] || [ "$c" -nt "$newest" ]; then
      newest="$c"
    fi
  done
  echo "$newest"
}

ensure_cached_hs_bin() {
  local pkg="$1"
  local exe="$2"
  shift 2
  local watch_paths=("$@")

  local bin
  bin="$(find_cached_hs_bin "$pkg" "$exe")"
  local needs_build=0

  if [ -z "$bin" ] || [ ! -x "$bin" ]; then
    needs_build=1
  elif [ ${#watch_paths[@]} -gt 0 ]; then
    if [ -n "$(find "${watch_paths[@]}" \( -name "*.hs" -o -name "*.cabal" -o -name "*.css" -o -name "*.js" \) -newer "$bin" -print -quit 2>/dev/null)" ]; then
      needs_build=1
    fi
  fi

  if [ "$needs_build" -eq 1 ]; then
    echo "Building $pkg:exe:$exe..." >&2
    (cd "$ROOT_DIR" && cabal build -v0 "$pkg:exe:$exe" >&2)
    bin="$(find_cached_hs_bin "$pkg" "$exe")"
    if [ -z "$bin" ] || [ ! -x "$bin" ]; then
      echo "Error: Failed to locate built binary for $pkg:exe:$exe." >&2
      return 1
    fi
    touch "$bin"
  fi

  echo "$bin"
}
