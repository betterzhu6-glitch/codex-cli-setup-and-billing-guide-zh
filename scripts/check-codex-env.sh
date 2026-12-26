#!/usr/bin/env bash
# ==============================================================================
# OpenAI Codex CLI 环境变量冲突与计费自检工具 (v1.4.0 · macOS/Linux/WSL2)
# 自检目的 : 排查已开通 ChatGPT Plus/Pro 却在 Codex CLI 报 insufficient_quota 的根因
#            （环境变量 OPENAI_API_KEY / OPENAI_BASE_URL 残留冲突），同时核验 Node/Codex
#            安装状态与 OpenAI 端点连通性。
# 使用方式 : bash scripts/check-codex-env.sh [--redact] [--no-pause] [--help]
# ==============================================================================
set -uo pipefail

REDACT=false
NO_PAUSE=false
for arg in "$@"; do
  case "$arg" in
    --redact|-r) REDACT=true ;;
    --no-pause|-n) NO_PAUSE=true ;;
    --help|-h)
      echo "用法: $0 [--redact] [--no-pause]"
      echo "  --redact,   -r   脱敏模式（隐藏外部扩展链接，方便录屏/截图/提 Issue）"
      echo "  --no-pause, -n   运行结束后直接退出，不保持界面（适合自动化脚本）"
      exit 0
      ;;
    *)
      echo "未知参数: $arg" >&2
      echo "用法: $0 [--redact] [--no-pause]" >&2
      exit 1
      ;;
  esac
done

PASS_COUNT=0
WARN_COUNT=0
FAIL_COUNT=0
FIX_HINTS=()

UTM_BASE="utm_source=github&utm_medium=script_menu&utm_campaign=codex-cli-guide"
CODEX_GUIDE_URL="https://gptwelfare.com/guides/codex-recharge/?${UTM_BASE}&utm_content=menu-codex-recharge"
GPT_GUIDE_URL="https://gptwelfare.com/guides/gpt-recharge/?${UTM_BASE}&utm_content=menu-gpt-recharge"
PLUS_DIRECT_URL="https://goodshopit.online/products/goodshop-gpt-plus-direct?${UTM_BASE}&utm_content=menu-gpt-plus"
SHOP_CAT_URL="https://goodshopit.online/categories/gpt-recharge?${UTM_BASE}&utm_content=menu-shop-cat"
SMS_ONCE_URL="https://goodshopit.online/products/codex-phone-once-channel-2?${UTM_BASE}&utm_content=menu-sms-ch2"
CODEX_API_URL="https://goodshopit.online/products/goodshop-prodseller-codex10m?${UTM_BASE}&utm_content=menu-codex-api10m"
LOGIN_TOOL_REPO_URL="https://github.com/betterzhu6-glitch/codex-login-troubleshooter"
CALC_BASE_URL="https://betterzhu6-glitch.github.io/codex-cli-setup-and-billing-guide-zh/quota-checker/"
CALC_URL="https://betterzhu6-glitch.github.io/codex-cli-setup-and-billing-guide-zh/codex-recharge/"
REPO_URL="https://github.com/betterzhu6-glitch/codex-cli-setup-and-billing-guide-zh"

if [[ -t 1 ]] && [[ -z "${NO_COLOR:-}" ]]; then
  C_RESET=$'\033[0m'
  C_BOLD=$'\033[1m'
  C_DIM=$'\033[2m'
  C_RED=$'\033[0;31m'
  C_GREEN=$'\033[0;32m'
  C_YELLOW=$'\033[0;33m'
  C_CYAN=$'\033[0;36m'
else
  C_RESET='' C_BOLD='' C_DIM='' C_RED='' C_GREEN='' C_YELLOW='' C_CYAN=''
fi

add_fix_hint() {
  local hint="$1"
  local existing
  for existing in "${FIX_HINTS[@]+"${FIX_HINTS[@]}"}"; do
    [[ "$existing" == "$hint" ]] && return
  done
  FIX_HINTS+=("$hint")
}

