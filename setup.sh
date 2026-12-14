#!/usr/bin/env bash
# B2-009/B2-010: csoai-w3c-tdm-rights-mcp at commit dd092b1
set -euo pipefail
cd "$(dirname "$0")"
python3 -m venv .venv 2>/dev/null || true
. .venv/bin/activate
[ -d src ] || git clone -q https://github.com/Council-of-AI-CSOAI-org/csoai-w3c-tdm-rights-mcp.git src
git -C src checkout -q dd092b1f7e1992935512616dae04f9c075363a25
pip install -q -e src
echo "ready: . .venv/bin/activate && python poc.py"
