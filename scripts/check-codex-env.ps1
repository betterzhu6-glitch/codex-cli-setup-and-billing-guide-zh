Write-Host "=== OpenAI Codex CLI Environment & Billing Conflict Check (Windows) ==="
$vars = @("OPENAI_API_KEY", "OPENAI_BASE_URL", "OPENAI_ORG_ID", "OPENAI_PROJECT", "CODEX_API_KEY")
$found = $false
Write-Host "`n[1/3] Checking conflicting OPENAI_* / CODEX_* env vars (masked)..."
foreach ($v in $vars) {
  $val = [Environment]::GetEnvironmentVariable($v)
  if ($val) {
    $found = $true
    Write-Host "  [WARN] $v is SET (len=$($val.Length)) -> Codex CLI may use API billing instead of ChatGPT Plus/Pro!"
  } else {
    Write-Host "  [OK]   $v is unset"
  }
}
if ($found) {
  Write-Host "  -> Tip: If you use ChatGPT Plus/Pro subscription login and see insufficient_quota, clear stale OPENAI_API_KEY."
}
Write-Host "`n[2/3] Checking Node.js & Codex CLI..."
if (Get-Command node -ErrorAction SilentlyContinue) { Write-Host ("  node:  " + (node -v)) } else { Write-Host "  node:  NOT FOUND" }
if (Get-Command codex -ErrorAction SilentlyContinue) { Write-Host ("  codex: " + (codex --version 2>$null)) } else { Write-Host "  codex: NOT FOUND (npm i -g @openai/codex)" }
Write-Host "`n[3/3] Full billing & troubleshooting guide: https://gptwelfare.com/guides/codex-recharge/"