section() {
  printf '\n%s%s[%s] %s%s\n' "$C_CYAN" "$C_BOLD" "$1" "$2" "$C_RESET"
  printf '%s----------------------------------------------------------------------%s\n' "$C_DIM" "$C_RESET"
}

ok()   { PASS_COUNT=$((PASS_COUNT + 1)); printf '  %s[通过]%s %s\n' "$C_GREEN" "$C_RESET" "$1"; }
warn() { WARN_COUNT=$((WARN_COUNT + 1)); printf '  %s[警告]%s %s\n' "$C_YELLOW" "$C_RESET" "$1"; }
fail() { FAIL_COUNT=$((FAIL_COUNT + 1)); printf '  %s[失败]%s %s\n' "$C_RED" "$C_RESET" "$1"; }
info() { printf '  %s[信息]%s %s\n' "$C_DIM" "$C_RESET" "$1"; }

open_browser_url() {
  local url="$1"
  local label="$2"
  if command -v open >/dev/null 2>&1; then
    open "$url" >/dev/null 2>&1 && printf '  %s-> 已在默认浏览器打开 %s: %s%s\n' "$C_GREEN" "$label" "$url" "$C_RESET" && return
  elif command -v wslview >/dev/null 2>&1; then
    wslview "$url" >/dev/null 2>&1 && printf '  %s-> 已在默认浏览器打开 %s: %s%s\n' "$C_GREEN" "$label" "$url" "$C_RESET" && return
  elif command -v xdg-open >/dev/null 2>&1; then
    xdg-open "$url" >/dev/null 2>&1 &
    printf '  %s-> 已在默认浏览器打开 %s: %s%s\n' "$C_GREEN" "$label" "$url" "$C_RESET"
    return
  elif command -v cmd.exe >/dev/null 2>&1; then
    local cmd_url="${url//&/^&}"
    cmd.exe /c start "" "$cmd_url" >/dev/null 2>&1 && printf '  %s-> 已在默认浏览器打开 %s: %s%s\n' "$C_GREEN" "$label" "$url" "$C_RESET" && return
  fi
  printf '  %s-> 未检测到图形浏览器打开命令，请手动复制访问: %s%s\n' "$C_YELLOW" "$url" "$C_RESET"
}

