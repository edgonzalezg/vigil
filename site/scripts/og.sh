#!/usr/bin/env bash
# Captures the /og page (dev server on :4321) into public/og.png at 1280×640.
set -euo pipefail
cd "$(dirname "$0")/.."
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
"$CHROME" --headless=new --hide-scrollbars --force-device-scale-factor=1 --window-size=1280,640 \
  --screenshot="$PWD/public/og.png" "http://localhost:4321/vigil/og" >/dev/null 2>&1
echo "Wrote public/og.png"
