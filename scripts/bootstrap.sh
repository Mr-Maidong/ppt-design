#!/usr/bin/env bash
# DSH ppt-design runtime bootstrap.
# Creates a Python venv, installs Python deps, core OFL fonts, a headless browser
# (reusing an installed Chrome when possible), and PPTX exporter npm deps.
set -uo pipefail

SKILL_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUNTIME_HOME="${DSH_PPT_HOME:-$HOME/.cache/dsh-ppt}"
VENV="$RUNTIME_HOME/venv"
FONTS="$RUNTIME_HOME/fonts"
EXPORTER="$SKILL_ROOT/scripts/export_pptx"
GOOGLE_FONTS_REV="2796410152d4f9524b68ed46e69c1b60f8e0f7c3"
FONT_BASE="https://raw.githubusercontent.com/google/fonts/$GOOGLE_FONTS_REV/ofl"

log() { printf '[bootstrap] %s\n' "$*"; }
fail() { printf '[bootstrap] ERROR: %s\n' "$*" >&2; exit 1; }

mkdir -p "$RUNTIME_HOME" "$FONTS" || fail "cannot create $RUNTIME_HOME"

# 1) Python venv + packages ------------------------------------------------
PYBIN="${DSH_PPT_BASE_PYTHON:-}"
if [ -z "$PYBIN" ]; then
  for c in python3 python; do
    if command -v "$c" >/dev/null 2>&1; then PYBIN="$(command -v "$c")"; break; fi
  done
fi
[ -n "$PYBIN" ] || fail "python3 not found on PATH (set DSH_PPT_BASE_PYTHON)"
log "python: $PYBIN (venv: $VENV)"

if [ ! -x "$VENV/bin/python" ]; then
  if command -v uv >/dev/null 2>&1; then
    uv venv --python "$PYBIN" "$VENV" >/dev/null || fail "uv venv failed"
  else
    "$PYBIN" -m venv "$VENV" || fail "python venv creation failed"
  fi
fi

if command -v uv >/dev/null 2>&1; then
  uv pip install --python "$VENV/bin/python" -r "$SKILL_ROOT/requirements.txt" || fail "pip install failed"
else
  "$VENV/bin/python" -m pip install -q --upgrade pip >/dev/null 2>&1 || true
  "$VENV/bin/python" -m pip install -q -r "$SKILL_ROOT/requirements.txt" || fail "pip install failed"
fi

"$VENV/bin/python" - <<'PY' || fail "python dependency import check failed"
import docx, pypdf, fitz, playwright, PIL, fontTools, brotli, pptx, lxml, numpy, cv2
print("[bootstrap] python deps OK")
PY

# 2) Core OFL fonts ---------------------------------------------------------
# Only families whose binary is present in PPT_FONT_SOURCE_DIRS can be bundled.
# Additional families can be placed in ~/.fonts (OFL/authorized) or materials/font-config.json.
download_font() {
  local name="$1" url="$2" min_bytes="$3"
  local out="$FONTS/$name"
  if [ -s "$out" ]; then
    local size; size="$(wc -c < "$out" | tr -d ' ')"
    if [ "$size" -ge "$min_bytes" ]; then return 0; fi
  fi
  log "font: $name"
  curl -fsSL --retry 2 --connect-timeout 15 -o "$out.tmp" "$url" || { rm -f "$out.tmp"; return 1; }
  local size; size="$(wc -c < "$out.tmp" | tr -d ' ')"
  if [ "$size" -lt "$min_bytes" ]; then rm -f "$out.tmp"; return 1; fi
  mv "$out.tmp" "$out"
}
FONT_OK=1
download_font "NotoSansSC.ttf" "$FONT_BASE/notosanssc/NotoSansSC%5Bwght%5D.ttf" 5000000 || FONT_OK=0
download_font "NotoSerifSC.ttf" "$FONT_BASE/notoserifsc/NotoSerifSC%5Bwght%5D.ttf" 5000000 || FONT_OK=0
download_font "IBMPlexMono-Regular.ttf" "$FONT_BASE/ibmplexmono/IBMPlexMono-Regular.ttf" 50000 || FONT_OK=0
download_font "IBMPlexMono-SemiBold.ttf" "$FONT_BASE/ibmplexmono/IBMPlexMono-SemiBold.ttf" 50000 || FONT_OK=0
download_font "Archivo.ttf" "$FONT_BASE/archivo/Archivo%5Bwdth%2Cwght%5D.ttf" 100000 || FONT_OK=0
[ "$FONT_OK" = "1" ] || log "WARN: some core fonts failed to download; the deck will fall back to available families"
FONT_SOURCE_DIRS="$FONTS:$HOME/.fonts:$HOME/.local/share/fonts:$FONTS"