show_interactive_menu() {
  local is_interactive=false
  if [[ "$NO_PAUSE" != true && -t 0 && -t 1 ]]; then
    is_interactive=true
  fi

  printf '\n'
  if [[ "$REDACT" == true ]]; then
    if [[ "$is_interactive" == true ]]; then
      printf '%s当前处于脱敏模式（--redact），已自动隐藏外部扩展链接，界面已保持方便截图/录屏。%s\n' "$C_DIM" "$C_RESET"
      printf '%s按 Enter 键关闭退出... (自动化调用可加 --no-pause 跳过停留)%s' "$C_CYAN" "$C_RESET"
      read -r _ || true
    fi
    return
  fi

  printf '%s----------------------------------------------------------------------%s\n' "$C_DIM" "$C_RESET"
  printf '%s%s[一键快捷跳转]%s（输入序号即可在浏览器打开对应教程或核对页）\n' "$C_CYAN" "$C_BOLD" "$C_RESET"
  echo "  [1] AI 福利站：Codex 充值/点数/API 完整免费教程    : gptwelfare.com/guides/codex-recharge/"
  echo "  [2] AI 福利站：ChatGPT Plus 国内充值图文教程       : gptwelfare.com/guides/gpt-recharge/"
  echo "  [3] ChatGPT Plus 本人直充（含 Codex 配额·免密码）  : goodshopit.online/products/goodshop-gpt-plus-direct"
  echo "  [4] Codex 点数加购 & 全部 GPT 现货分类页           : goodshopit.online/categories/gpt-recharge"
  echo "  [5] Codex 单次接码·渠道2（过 add-phone 手机验证）  : goodshopit.online/products/codex-phone-once-channel-2"
  echo "  [6] Codex API 10M 短期包（按量直用，免客户端验证） : goodshopit.online/products/goodshop-prodseller-codex10m"
  echo "  [7] Codex 登录 7 项深度自检工具（OAuth/IPv6/1455） : ${LOGIN_TOOL_REPO_URL}"
  echo "  [8] Codex 实时充值比价 & 5h/周额度重置倒计时页     : ${CALC_URL}"
  if [[ "$is_interactive" == true ]]; then
    printf '%s  [Enter] 直接关闭退出%s\n' "$C_DIM" "$C_RESET"
  fi
  printf '%s----------------------------------------------------------------------%s\n' "$C_DIM" "$C_RESET"

  if [[ "$is_interactive" != true ]]; then
    return
  fi

  local choice=""
  while true; do
    printf '%s请输入 1~8 一键跳转浏览器，或直接按 Enter 退出: %s' "$C_CYAN" "$C_RESET"
    if ! read -r choice; then
      break
    fi
    choice="$(printf '%s' "$choice" | tr -d '[:space:]')"
    case "$choice" in
      ""|0|q|Q) break ;;
      1) open_browser_url "$CODEX_GUIDE_URL" "AI 福利站 Codex 充值教程" ;;
      2) open_browser_url "$GPT_GUIDE_URL" "AI 福利站 GPT 充值教程" ;;
      3) open_browser_url "$PLUS_DIRECT_URL" "ChatGPT Plus 本人账号直充" ;;
      4) open_browser_url "$SHOP_CAT_URL" "GoodShopit GPT/Codex 全部现货" ;;
      5) open_browser_url "$SMS_ONCE_URL" "Codex 单次接码·渠道2" ;;
      6) open_browser_url "$CODEX_API_URL" "Codex API 10M 短期包" ;;
      7) open_browser_url "$LOGIN_TOOL_REPO_URL" "Codex 登录 7 项深度诊断工具" ;;
      8) open_browser_url "$CALC_URL" "Codex 实时比价与额度重置倒计时工作台" ;;
      *) printf '  %s输入无效，请输入 1~8，或直接按 Enter 键关闭退出。%s\n' "$C_YELLOW" "$C_RESET" ;;
    esac
  done
}

redact_label="未开启（标准模式）"
[[ "$REDACT" == true ]] && redact_label="已开启（录屏/截图脱敏）"

printf '%s%s======================================================================%s\n' "$C_CYAN" "$C_BOLD" "$C_RESET"
printf '%s%s   OpenAI Codex CLI 环境变量冲突与计费自检工具 (v1.4.0 · Unix/WSL2)%s\n' "$C_CYAN" "$C_BOLD" "$C_RESET"
printf '%s%s======================================================================%s\n' "$C_CYAN" "$C_BOLD" "$C_RESET"
printf '%s系统: %s | 时间: %s | 脱敏模式: %s%s\n' "$C_DIM" "$(uname -s) $(uname -m)" "$(date '+%Y-%m-%d %H:%M:%S')" "$redact_label" "$C_RESET"

section "1/4" "环境变量与计费通道冲突检查（不打印明文 Key）"
FOUND=0
for var in OPENAI_API_KEY OPENAI_BASE_URL OPENAI_ORG_ID OPENAI_PROJECT CODEX_API_KEY; do
  val="${!var:-}"
  if [[ -n "$val" ]]; then
    FOUND=1
    warn "检测到 ${var} 已设置（长度=${#val}）-> Codex CLI 可能误走 API 计费！"
  else
    ok "${var} 未设置（无冲突）"
  fi
