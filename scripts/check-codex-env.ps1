# ==============================================================================
# OpenAI Codex CLI 环境变量冲突与计费自检工具 (v1.4.0 · Windows)
# 适用平台 : Windows PowerShell 5.1 / PowerShell 7+
# 自检目的 : 排查已开通 ChatGPT Plus/Pro 却在 Codex CLI 报 insufficient_quota 的根因
#            （环境变量 OPENAI_API_KEY / OPENAI_BASE_URL 残留冲突），同时核验 Node/Codex
#            安装状态与 OpenAI 端点连通性。
# 使用方式 : .\scripts\check-codex-env.ps1 [-Redact] [-NoPause] [-Help]
#            -Redact,  -r : 脱敏模式（隐藏外部扩展链接，适合录屏/截图/提 Issue）
#            -NoPause, -n : 运行结束后直接退出，不保持界面（适合自动化脚本调用）
# ==============================================================================

[CmdletBinding()]
param(
    [Alias('r')]
    [switch]$Redact,

    [Alias('n')]
    [switch]$NoPause,

    [Alias('h')]
    [switch]$Help
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'SilentlyContinue'

if ($Help) {
    Write-Host '用法: .\scripts\check-codex-env.ps1 [-Redact] [-NoPause]'
    Write-Host '  -Redact,  -r   脱敏模式（自动隐藏外部扩展链接，方便录屏/截图/提 Issue）'
    Write-Host '  -NoPause, -n   运行结束后直接退出，不保持界面（适合自动化脚本）'
    Write-Host ''
    Write-Host '自检目的:'
    Write-Host '  排查 OPENAI_API_KEY 等环境变量残留导致的 Codex CLI 计费通道冲突（不打印明文 Key），'
    Write-Host '  检查 Node.js / Codex CLI / ~/.codex 配置与 OpenAI 连通性。'
    exit 0
}

try {
    $proto = [Net.SecurityProtocolType]::Tls12
    if ([Enum]::GetNames([Net.SecurityProtocolType]) -contains 'Tls13') {
        $proto = $proto -bor [Net.SecurityProtocolType]::Tls13
    }
    [Net.ServicePointManager]::SecurityProtocol = $proto
} catch {}

$script:PassCount = 0
$script:WarnCount = 0
$script:FailCount = 0
$script:NoColor = -not [string]::IsNullOrEmpty($env:NO_COLOR)
$script:FixHints = New-Object System.Collections.Generic.List[string]

$script:UtmBase = 'utm_source=github&utm_medium=script_menu&utm_campaign=codex-cli-guide'
$script:CodexGuideUrl = "https://gptwelfare.com/guides/codex-recharge/?$($script:UtmBase)&utm_content=menu-codex-recharge"
$script:GptGuideUrl = "https://gptwelfare.com/guides/gpt-recharge/?$($script:UtmBase)&utm_content=menu-gpt-recharge"
$script:PlusDirectUrl = "https://goodshopit.online/products/goodshop-gpt-plus-direct?$($script:UtmBase)&utm_content=menu-gpt-plus"
$script:ShopCatUrl = "https://goodshopit.online/categories/gpt-recharge?$($script:UtmBase)&utm_content=menu-shop-cat"
$script:SmsOnceUrl = "https://goodshopit.online/products/codex-phone-once-channel-2?$($script:UtmBase)&utm_content=menu-sms-ch2"
$script:CodexApiUrl = "https://goodshopit.online/products/goodshop-prodseller-codex10m?$($script:UtmBase)&utm_content=menu-codex-api10m"
$script:LoginToolRepoUrl = 'https://github.com/betterzhu6-glitch/codex-login-troubleshooter'
$script:CalcBaseUrl = 'https://betterzhu6-glitch.github.io/codex-cli-setup-and-billing-guide-zh/quota-checker/'
$script:CalcUrl = 'https://betterzhu6-glitch.github.io/codex-cli-setup-and-billing-guide-zh/codex-recharge/'
$script:RepoUrl = 'https://github.com/betterzhu6-glitch/codex-cli-setup-and-billing-guide-zh'

function Write-ColorLine {
    param(
        [string]$Text,
        [ConsoleColor]$Color = [ConsoleColor]::Gray,
        [switch]$NoNewline
    )
    if ($script:NoColor) {
        if ($NoNewline) { Write-Host -NoNewline $Text } else { Write-Host $Text }
    } else {
        if ($NoNewline) { Write-Host -NoNewline $Text -ForegroundColor $Color } else { Write-Host $Text -ForegroundColor $Color }
    }
}

function Add-FixHint {
    param([string]$Hint)
    if (-not [string]::IsNullOrWhiteSpace($Hint) -and -not $script:FixHints.Contains($Hint)) {
        $script:FixHints.Add($Hint)
    }
}

function Write-Section {
    param([string]$Index, [string]$Title)
    Write-Host ''
    Write-ColorLine ("[{0}] {1}" -f $Index, $Title) -Color Cyan
    Write-ColorLine '----------------------------------------------------------------------' -Color DarkGray
}

function Write-Ok {
    param([string]$Message)
    $script:PassCount++
    Write-Host -NoNewline '  '
    Write-ColorLine '[通过]' -Color Green -NoNewline
    Write-Host (" {0}" -f $Message)
}

function Write-Warn {
    param([string]$Message)
    $script:WarnCount++
    Write-Host -NoNewline '  '
    Write-ColorLine '[警告]' -Color Yellow -NoNewline
    Write-Host (" {0}" -f $Message)
}

function Write-Fail {
    param([string]$Message)
    $script:FailCount++
    Write-Host -NoNewline '  '
    Write-ColorLine '[失败]' -Color Red -NoNewline
    Write-Host (" {0}" -f $Message)
}

function Write-Info {
    param([string]$Message)
    Write-Host -NoNewline '  '
    Write-ColorLine '[信息]' -Color DarkGray -NoNewline
    Write-Host (" {0}" -f $Message)
}

function Open-BrowserUrl {
    param([string]$Url, [string]$Label)
    try {
        Start-Process $Url | Out-Null
        Write-ColorLine ("  -> 已在默认浏览器打开 {0}: {1}" -f $Label, $Url) -Color Green
    } catch {
        Write-ColorLine ("  -> 自动打开浏览器失败，请手动复制访问: {0}" -f $Url) -Color Yellow
    }
}

function Show-InteractiveMenu {
    $isInteractive = (-not $NoPause) -and [Environment]::UserInteractive
    if ($isInteractive) {
        try {
            if ([Console]::IsInputRedirected) { $isInteractive = $false }
        } catch {}
    }

    Write-Host ''
    if ($Redact) {
        if ($isInteractive) {
            Write-ColorLine '当前处于脱敏模式（-Redact），已自动隐藏外部扩展链接，界面已保持方便截图/录屏。' -Color DarkGray
            Write-ColorLine '按 Enter 键关闭窗口... (自动化调用可加 -NoPause 跳过停留)' -Color Cyan
            try { $null = Read-Host } catch {}
        }
        return
    }

    Write-ColorLine '----------------------------------------------------------------------' -Color DarkGray
    Write-ColorLine '[一键快捷跳转]（输入序号即可在浏览器打开对应教程或核对页）' -Color Cyan
    Write-Host '  [1] AI 福利站：Codex 充值/点数/API 完整免费教程    : gptwelfare.com/guides/codex-recharge/'
    Write-Host '  [2] AI 福利站：ChatGPT Plus 国内充值图文教程       : gptwelfare.com/guides/gpt-recharge/'
    Write-Host '  [3] ChatGPT Plus 本人直充（含 Codex 配额·免密码）  : goodshopit.online/products/goodshop-gpt-plus-direct'
    Write-Host '  [4] Codex 点数加购 & 全部 GPT 现货分类页           : goodshopit.online/categories/gpt-recharge'
    Write-Host '  [5] Codex 单次接码·渠道2（过 add-phone 手机验证）  : goodshopit.online/products/codex-phone-once-channel-2'
    Write-Host '  [6] Codex API 10M 短期包（按量直用，免客户端验证） : goodshopit.online/products/goodshop-prodseller-codex10m'
    Write-Host ("  [7] Codex 登录 7 项深度自检工具（OAuth/IPv6/1455） : {0}" -f $script:LoginToolRepoUrl)
    Write-Host ("  [8] Codex 实时充值比价 & 5h/周额度重置倒计时页     : {0}" -f $script:CalcUrl)
    if ($isInteractive) {
        Write-ColorLine '  [Enter] 直接关闭当前窗口' -Color DarkGray
    }
    Write-ColorLine '----------------------------------------------------------------------' -Color DarkGray

    if (-not $isInteractive) { return }

    while ($true) {
        try {
            $choice = Read-Host '请输入 1~8 一键跳转浏览器，或直接按 Enter 退出'
        } catch {
            break
        }
        if ([string]::IsNullOrWhiteSpace($choice)) { break }
        switch ($choice.Trim().ToLowerInvariant()) {
            '1' { Open-BrowserUrl -Url $script:CodexGuideUrl -Label 'AI 福利站 Codex 充值教程' }
            '2' { Open-BrowserUrl -Url $script:GptGuideUrl -Label 'AI 福利站 GPT 充值教程' }
            '3' { Open-BrowserUrl -Url $script:PlusDirectUrl -Label 'ChatGPT Plus 本人账号直充' }
            '4' { Open-BrowserUrl -Url $script:ShopCatUrl -Label 'GoodShopit GPT/Codex 全部现货' }
            '5' { Open-BrowserUrl -Url $script:SmsOnceUrl -Label 'Codex 单次接码·渠道2' }
            '6' { Open-BrowserUrl -Url $script:CodexApiUrl -Label 'Codex API 10M 短期包' }
            '7' { Open-BrowserUrl -Url $script:LoginToolRepoUrl -Label 'Codex 登录 7 项深度诊断工具' }
            '8' { Open-BrowserUrl -Url $script:CalcUrl -Label 'Codex 实时比价与额度重置倒计时工作台' }
            'q' { return }
            '0' { return }
            default {
                Write-ColorLine '  输入无效，请输入 1~8，或直接按 Enter 键关闭窗口。' -Color Yellow
            }
        }
    }
}

$redactLabel = if ($Redact) { '已开启（录屏/截图脱敏）' } else { '未开启（标准模式）' }
Write-ColorLine '======================================================================' -Color Cyan
Write-ColorLine '     OpenAI Codex CLI 环境变量冲突与计费自检工具 (v1.4.0 · Windows)' -Color Cyan
Write-ColorLine '======================================================================' -Color Cyan
Write-ColorLine ("PowerShell: {0} | 时间: {1} | 脱敏模式: {2}" -f $PSVersionTable.PSVersion.ToString(), (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $redactLabel) -Color DarkGray

# ==============================================================================
# [1/4] 环境变量与计费通道冲突检查（全程不打印明文 Key）
# ==============================================================================
Write-Section '1/4' '环境变量与计费通道冲突检查（不打印明文 Key）'

$vars = @('OPENAI_API_KEY', 'OPENAI_BASE_URL', 'OPENAI_ORG_ID', 'OPENAI_PROJECT', 'CODEX_API_KEY')
$conflictFound = $false
foreach ($v in $vars) {
    $procVal = [Environment]::GetEnvironmentVariable($v, 'Process')
    $userVal = [Environment]::GetEnvironmentVariable($v, 'User')
    $machVal = [Environment]::GetEnvironmentVariable($v, 'Machine')
    $scopes = New-Object System.Collections.Generic.List[string]
    $valLen = 0
    if (-not [string]::IsNullOrWhiteSpace($procVal)) { $scopes.Add('当前会话'); $valLen = $procVal.Length }
    if (-not [string]::IsNullOrWhiteSpace($userVal)) { $scopes.Add('用户级持久化'); if ($valLen -eq 0) { $valLen = $userVal.Length } }
    if (-not [string]::IsNullOrWhiteSpace($machVal)) { $scopes.Add('系统级持久化'); if ($valLen -eq 0) { $valLen = $machVal.Length } }

    if ($scopes.Count -gt 0) {
        $conflictFound = $true
        Write-Warn ("检测到 {0} 已设置（长度={1}，作用域：{2}）-> Codex CLI 可能误走 API 计费！" -f $v, $valLen, ($scopes -join '/'))
    } else {
        Write-Ok ("{0} 未设置（无冲突）" -f $v)
    }
}

if ($conflictFound) {
    Add-FixHint '【解除 Plus 与 API 计费冲突】若你已开通 ChatGPT Plus/Pro 却报 insufficient_quota，请先清理残留环境变量：Remove-Item Env:OPENAI_API_KEY, Env:OPENAI_BASE_URL -ErrorAction SilentlyContinue；如存在于用户级持久化，请执行 [Environment]::SetEnvironmentVariable("OPENAI_API_KEY",$null,"User") 后重开终端。'
}

# ==============================================================================
# [2/4] Node.js / Codex CLI 与本地配置目录检查
# ==============================================================================
Write-Section '2/4' 'Node.js / Codex CLI 与 ~/.codex 配置检查'

if (Get-Command node -ErrorAction SilentlyContinue) {
    Write-Ok ("Node.js 已安装: {0}" -f ((node -v 2>$null) -join '').Trim())
} else {
    Write-Warn '未检测到 Node.js（安装 Codex CLI 需要 Node.js 18+）'
    Add-FixHint '【安装 Node.js】前往 https://nodejs.org/ 安装 LTS 版本后重开终端。'
}

if (Get-Command codex -ErrorAction SilentlyContinue) {
    $cVer = ((codex --version 2>$null) | Select-Object -First 1)
    Write-Ok ("Codex CLI 已安装: {0}" -f $(if ($cVer) { $cVer } else { '已就绪' }))
} else {
    Write-Warn '未检测到 codex 命令（可通过 npm i -g @openai/codex 安装）'
    Add-FixHint '【安装 Codex CLI】在终端执行：npm i -g @openai/codex'
}

$codexDir = Join-Path $HOME '.codex'
if (Test-Path $codexDir) {
    Write-Info ("已检测到配置目录: {0}" -f $codexDir)
    $authFile = Join-Path $codexDir 'auth.json'
    if (Test-Path $authFile) {
        Write-Info '存在 ~/.codex/auth.json（如切换账号后仍异常，可备份移走后重新 codex login）'
    }
    $cfgFile = Join-Path $codexDir 'config.toml'
    if (Test-Path $cfgFile) {
        $cfgText = Get-Content -Path $cfgFile -Raw -ErrorAction SilentlyContinue
        if ($cfgText -and ($cfgText -match 'base_url|env_key|OPENAI_API_KEY')) {
            Write-Warn '~/.codex/config.toml 中包含自定义 base_url 或 env_key，请确认是否与 Plus 账号登录冲突'
            Add-FixHint '【核对 config.toml】检查 ~/.codex/config.toml 是否强制指定了第三方 API model_provider，使用 Plus 账号登录时请注释或移除该段配置。'
        } else {
            Write-Ok '~/.codex/config.toml 未发现明显的自定义 API 覆盖项'
        }
    }
} else {
    Write-Ok '~/.codex 目录尚未初始化（本地状态干净）'
}

# ==============================================================================
# [3/4] OpenAI 核心端点 HTTPS 连通性检查
# ==============================================================================
Write-Section '3/4' 'OpenAI 核心端点 HTTPS 连通性检查'

foreach ($target in @('https://chatgpt.com', 'https://api.openai.com')) {
    $code = 0
    try {
        $req = [System.Net.HttpWebRequest]::Create($target)
        $req.Method = 'HEAD'
        $req.Timeout = 8000
        $req.AllowAutoRedirect = $false
        $req.UserAgent = 'codex-env-checker/1.3.0'
        $resp = $req.GetResponse()
        $code = [int]$resp.StatusCode
        $resp.Close()
    } catch [System.Net.WebException] {
        if ($_.Exception.Response) {
            $code = [int]$_.Exception.Response.StatusCode
        }
    } catch {}

    if ($code -ge 200 -and $code -lt 500) {
        if ($code -eq 403) {
            Write-Warn ("{0} -> HTTP 403（已连通，但当前节点可能触发 WAF/地区限制）" -f $target)
            Add-FixHint '【排查节点与验证环境】当前出口 IP 触发了 403，建议切换纯净海外节点，或使用配套的 codex-login-troubleshooter 做 7 项深度诊断。'
        } else {
            Write-Ok ("{0} -> HTTP {1}（端点可达）" -f $target, $code)
        }
    } else {
        Write-Fail ("{0} -> 无法连通（HTTP {1:D3}，请检查代理或开启 TUN 模式）" -f $target, $code)
        Add-FixHint '【修复终端代理】终端当前无法直连 OpenAI 端点，请开启代理客户端 TUN/增强模式或配置 HTTPS_PROXY。'
    }
}

# ==============================================================================
# [4/4] Codex 5h/周额度与实时重置时间自查（只读 ~/.codex/sessions 元数据，绝不读取对话）
# ==============================================================================
Write-Section '4/4' 'Codex 5h/周额度与实时重置时间自查（只读本地 rate_limits 元数据）'

function ConvertFrom-EpochLocal {
    param([long]$EpochSec)
    $origin = New-Object System.DateTime(1970, 1, 1, 0, 0, 0, [System.DateTimeKind]::Utc)
    return $origin.AddSeconds($EpochSec).ToLocalTime()
}

function Format-RemainingSpan {
    param([long]$TargetEpoch)
    $nowUtc = [DateTime]::UtcNow
    $origin = New-Object System.DateTime(1970, 1, 1, 0, 0, 0, [System.DateTimeKind]::Utc)
    $diffSec = [long][Math]::Floor(($origin.AddSeconds($TargetEpoch) - $nowUtc).TotalSeconds)
    if ($diffSec -le 0) { return '已重置 / 当前窗口空闲' }
    $d = [int][Math]::Floor($diffSec / 86400)
    $h = [int][Math]::Floor(($diffSec % 86400) / 3600)
    $m = [int][Math]::Floor(($diffSec % 3600) / 60)
    if ($d -gt 0) { return ("还剩 {0}天 {1}小时 {2}分钟" -f $d, $h, $m) }
    return ("还剩 {0}小时 {1}分钟" -f $h, $m)
}

$sessionsDir = Join-Path $codexDir 'sessions'
$latestRl = $null
if (Test-Path $sessionsDir) {
    $jsonlFiles = @(Get-ChildItem -Path $sessionsDir -Filter '*.jsonl' -Recurse -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 12)
    foreach ($jf in $jsonlFiles) {
        $matched = @(Select-String -Path $jf.FullName -SimpleMatch '"rate_limits"' -ErrorAction SilentlyContinue)
        if ($matched.Count -gt 0) {
            for ($k = $matched.Count - 1; $k -ge 0; $k--) {
                try {
                    $obj = $matched[$k].Line | ConvertFrom-Json -ErrorAction Stop
                    $rl = $null
                    if ($obj.PSObject.Properties['payload'] -and $obj.payload -and $obj.payload.PSObject.Properties['rate_limits']) {
                        $rl = $obj.payload.rate_limits
                    } elseif ($obj.PSObject.Properties['rate_limits']) {
                        $rl = $obj.rate_limits
                    }
                    if ($rl -and ($rl.primary -or $rl.secondary)) {
                        $latestRl = $rl
                        break
                    }
                } catch {}
            }
        }
        if ($latestRl) { break }
    }
}

if ($latestRl) {
    $qsParts = New-Object System.Collections.Generic.List[string]
    if ($latestRl.primary) {
        $p5 = $latestRl.primary.used_percent
        $r5 = [long]$latestRl.primary.resets_at
        $r5Local = (ConvertFrom-EpochLocal -EpochSec $r5).ToString('yyyy-MM-dd HH:mm:ss')
        $r5Rem = Format-RemainingSpan -TargetEpoch $r5
        $r5Active = ($r5 -gt [long][Math]::Floor(([DateTime]::UtcNow - (New-Object System.DateTime(1970,1,1,0,0,0,[DateTimeKind]::Utc))).TotalSeconds))
        $qsParts.Add(("p5={0}" -f $p5))
        $qsParts.Add(("r5={0}" -f $r5))
        if ($r5Active -and [double]$p5 -ge 85) {
            Write-Warn ("5h 滚动窗口：已用 {0}% | 重置时间 {1}（{2}）" -f $p5, $r5Local, $r5Rem)
            Add-FixHint '【5h 窗口接近触顶】可等待上方重置倒计时，或按需加购 Codex Credits 点数（250/500 点）或短期 API 冲刺包继续编码。'
        } else {
            Write-Ok ("5h 滚动窗口：上次记录 {0}% | 重置时间 {1}（{2}）" -f $p5, $r5Local, $r5Rem)
        }
    }
    if ($latestRl.secondary) {
        $p7 = $latestRl.secondary.used_percent
        $r7 = [long]$latestRl.secondary.resets_at
        $r7Local = (ConvertFrom-EpochLocal -EpochSec $r7).ToString('yyyy-MM-dd HH:mm:ss')
        $r7Rem = Format-RemainingSpan -TargetEpoch $r7
        $r7Active = ($r7 -gt [long][Math]::Floor(([DateTime]::UtcNow - (New-Object System.DateTime(1970,1,1,0,0,0,[DateTimeKind]::Utc))).TotalSeconds))
        $qsParts.Add(("p7={0}" -f $p7))
        $qsParts.Add(("r7={0}" -f $r7))
        if ($r7Active -and [double]$p7 -ge 85) {
            Write-Warn ("7天周配额窗口：已用 {0}% | 重置时间 {1}（{2}）" -f $p7, $r7Local, $r7Rem)
            Add-FixHint '【周配额接近触顶】本周剩余额度紧张，可在在线比价页对比加购 Codex 点数或升级 Pro 5x 的成本。'
        } else {
            Write-Ok ("7天周配额窗口：已用 {0}% | 重置时间 {1}（{2}）" -f $p7, $r7Local, $r7Rem)
        }
    }
    if ($latestRl.credits -and $null -ne $latestRl.credits.balance) {
        Write-Info ("Codex Credits 点数余额: {0}（仅在本地终端展示，不写入网址参数）" -f $latestRl.credits.balance)
    }
    if ($qsParts.Count -gt 0) {
        # Use URL fragment (#...) instead of HTTP query (?...) so local quota timestamps never leave the browser in HTTP requests
        $script:CalcUrl = "{0}#{1}" -f $script:CalcBaseUrl, ($qsParts -join '&')
        Write-Info '菜单 [8] 将通过本地 URL Fragment（#后内容，RFC 3986 不随 HTTP 请求发往任何服务器）带入 5h/周倒计时，页面加载后会自动清空地址栏参数。'
    }
} else {
    Write-Info '未在 ~/.codex/sessions 检测到历史 rate_limits 元数据（在 Codex CLI 中运行一次 /status 即可生成，也可直接在菜单 [8] 手动启动 5h 倒计时）'
}

# ==============================================================================
# 诊断汇总与交互菜单
# ==============================================================================
Write-Host ''
Write-ColorLine '======================================================================' -Color Cyan
Write-Host -NoNewline '检测汇总：'
Write-ColorLine ("{0} 通过" -f $script:PassCount) -Color Green -NoNewline
Write-Host -NoNewline ' | '
Write-ColorLine ("{0} 警告" -f $script:WarnCount) -Color Yellow -NoNewline
Write-Host -NoNewline ' | '
Write-ColorLine ("{0} 失败" -f $script:FailCount) -Color Red
Write-ColorLine '======================================================================' -Color Cyan

if ($script:FixHints.Count -gt 0) {
    Write-Host ''
    Write-ColorLine '[针对性修复建议]' -Color Yellow
    $idx = 1
    foreach ($h in $script:FixHints) {
        Write-Host ("  {0}. {1}" -f $idx, $h)
        $idx++
    }
} else {
    Write-ColorLine '[结论] 环境变量与基础连通均正常，可直接通过 ChatGPT Plus/Pro 账号登录或按需选用 API 模式。' -Color Green
}

if ($Redact) {
    Write-ColorLine ("排查清单：{0}" -f $script:RepoUrl) -Color DarkGray
}

Show-InteractiveMenu
exit $(if ($script:FailCount -gt 0) { 2 } else { 0 })
