#!/usr/bin/env bash
# Check whether the DSH ppt-design runtime is ready. Exit 0 only when usable.
set -uo pipefail
RUNTIME_HOME="${DSH_PPT_HOME:-$HOME/.cache/dsh-ppt}"
ENV_FILE="$RUNTIME_HOME/runtime.env"
PY="$RUNTIME_HOME/venv/bin/python"
if [ ! -f "$RUNTIME_HOME/ready" ] || [ ! -x "$PY" ] || [ ! -f "$ENV_FILE" ]; then
  echo "ppt-runtime: not-ready ($RUNTIME_HOME); run: bash \"\$(dirname \"\$0\")/bootstrap.sh\""
  exit 1
fi
# shellcheck disable=SC1090
set -a; . "$ENV_FILE"; set +a
if ! "$PY" - <<'PY'
import docx, pypdf, fitz, playwright, PIL, fontTools, brotli, pptx, lxml, numpy, cv2
PY
then
  echo "ppt-runtime: python-deps-missing"; exit 1
fi
if [ -n "${DSH_PPT_NODE:-}" ] && [ -x "${DSH_PPT_NODE}" ]; then
  EXPORTER="$(cd "$(dirname "${BASH_SOURCE[0]}")/../scripts/export_pptx" && pwd)"
  if [ ! -d "$EXPORTER/node_modules/pptxgenjs" ] || [ ! -d "$EXPORTER/node_modules/playwright" ]; then
    echo "ppt-runtime: exporter-deps-missing"; exit 1
  fi
fi
echo "ppt-runtime: ready ($RUNTIME_HOME)"
