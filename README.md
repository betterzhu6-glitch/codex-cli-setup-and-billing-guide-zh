# 2027 codex怎么充值（Codex充值实时查询）& Tibo 官方重置活动汇总 / ChatGPT Plus、点数与 API 排坑指南

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![LINUX DO 社区友链](https://img.shields.io/badge/Community-LINUX%20DO-1e293b)](https://linux.do/)
[![Tibo重置与实时比价](https://img.shields.io/badge/在线工具-8页中文Codex工具站-f59e0b)](https://betterzhu6-glitch.github.io/codex-cli-setup-and-billing-guide-zh/tibo-reset/)
[![Codex 怎么充值](https://img.shields.io/badge/Codex%20%E6%80%8E%E4%B9%88%E5%85%85%E5%80%BC-2027%20%E5%AE%8C%E6%95%B4%E6%95%99%E7%A8%8B-2563eb)](https://gptwelfare.com/guides/codex-recharge/?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=top-badge)
[![GPT 怎么充值](https://img.shields.io/badge/GPT%20%E6%80%8E%E4%B9%88%E5%85%85%E5%80%BC-Plus%20%E9%81%BF%E5%9D%91%E6%8C%87%E5%8D%97-10b981)](https://gptwelfare.com/guides/gpt-recharge/?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=top-badge-gpt)

面向中文开发者的 **2027 codex怎么充值（Codex充值 / Codex 怎么充值）+ Tibo（`@thsottiaux`）官方重置活动汇总** 一站式工具仓（覆盖 OpenAI Codex 桌面端 / VS Code 插件 / Codex CLI），集成 **🔥 Tibo 官方全局重置与提前预告汇总（含储备重置卡 Banked Reset 规则与 OpenAI 实时状态探测）**、**📡 Codex 实时充值比价与现货查询**、**⏱️ 本地零上传 5h/周额度重置倒计时**、**🧮 96 种套餐计算器（含 WildCard 迁移）** 与 **4 项零密钥自检脚本**（[🧭 访问开源工具总站](https://betterzhu6-glitch.github.io/)）。

> **🚀 在线免费中文 Codex 工具站（GitHub Pages 纯静态 · 8 个独立工具页）**
> - **⚡ [工具站总览 (`/`)](https://betterzhu6-glitch.github.io/codex-cli-setup-and-billing-guide-zh/)**：汇总 Tibo 重置实时状态、每百点最低单价与 8 大工具入口。
> - **🚨 [Tibo（`@thsottiaux`）官方重置追踪 (`/tibo-reset/`)](https://betterzhu6-glitch.github.io/codex-cli-setup-and-billing-guide-zh/tibo-reset/)**：区分「官方确认 / 社区实测 / 统计预测」，定时预告过期自动撤下，含静态 SSR 预渲染快照（Data from [GPT Resets](https://gpt-resets.com/) · CC BY 4.0）。
> - **💰 [全 6 档 Codex 点数比价 & 最低组合计算器 (`/codex-recharge/`)](https://betterzhu6-glitch.github.io/codex-cli-setup-and-billing-guide-zh/codex-recharge/)**：每 60 秒真实自动刷新 250–25,000 全 6 档点数与 23 款规格，自动排除售罄、识别单价倒挂，数据超过 15 分钟自动取消绿色现货标。
> - **⏱️ [个人 5h / 7 天周额度重置查询 (`/quota-checker/`)](https://betterzhu6-glitch.github.io/codex-cli-setup-and-billing-guide-zh/quota-checker/)**：严格本地零上传，配合 `v1.4.0` 自检脚本通过 RFC 3986 URL `#hash` 片段一键带入并加载后立即擦除地址栏。
> - **🧮 [点数消耗估算 & 历史价格 (`/credits-calculator/`)](https://betterzhu6-glitch.github.io/codex-cli-setup-and-billing-guide-zh/credits-calculator/)** ｜ **⚖️ [Plus vs Pro 盈亏对比 (`/plus-vs-pro/`)](https://betterzhu6-glitch.github.io/codex-cli-setup-and-billing-guide-zh/plus-vs-pro/)** ｜ **📊 [API 费用计算 (`/api-cost/`)](https://betterzhu6-glitch.github.io/codex-cli-setup-and-billing-guide-zh/api-cost/)** ｜ **🛠️ [报错交互排障树 (`/troubleshooting/`)](https://betterzhu6-glitch.github.io/codex-cli-setup-and-billing-guide-zh/troubleshooting/)**。

> **60 秒速查（2027 codex怎么充值 / GPT 怎么充值？）**
> 1. **日常写代码 + 聊天最稳路线**：开通 **ChatGPT Plus（官方 $20/月）** 后直接用账号登录 Codex；有苹果设备可走「独立美区 Apple ID + 免税州 + 正规苹果礼品卡内购」，无海外卡可核对免密码本人账号直充（参考 **¥119/月起** → [核对 Plus 本人直充现货](https://goodshopit.online/products/goodshop-gpt-plus-direct?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=tldr-gpt-plus)），完整图解见 [Codex 怎么充值（2027 完整教程）](https://gptwelfare.com/guides/codex-recharge/?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=tldr-codex-recharge) 与 [GPT 怎么充值（2027 国内 ChatGPT Plus 避坑）](https://gptwelfare.com/guides/gpt-recharge/?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=tldr-gpt-recharge)。
> 2. **Plus 周期配额触顶补充**：已有 Plus/Pro 用完额度，可按需加购 **Codex Credits 点数**（[250 点](https://goodshopit.online/products/goodshop-gpt-credit250-direct?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=tldr-c250) / [1000 点](https://goodshopit.online/products/goodshop-gpt-credit1000-direct?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=tldr-c1000)，仅限账号登录态，不转入 API 余额；或用 [全 6 档实时比价器](https://betterzhu6-glitch.github.io/codex-cli-setup-and-billing-guide-zh/codex-recharge/) 算每百点最低单价）。
> 3. **轻度尝鲜 / 跳过客户端验证 / 跑脚本冲刺**：单独给 `platform.openai.com` 预付费余额（$5 起）或核对兼容 API 额度包（[10M 短期包](https://goodshopit.online/products/goodshop-prodseller-codex10m?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=tldr-api10m)）；如卡 `add-phone` 手机验证，可看 [Codex 单次接码·渠道2](https://goodshopit.online/products/codex-phone-once-channel-2?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=tldr-sms-ch2)；**注意 API 与 Plus 订阅完全不互通**。
>
> **English TL;DR:** Open-source 8-page static utility hub ([GitHub Pages](https://betterzhu6-glitch.github.io/codex-cli-setup-and-billing-guide-zh/)), local zero-upload 5h/7d quota reset checker (`/quota-checker/`), Tibo reset tracker (`/tibo-reset/`), 6-tier credits price comparator (`/codex-recharge/`), and zero-secret environment diagnostic scripts (`v1.4.0`, `scripts/check-codex-env.sh` & `scripts/check-codex-env.ps1`) for **OpenAI Codex CLI / App** billing conflicts (`insufficient_quota` caused by leftover `OPENAI_API_KEY` when signed in with ChatGPT Plus/Pro) and `auth.openai.com/add-phone` SMS verification checks.

## 目录
- [1. 一键诊断脚本（不打印明文 Key）](#1-一键诊断脚本不打印明文-key)
- [2. 2026 Codex 充值方案与参考价速查](#2-2026-codex-充值方案与参考价速查)
- [3. 高频报错速查（insufficient_quota / add-phone / 绑卡拒付）](#3-高频报错速查insufficient_quota--add-phone--绑卡拒付)
- [4. 官方免费与开源福利入口](#4-官方免费与开源福利入口)
- [5. 延伸阅读、社区实录与现货核对](#5-延伸阅读社区实录与现货核对)
- [6. 专题文档：国内 GPT 怎么充值](docs/chatgpt-recharge-guide.md)
- [7. 更新日志（Changelog）](#7-更新日志changelog)

## 1. 一键诊断脚本（不打印明文 Key · 新增 5h/周额度重置自查）

已开通 ChatGPT Plus 却在终端报 `insufficient_quota`，或者想知道当前 **5 小时窗口 / 7 天周配额** 还有多久重置？运行仓库内 `v1.4.0` 零密钥自检脚本，一次性排查残留环境变量、`~/.codex/config.toml`、OpenAI 端点连通性，并只读解析本地 `~/.codex/sessions` 中的 `rate_limits` 重置时间（经 RFC 3986 URL `#hash` 本地传参至 `/quota-checker/`，不向任何服务器上传密钥或余额）：

```bash
# macOS / Linux / WSL2（支持 --redact 脱敏模式与 --no-pause 自动化模式）
bash scripts/check-codex-env.sh
```

```powershell
# Windows PowerShell（支持 -Redact 脱敏模式与 -NoPause 自动化模式，运行结束自动保持界面不闪退）
powershell -ExecutionPolicy Bypass -File scripts/check-codex-env.ps1
```

> 也可以直接前往右侧 **[Releases](https://github.com/betterzhu6-glitch/codex-cli-setup-and-billing-guide-zh/releases)** 下载独立脚本文件（无需安装 Git）。Windows 下载 `check-codex-env.ps1` 后右键选择 **「使用 PowerShell 运行」**，自检完毕会自动保持界面并提供快捷跳转菜单。

![Codex CLI 环境变量冲突与计费自检脱敏运行效果（-Redact）](assets/demo-terminal-redacted.svg)

## 2. 2026-12 Codex 充值方案、统一 Token 共享池与全档位速查

> 不确定怎么组合最划算？使用 **[全 6 档 Codex 点数比价与拆单省钱工具 (`/codex-recharge/`)](https://betterzhu6-glitch.github.io/codex-cli-setup-and-billing-guide-zh/codex-recharge/)** 30 秒算出每百点最低单价（如 `2,500 点` 拆买 `2×1,000 + 500` 省 ¥7、`25,000 点` 拆买 `5×5,000` 省 ¥55），或用 **[Plus vs Pro 100/200/500 盈亏滑块 (`/plus-vs-pro/`)](https://betterzhu6-glitch.github.io/codex-cli-setup-and-billing-guide-zh/plus-vs-pro/)** 测算临界点。下方第三方参考价核验于 **2026-12-27**，**实时价格与库存均以实际商品页为准**。

### 2.1 2026 年 12 月最新官方机制（合池前后的核心差异）
- **统一 Token 共享池（Shared Usage Limits）**：2026 年 12 月起，OpenAI 将 **ChatGPT 与 Codex 额度正式合池**，Plus / Pro（100 / 200 / 500）/ Business 统一按实际 **Token 消耗**（取决于模型、推理强度、上下文长度与任务复杂度）扣减，不再沿用旧版粗放消息条数限制。
- **Instant 即时聊天不消耗共享池**：在防滥用范围内，日常 Instant 基础文字对话不限次数、不扣共享 Token 池；只有开启高推理、高级模型、生图、语音或运行 Codex 任务时才会扣减池内额度。
- **Plus vs Pro 100 / Pro 200 / Pro 500 限流窗口差异**：
  - **Go（官方 `$8/月`）**：按月轻量额度，适合桌面端入门简单代码；
  - **Plus（官方 `$20/月`）**：受 **5 小时滚动窗口 + 每周上限** 双重限制；
  - **Pro 100（官方 `$100/月`，商店常见对应 Pro 5x 档）**：**仅每周上限（无 5 小时打断）**，不含 Ultrafast 极速模式；
  - **Pro 200（官方 `$200/月`，商店常见对应 Pro 20x 档）**：更高每周共享池（无 5h 限制）+ 支持指定模型（如 `GPT-6.2 Sol Work`）**Ultrafast 极速模式**；
  - **Pro 500（官方 `$500/月`，商店常见对应 Pro 50x 档）**：最高每周共享池（无 5h 限制）+ 多模型 **Ultrafast 极速模式**。
  - *(注：符合条件的 Pro 100 / 200 / 500 用户还可另行领取对应面额 `$100 / $200 / $500` 的月度 API 开发者权益，仍与 ChatGPT/Codex 互动共享池隔离；给 Pro 100/200 补点数可延长用量，但不会解锁更高档专属 Ultrafast。)*

| 充值方案 / 使用方式 | 限流窗口与消耗来源 | 官方价 / 12-27 核验参考 | 适用场景 | 实时核对 / 教程 |
| :--- | :--- | :--- | :--- | :--- |
| **ChatGPT Plus 订阅**（账号登录） | 5h 滚动 + 周共享池（网页 + Codex App/IDE/CLI） | 官方 `$20/月`（美区苹果内购 `$19.99`）<br/>免密码本人直充参考 **¥119/月起** | 日常主力开发 + 网页聊天（性价比最高） | [图文教程](https://gptwelfare.com/guides/codex-recharge/?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=table-codex-guide) ｜ [核对现货](https://goodshopit.online/products/goodshop-gpt-plus-direct?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=table-gpt-plus) |
| **Codex 点数加购**（全 6 档 Credits） | 已有 Plus/Pro 账号登录态补充用量（不转 API） | 250 点 **¥73** · 500 点 **¥142** · 1,000 点 **¥275**<br/>5,000 点 **¥1,349**（最低 ¥26.98/百点；2,500/25,000 建议拆单） | 周期内偶发触顶应急补量 | [全6档比价器](https://betterzhu6-glitch.github.io/codex-cli-setup-and-billing-guide-zh/codex-recharge/) ｜ [1000点现货](https://goodshopit.online/products/goodshop-gpt-credit1000-direct?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=table-c1000) |
| **ChatGPT Pro 100 / 200 / 500**（5x / 20x / 50x） | **仅每周共享池（无 5h 限制）**；Pro 200/500 含 Ultrafast | 官方 `$100 / $200 / $500/月`<br/>本人直充参考 Pro 5x **¥702 起**（智利区 ¥649 起）· 20x **¥1,119** | 全天候多 Agent 并发、不想被 5h 打断 | [盈亏对比](https://betterzhu6-glitch.github.io/codex-cli-setup-and-billing-guide-zh/plus-vs-pro/) ｜ [Pro 5x 现货](https://goodshopit.online/products/goodshop-gpt-pro-5x-direct?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=table-pro5x) |
| **API 预付费 / 兼容额度包** | `OPENAI_API_KEY` + Base URL（与订阅隔离） | 官方 `$5` 起按量<br/>10M 参考 **¥8.9 / ¥11.9** · 50M 参考 **¥21.9** | 轻度尝鲜、脚本 CI、跳过客户端验证 | [API 估算器](https://betterzhu6-glitch.github.io/codex-cli-setup-and-billing-guide-zh/api-cost/) ｜ [10M 现货](https://goodshopit.online/products/goodshop-prodseller-codex10m?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=table-api10m) |
| **过 `add-phone` 短信验证** | 首次登录 Codex 手机安全校验 | 单次接码参考 **¥3**<br/>30 天保号（2 条）参考 **¥9.9** | 首次验证 / 30 天内换机复验 | [单次接码](https://goodshopit.online/products/codex-phone-once-channel-2?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=table-sms-once) ｜ [30 天保号](https://goodshopit.online/products/goodshop-openai-pingme-30d?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=table-sms-30d) |

### 2.2 实测踩坑复盘：3 条国内付款路径与触限省钱经验
1. **触限前先做 3 个零成本动作**：① 运行上方 `v1.4.0` 自检脚本确认不是残留 `OPENAI_API_KEY` 假报警；② 用 [`/quota-checker/`](https://betterzhu6-glitch.github.io/codex-cli-setup-and-billing-guide-zh/quota-checker/) 本地读取 `~/.codex/sessions` 看 5h/7d 还有多久刷新；③ 看 [`/tibo-reset/`](https://betterzhu6-glitch.github.io/codex-cli-setup-and-billing-guide-zh/tibo-reset/) 核对近期有无官方重置或账号内储备重置卡（Banked Reset，`<80%` 可手动用、`≤10%` 自动触发、`30 天` 过期）。
2. **国内 3 条付款路线实测结论**：有苹果设备优先「美区独立 Apple ID（俄勒冈/特拉华免税州）+ 正规苹果礼品卡内购」，切记**只切 App Store 不切 iCloud**；有境外实体卡直付时连拒 2 次务必冷却 24 小时；无苹果设备且原 WildCard 停服的，先在官网 Billing 关掉失效虚拟卡自动续费，再在到期后选不交密码的本人账号直充或按量 API 过渡。
3. **点数加购务必算每百点单价**：大面额不一定最便宜，例如 `2,500 点` 与 `25,000 点` 在当前公开标价下存在单价倒挂，按需拆成 `1,000 点` / `5,000 点` 组合反而更省；每月额外补点长期超过约 `2,250 点` 时，再考虑直接切 Pro 100 / 5x 档。

## 3. 高频报错速查（insufficient_quota / add-phone / 绑卡拒付）

### Q1: 已开通 ChatGPT Plus，但 Codex CLI 提示 `insufficient_quota`
检查当前终端是否残留旧的 `OPENAI_API_KEY`（可直接运行上方脚本，或手动核对）：

```bash
# macOS / Linux
env | grep -i OPENAI

# Windows PowerShell
Get-ChildItem Env:OPENAI*
```

移除冲突环境变量后重新使用 ChatGPT 账号登录，同时核对 `~/.codex/config.toml` 中是否配置了第三方 `base_url` / `env_key`。

### Q2: 首次登录卡在 `auth.openai.com/add-phone`
- 确保浏览器 OAuth 回调页与客户端处于同一稳定网络节点（避免 IPv6 双栈泄漏）。
- 避免使用公开免费接码站与常规 VoIP 虚拟号段（如 Google Voice）。
- 输入号码前先选好国家区号，勿重复输入国家码，通道选择 SMS。
- 验证通过后建议立即开启本地 TOTP 2FA 验证器；需要 OAuth / IPv6 / 1455 端口深度排障可使用配套开源工具 [codex-login-troubleshooter](https://github.com/betterzhu6-glitch/codex-login-troubleshooter)。

### Q3: 官网绑卡提示 `Your card was declined` 或 WildCard 虚拟卡停服怎么续费？
- **先止损防风控**：国内双币卡或失效虚拟卡常被 Stripe BIN 规则拦截，**连拒 2 次立即停手冷却 24 小时**；原 WildCard 订阅用户先在 `chatgpt.com` 设置 → Billing 取消原卡自动续费，避免重复扣款失败触发风控。
- **平滑替代路线（无需再折腾高风控虚拟卡）**：有苹果设备优先走「独立美区 Apple ID（俄勒冈/特拉华免税州）+ 正规苹果礼品卡内购」；无苹果设备可在当前周期到期后核对免密码本人账号直充（参考 **¥119/月起**，实时价格与库存以商品页为准），详见 [Stripe 拒付排查指南](https://gptwelfare.com/guides/chatgpt-card-declined/?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=faq-card-declined) 与 [全 6 档比价与套餐选型工具 (`/codex-recharge/`)](https://betterzhu6-glitch.github.io/codex-cli-setup-and-billing-guide-zh/codex-recharge/)。

## 4. 官方免费与开源福利入口
- OpenAI Codex 官方文档与 CLI 仓库：https://github.com/openai/codex
- OpenAI Codex for Open Source（活跃开源项目维护者申请）：https://developers.openai.com/community/codex-for-oss

## 5. 延伸阅读、社区实录与现货核对
- **在线交互工具**：[2026 Codex 费用与套餐计算器 & 完整排坑页（GitHub Pages）](https://betterzhu6-glitch.github.io/codex-cli-setup-and-billing-guide-zh/)
- **本仓库长文专题**：[GPT 怎么充值？2026 国内 ChatGPT Plus / Pro 与 API 充值完整指南](docs/chatgpt-recharge-guide.md)
- **AI 福利站免费教程**：
  - [Codex 怎么充值（2026 完整教程）：Plus/Pro 订阅、点数加购与 API 实测对照](https://gptwelfare.com/guides/codex-recharge/?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=footer-codex-recharge)
  - [Codex 额度多久重置？5h/7d 窗口、Tibo 公告、储备重置卡与 6 档点数省钱指南](https://gptwelfare.com/guides/codex-quota-reset/?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=footer-codex-quota-reset)
  - [GPT 怎么充值（2026 国内 ChatGPT Plus 充值避坑与苹果礼品卡教程）](https://gptwelfare.com/guides/gpt-recharge/?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=footer-gpt-recharge)
  - [美区 Apple ID 免税州苹果礼品卡内购全步骤](https://gptwelfare.com/guides/chatgpt-apple-gift-card/?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=footer-apple-gift) ｜ [Plus vs Pro vs API 费用对比](https://gptwelfare.com/guides/chatgpt-plus-vs-pro-vs-api/?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=footer-plus-vs-api)
  - [Codex 免费福利申请与手机短信接码避坑指南](https://gptwelfare.com/guides/codex-welfare-sms-guide/?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=footer-codex-sms)
- **同系列开源排错仓库**：[Codex 登录与手机验证 7 项深度诊断工具（codex-login-troubleshooter）](https://github.com/betterzhu6-glitch/codex-login-troubleshooter) ｜ [三大 AI CLI 一键体检工具（ai-cli-env-doctor）](https://github.com/betterzhu6-glitch/ai-cli-env-doctor) ｜ [Gemini 指南（gemini-pro-jp-student-guide）](https://github.com/betterzhu6-glitch/gemini-pro-jp-student-guide)
- **商城实操文档与实时现货核对**：[Codex 入门教程](https://goodshopit.online/blog/codex-getting-started?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=footer-codex-started) ｜ [Codex 点数与 Plus/Pro 区别](https://goodshopit.online/blog/plans-and-codex-credits?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=footer-codex-credits) ｜ [GPT 充值方式说明](https://goodshopit.online/blog/gpt-recharge-options?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=footer-gpt-options) ｜ [GPT & Codex 实时价格与现货分类核对](https://goodshopit.online/categories/gpt-recharge?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=footer-shop-cat)

### 社区图文专栏与排坑实录（知乎 / 腾讯云 / CSDN / 掘金）
- **知乎专栏**：[2026 国内 GPT 怎么充值不踩坑？美区苹果礼品卡内购全步骤 + 4 条防封红线](https://zhuanlan.zhihu.com/p/2119950981580571862) ｜ [ChatGPT Plus、Codex 点数与 API 计费边界拆解](https://zhuanlan.zhihu.com/p/2117437100450752411) ｜ [Codex / GPT 充值高频实测问答](https://www.zhihu.com/question/2031458671385911868/answer/2118003820424848695)
- **腾讯云开发者社区**：[2026 国内 GPT 怎么充值与 OpenAI 结算架构排查](https://cloud.tencent.com/developer/article/2821724) ｜ [Codex CLI 计费与登录排坑实录](https://cloud.tencent.com/developer/article/2815527) ｜ [Codex 手机验证 add-phone 排查清单](https://cloud.tencent.com/developer/article/2815782)
- **CSDN 博客**：[三大 AI 编程 CLI（Codex / Claude Code / Gemini CLI）401/403/429 排错全指南](https://blog.csdn.net/qq_60901210/article/details/173005885) ｜ [Codex CLI 环境变量冲突与登录排坑](https://blog.csdn.net/qq_60901210/article/details/172894553)
- **稀土掘金**：[OpenAI Codex CLI 429/1455/配置冲突排查实测](https://juejin.cn/post/7723080415805112339) ｜ [Codex CLI 计费与 ChatGPT Plus 实测排坑](https://juejin.cn/post/7720539940791320614)

## 社区致谢与友链

- **[LINUX DO](https://linux.do/)**：真诚、友善、团结、专业的开发者与技术交流社区，感谢社区与佬友们的支持与建议。

## 7. 更新日志（Changelog）
- **2026-12-26 (`v2.1.0` · P1 全套上线)**：完成 **8 页完整版中文 Codex 免费工具站**，新增 `/credits-calculator/`（月度点数消耗估算 + GitHub Actions 自动记录的真实历史价格 `docs/price-history.json`）、`/plus-vs-pro/`（Plus 与 Pro 5x/20x/50x 盈亏平衡滑块）、`/api-cost/`（Token + Prompt Caching 费用计算与短期包对比）与 `/troubleshooting/`（7 大高频报错 Win/macOS 交互排障树）；同步升级 4 个关联 GitHub 仓库 README 入口与福利站 `/admin` 跨站原始来源全链路报表。
- **2026-12-26 (`v2.0.0` / 脚本 `v1.4.0`)**：**升级为 4 页独立中文 Codex 免费工具站 + 全部 5 项 P0 底层修复落地**：
  1. **拆分为 4 个独立专页**：`/`（工具总览）、`/tibo-reset/`（带静态 SSR 预渲染、官方/实测/预测三层分级与过期自动撤下）、`/codex-recharge/`（全 6 档点数每百点单价 + 动态规划最低组合/预算计算器 + 「等待免费恢复」选项）、`/quota-checker/`（严格纯本地 5h/7d 倒计时）；
  2. **真正每 60 秒自动刷新 + 数据过期去绿标**：前端真实 60s 定时拉取（切后台暂停），离线或超过 15 分钟自动取消绿色现货标；
  3. **覆盖全 6 档点数与 23 款规格**：`codex-prices.json` 升级至 `schemaVersion: 2`，自动识别 `2,500 点` / `25,000 点` 单价倒挂并给出更省钱在售组合；
  4. **严格零上传隐私修复（脚本 `v1.4.0`）**：`check-codex-env.ps1` / `.sh` 改用 RFC 3986 URL `#hash` 片段向 `/quota-checker/` 传参（不发往任何服务器），默认不再把 Credits 余额写入 URL，网页加载后自动 `history.replaceState` 擦除地址栏；
  5. **跨站归因闭环**：`gptwelfare.com` 透传 `orig_src` / `orig_camp` 至 `goodshopit.online` `_pulse`，完整保留 GitHub 仓库 → 福利站 → 商城原始归因链路。
- **2026-12-26 (`v1.5.0`)**：**Tibo 重置全自动采集 + 顶部自动置顶倒计时上线**！新增零依赖采集脚本 [`scripts/sync_tibo_resets.py`](scripts/sync_tibo_resets.py) 与每 30 分钟自动巡检的 [`.github/workflows/sync-tibo-resets.yml`](.github/workflows/sync-tibo-resets.yml)（支持自动提交、触发 Pages 重建、IndexNow 推送及 `[Tibo重置预告]` Issue 手动置顶覆写）；GitHub Pages 新增全局顶部悬浮自动置顶条（`#tibo-top-pin`）与前端 0 延迟直连校对（Data from [GPT Resets](https://gpt-resets.com/) · CC BY 4.0），自动抓取 16 条带 X 原帖链接的官方重置时间线与中文科技资讯。
- **2026-12-26 (`v1.4.0`)**：GitHub Pages 置顶上线 **「🔥 Tibo（`@thsottiaux`）Codex 官方重置活动与提前预告实时汇总」**（独立结构化 [`docs/tibo-resets.json`](docs/tibo-resets.json) 数据源、2026 历史重置时间线、OpenAI 官方 `status.openai.com` 实时波动探测、储备重置卡 Banked Reset 兑换规则与 Issue 爆料入口），并修复点击「清空倒计时」时重置时间副标题未同步清空的小问题。
- **2026-12-26 (`v1.3.0`)**：GitHub Pages 升级为 **「Codex 实时充值比价/现货查询 + 5h/周额度实时重置倒计时 + 96 种套餐交互计算器（含 WildCard 迁移）」** 三合一工作台；`check-codex-env.ps1` / `.sh` 新增 `[4/4]` 本地 `~/.codex/sessions` `rate_limits` 额度重置自查与一键带参跳转浏览器倒计时。
- **2026-12-26 (`v1.2.0`)**：GitHub Pages 上线零依赖 **「2026 Codex 费用与套餐交互计算器」**；同步 2026-12-26 实时核验参考价（补齐 MiraiAPI 10M 参考 ¥8.9、更新 30 天保号参考 ¥9.9）；自检脚本快捷菜单新增费用计算器直达入口并同步 7 项登录诊断工具链接。
- **2026-12-19 (`v1.1.0`)**：发布防闪退中文交互式自检脚本（Windows / macOS / Linux / WSL2）与独立 Release 附件，新增脱敏录屏模式（`-Redact` / `--redact`）及国内 GPT 充值专题文档。

---
> 如果本仓库的自检脚本或 Codex 费用计算器帮你避开了 `insufficient_quota` 或重复扣费坑，欢迎点击右上角 **⭐ Star** 收藏备用；遇到新的 CLI 计费报错也欢迎提 Issue（提交前请先使用 `--redact` 脱敏，切勿贴出明文 Key 或 Session）。