done
if (( FOUND == 1 )); then
  add_fix_hint "【解除 Plus 与 API 计费冲突】若你已开通 ChatGPT Plus/Pro 却报 insufficient_quota，请先清理残留环境变量：unset OPENAI_API_KEY OPENAI_BASE_URL（并检查 ~/.zshrc / ~/.bashrc 中是否有历史导出）。"
fi

section "2/4" "Node.js / Codex CLI 与 ~/.codex 配置检查"
if command -v node >/dev/null 2>&1; then
  ok "Node.js 已安装: $(node -v 2>/dev/null || echo unknown)"
else
  warn "未检测到 Node.js（安装 Codex CLI 需要 Node.js 18+）"
  add_fix_hint "【安装 Node.js】请先安装 Node.js LTS 版本后重试。"
fi

if command -v codex >/dev/null 2>&1; then
  ok "Codex CLI 已安装: $(codex --version 2>/dev/null | head -n 1 || echo installed)"
else
  warn "未检测到 codex 命令（可通过 npm i -g @openai/codex 安装）"
  add_fix_hint "【安装 Codex CLI】执行：npm i -g @openai/codex"
fi

if [[ -d "$HOME/.codex" ]]; then
  info "已检测到配置目录: ~/.codex"
  [[ -f "$HOME/.codex/auth.json" ]] && info "存在 ~/.codex/auth.json（如切换账号后异常可先备份移走再重新 codex login）"
  if [[ -f "$HOME/.codex/config.toml" ]] && grep -qE 'base_url|env_key|OPENAI_API_KEY' "$HOME/.codex/config.toml" 2>/dev/null; then
    warn "~/.codex/config.toml 中包含自定义 base_url 或 env_key，请确认是否与 Plus 账号登录冲突"
    add_fix_hint "【核对 config.toml】检查 ~/.codex/config.toml 是否指定了第三方 API model_provider，使用 Plus 账号登录时请注释或移除。"
  elif [[ -f "$HOME/.codex/config.toml" ]]; then
    ok "~/.codex/config.toml 未发现明显的自定义 API 覆盖项"
  fi
else
  ok "~/.codex 目录尚未初始化（本地状态干净）"
fi

section "3/4" "OpenAI 核心端点 HTTPS 连通性检查"
if ! command -v curl >/dev/null 2>&1; then
  warn "未检测到 curl，跳过 HTTPS 连通性检测"
else
  for url in https://chatgpt.com https://api.openai.com; do
    code="$(curl -sS -o /dev/null -m 8 -w "%{http_code}" "$url" 2>/dev/null || echo "000")"
    if [[ "$code" =~ ^[234][0-9]{2}$ ]]; then
      if [[ "$code" == "403" ]]; then
        warn "${url} -> HTTP 403（已连通，但当前节点可能触发 WAF/地区限制）"
        add_fix_hint "【排查节点与验证环境】当前出口 IP 触发了 403，建议切换纯净海外节点，或使用配套的 codex-login-troubleshooter 做 7 项深度诊断。"
      else
        ok "${url} -> HTTP ${code}（端点可达）"
      fi
    else
      fail "${url} -> 无法连通（HTTP ${code}，请检查代理或开启 TUN 模式）"
      add_fix_hint "【修复终端代理】终端当前无法直连 OpenAI 端点，请开启代理客户端 TUN/增强模式或配置 HTTPS_PROXY。"
    fi
  done
fi

section "4/4" "Codex 5h/周额度与实时重置时间自查（只读本地 rate_limits 元数据）"
QUOTA_OUT=""
if [[ -d "$HOME/.codex/sessions" ]]; then
  if command -v python3 >/dev/null 2>&1; then
    QUOTA_OUT="$(python3 - "$HOME/.codex/sessions" <<'PYEOF'
