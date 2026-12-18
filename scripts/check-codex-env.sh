#!/usr/bin/env bash
set -euo pipefail

echo "=== OpenAI Codex CLI Environment & Billing Conflict Check ==="
echo "Date: $(date '+%Y-%m-%d %H:%M:%S')"

echo ""
echo "[1/3] Checking conflicting OPENAI_* / CODEX_* environment variables (keys are masked)..."
FOUND=0
for var in OPENAI_API_KEY OPENAI_BASE_URL OPENAI_ORG_ID OPENAI_PROJECT CODEX_API_KEY; do
  val="${!var:-}"
  if [ -n "$val" ]; then
    FOUND=1
    echo "  [WARN] $var is SET (len=${#val}) -> Codex CLI may route to API billing instead of ChatGPT Plus/Pro login!"
  else
    echo "  [OK]   $var is unset"
  fi
done
if [ "$FOUND" -eq 1 ]; then
  echo "  -> Tip: If you use ChatGPT Plus/Pro subscription login and see 'insufficient_quota', run: unset OPENAI_API_KEY OPENAI_BASE_URL"
fi

echo ""
echo "[2/3] Checking Node.js & Codex CLI binaries..."
command -v node >/dev/null 2>&1 && echo "  node:  $(node -v)" || echo "  node:  NOT FOUND"
command -v codex >/dev/null 2>&1 && echo "  codex: $(codex --version 2>/dev/null || echo installed)" || echo "  codex: NOT FOUND (install via: npm i -g @openai/codex)"

echo ""
echo "[3/3] Checking HTTPS reachability (chatgpt.com & api.openai.com)..."
for url in https://chatgpt.com https://api.openai.com; do
  code=$(curl -sS -o /dev/null -m 8 -w "%{http_code}" "$url" || echo "ERR")
  echo "  $url -> HTTP $code"
done

echo ""
echo "Full bilingual troubleshooting & billing guide: https://gptwelfare.com/guides/codex-recharge/"