# 3) Browser ----------------------------------------------------------------
BROWSER_EXE="${PPT_SKILL_BROWSER_EXE:-${DSH_PPT_BROWSER_EXE:-}}"
find_browser() {
  local c
  for c in \
    "${DSH_PPT_BROWSER_EXE:-}" \
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
    "/Applications/Chromium.app/Contents/MacOS/Chromium" \
    "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge" \
    "$(command -v google-chrome 2>/dev/null || true)" \
    "$(command -v chromium 2>/dev/null || true)" \
    "$(command -v chromium-browser 2>/dev/null || true)"; do
    if [ -n "$c" ] && [ -f "$c" ]; then printf '%s' "$c"; return 0; fi
  done
  return 1
}
if [ -z "$BROWSER_EXE" ]; then BROWSER_EXE="$(find_browser || true)"; fi
if [ -z "$BROWSER_EXE" ]; then
  log "no system Chrome/Chromium found; installing Playwright Chromium"
  export PLAYWRIGHT_BROWSERS_PATH="$RUNTIME_HOME/ms-playwright"
  "$VENV/bin/python" -m playwright install chromium || fail "Playwright Chromium installation failed"
else
  log "browser: $BROWSER_EXE"
  export PLAYWRIGHT_BROWSERS_PATH="${PLAYWRIGHT_BROWSERS_PATH:-$RUNTIME_HOME/ms-playwright}"
fi

# 4) Node + PPTX exporter dependencies --------------------------------------
NODE_BIN="${DSH_PPT_NODE:-}"
if [ -z "$NODE_BIN" ]; then NODE_BIN="$(command -v node 2>/dev/null || true)"; fi
if [ -z "$NODE_BIN" ]; then
  for c in /opt/homebrew/bin/node /usr/local/bin/node "$HOME"/.nvm/versions/node/*/bin/node; do
    if [ -x "$c" ]; then NODE_BIN="$c"; fi
  done
fi
if [ -n "$NODE_BIN" ] && [ -x "$NODE_BIN" ]; then
  NODE_DIR="$(cd "$(dirname "$NODE_BIN")" && pwd)"
  export PATH="$NODE_DIR:$PATH"
  if ! command -v npm >/dev/null 2>&1; then
    [ -x "$NODE_DIR/npm" ] && export PATH="$NODE_DIR:$PATH"
  fi
  log "node: $NODE_BIN"
  if [ ! -d "$EXPORTER/node_modules/pptxgenjs" ] || [ ! -d "$EXPORTER/node_modules/playwright" ] || [ ! -d "$EXPORTER/node_modules/echarts" ]; then
    log "installing exporter npm dependencies (one time)"
    if ! (cd "$EXPORTER" && npm ci --omit=dev --no-audit --no-fund >/dev/null 2>&1); then
      (cd "$EXPORTER" && npm install --omit=dev --no-audit --no-fund >/dev/null 2>&1) || fail "exporter npm install failed"
    fi
  fi
  (cd "$EXPORTER" && "$NODE_BIN" -e "require.resolve('pptxgenjs');require.resolve('playwright');require.resolve('echarts')") \
    || fail "exporter node dependency check failed"
else
  log "WARN: node not found; PPTX export will be unavailable until node is installed"
  NODE_BIN=""
fi

# 5) Runtime environment file ----------------------------------------------
ENV_FILE="$RUNTIME_HOME/runtime.env"
{
  printf 'DSH_PPT_RUNTIME_HOME=%q\n' "$RUNTIME_HOME"
  printf 'DSH_PPT_PYTHON=%q\n' "$VENV/bin/python"
  printf 'DSH_PPT_NODE=%q\n' "$NODE_BIN"
  printf 'PPT_FONT_SOURCE_DIRS=%q\n' "$FONT_SOURCE_DIRS"
  if [ -n "$BROWSER_EXE" ]; then printf 'PPT_SKILL_BROWSER_EXE=%q\n' "$BROWSER_EXE"; fi
  printf 'PLAYWRIGHT_BROWSERS_PATH=%q\n' "${PLAYWRIGHT_BROWSERS_PATH:-$RUNTIME_HOME/ms-playwright}"
} > "$ENV_FILE"
printf 'ready_at=%s\nskill_root=%q\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$SKILL_ROOT" > "$RUNTIME_HOME/ready"
log "runtime ready: $ENV_FILE"