import json, pathlib, sys, time
sdir = pathlib.Path(sys.argv[1])
files = sorted(sdir.rglob("*.jsonl"), key=lambda p: p.stat().st_mtime, reverse=True)[:12]
rl = None
for f in files:
    try:
        lines = f.read_text(encoding="utf-8", errors="replace").splitlines()
    except Exception:
        continue
    for ln in reversed(lines):
        if '"rate_limits"' not in ln:
            continue
        try:
            obj = json.loads(ln)
            cand = (obj.get("payload") or {}).get("rate_limits") or obj.get("rate_limits")
            if isinstance(cand, dict) and (cand.get("primary") or cand.get("secondary")):
                rl = cand
                break
        except Exception:
            pass
    if rl:
        break
if not rl:
    sys.exit(0)
def fmt_rem(ts):
    d = int(ts - time.time())
    if d <= 0: return "已重置 / 当前窗口空闲"
    days, rem = divmod(d, 86400)
    hrs, rem = divmod(rem, 3600)
    mins = rem // 60
    return f"还剩 {days}天 {hrs}小时 {mins}分钟" if days else f"还剩 {hrs}小时 {mins}分钟"
def fmt_tm(ts):
    return time.strftime("%Y-%m-%d %H:%M:%S", time.localtime(ts))
qs = []
p = rl.get("primary") or {}
if p.get("resets_at"):
    u5, r5 = p.get("used_percent", 0), int(p["resets_at"])
    qs.extend([f"p5={u5}", f"r5={r5}"])
    lvl = "WARN" if (r5 > time.time() and float(u5) >= 85) else "OK"
    print(f"{lvl}|5h 滚动窗口：上次记录 {u5}% | 重置时间 {fmt_tm(r5)}（{fmt_rem(r5)}）")
s = rl.get("secondary") or {}
if s.get("resets_at"):
    u7, r7 = s.get("used_percent", 0), int(s["resets_at"])
    qs.extend([f"p7={u7}", f"r7={r7}"])
    lvl = "WARN" if (r7 > time.time() and float(u7) >= 85) else "OK"
    print(f"{lvl}|7天周配额窗口：已用 {u7}% | 重置时间 {fmt_tm(r7)}（{fmt_rem(r7)}）")
cr = (rl.get("credits") or {}).get("balance")
if cr is not None:
    print(f"INFO|Codex Credits 点数余额: {cr}（仅在本地终端展示，不写入网址参数）")
if qs:
    print("FRAG|" + "&".join(qs))
PYEOF
)"
  elif command -v node >/dev/null 2>&1; then
    QUOTA_OUT="$(node -e '
const fs=require("fs"),path=require("path");
function walk(d,acc){for(const e of fs.readdirSync(d,{withFileTypes:true})){const p=path.join(d,e.name);if(e.isDirectory())walk(p,acc);else if(e.name.endsWith(".jsonl"))acc.push({p,mt:fs.statSync(p).mtimeMs});}}
const files=[];try{walk(process.argv[1],files);}catch{}
files.sort((a,b)=>b.mt-a.mt);
let rl=null;
for(const f of files.slice(0,12)){
  const lines=fs.readFileSync(f.p,"utf8").split(/\r?\n/);
  for(let i=lines.length-1;i>=0;i--){
    if(!lines[i].includes("\"rate_limits\""))continue;
    try{const o=JSON.parse(lines[i]);const c=(o.payload&&o.payload.rate_limits)||o.rate_limits;if(c&&(c.primary||c.secondary)){rl=c;break;}}catch{}
  }
  if(rl)break;
}
if(!rl)process.exit(0);
const pad=n=>n<10?"0"+n:""+n;
const fmtTm=ts=>{const d=new Date(ts*1000);return `${d.getFullYear()}-${pad(d.getMonth()+1)}-${pad(d.getDate())} ${pad(d.getHours())}:${pad(d.getMinutes())}:${pad(d.getSeconds())}`;};
const fmtRem=ts=>{const d=Math.floor(ts-Date.now()/1000);if(d<=0)return "已重置 / 当前窗口空闲";const days=Math.floor(d/86400),h=Math.floor((d%86400)/3600),m=Math.floor((d%3600)/60);return days?`还剩 ${days}天 ${h}小时 ${m}分钟`:`还剩 ${h}小时 ${m}分钟`;};
const qs=[];
if(rl.primary&&rl.primary.resets_at){const u=rl.primary.used_percent||0,r=Math.floor(rl.primary.resets_at);qs.push("p5="+u,"r5="+r);console.log(`${(r>Date.now()/1000&&u>=85)?"WARN":"OK"}|5h 滚动窗口：上次记录 ${u}% | 重置时间 ${fmtTm(r)}（${fmtRem(r)}）`);}
if(rl.secondary&&rl.secondary.resets_at){const u=rl.secondary.used_percent||0,r=Math.floor(rl.secondary.resets_at);qs.push("p7="+u,"r7="+r);console.log(`${(r>Date.now()/1000&&u>=85)?"WARN":"OK"}|7天周配额窗口：已用 ${u}% | 重置时间 ${fmtTm(r)}（${fmtRem(r)}）`);}
if(rl.credits&&rl.credits.balance!=null){console.log(`INFO|Codex Credits 点数余额: ${rl.credits.balance}（仅在本地终端展示，不写入网址参数）`);}
if(qs.length)console.log("FRAG|"+qs.join("&"));
' "$HOME/.codex/sessions" 2>/dev/null || true)"
  fi
fi

if [[ -n "$QUOTA_OUT" ]]; then
  while IFS='|' read -r lvl msg; do
    case "$lvl" in
      OK) ok "$msg" ;;
      WARN)
        warn "$msg"
        add_fix_hint "【配额接近触顶】可等待上方重置倒计时，或按需加购 Codex Credits 点数（250/500 点）或短期 API 冲刺包继续编码。"
        ;;
      INFO) info "$msg" ;;
      FRAG)
        # Use URL fragment (#...) instead of HTTP query (?...) so local quota timestamps never leave the browser in HTTP requests
        CALC_URL="${CALC_BASE_URL}#${msg}"
        info "菜单 [8] 将通过本地 URL Fragment（#后内容，不随 HTTP 请求发往任何服务器）带入 5h/周倒计时，页面加载后会自动清空地址栏参数。"
        ;;
    esac
  done <<< "$QUOTA_OUT"
else
  info "未在 ~/.codex/sessions 检测到历史 rate_limits 元数据（在 Codex CLI 运行 /status 即可生成，或菜单 [8] 手动启动 5h 倒计时）"
fi

printf '\n%s%s======================================================================%s\n' "$C_CYAN" "$C_BOLD" "$C_RESET"
printf '%s检测汇总：%s%s%d 通过%s | %s%d 警告%s | %s%d 失败%s\n' \
  "$C_BOLD" "$C_RESET" "$C_GREEN" "$PASS_COUNT" "$C_RESET" "$C_YELLOW" "$WARN_COUNT" "$C_RESET" "$C_RED" "$FAIL_COUNT" "$C_RESET"
printf '%s%s======================================================================%s\n' "$C_CYAN" "$C_BOLD" "$C_RESET"

if (( ${#FIX_HINTS[@]} > 0 )); then
  printf '\n%s%s[针对性修复建议]%s\n' "$C_YELLOW" "$C_BOLD" "$C_RESET"
  IDX=1
  for hint in "${FIX_HINTS[@]}"; do
    printf '  %d. %s\n' "$IDX" "$hint"
    IDX=$((IDX + 1))
  done
else
  printf '%s[结论]%s 环境变量与基础连通均正常，可直接通过 ChatGPT Plus/Pro 账号登录或按需选用 API 模式。\n' "$C_GREEN" "$C_RESET"
fi

if [[ "$REDACT" == true ]]; then
  printf '%s排查清单：%s%s\n' "$C_DIM" "$REPO_URL" "$C_RESET"
fi

show_interactive_menu
exit $(( FAIL_COUNT > 0 ? 2 : 0 ))
