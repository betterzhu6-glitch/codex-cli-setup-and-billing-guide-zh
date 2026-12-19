# OpenAI Codex 中文上手、环境变量诊断与计费排坑清单（2026）

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Guide](https://img.shields.io/badge/Codex%20%E5%85%85%E5%80%BC%E6%8C%87%E5%8D%97-2026-blue)](https://gptwelfare.com/guides/codex-recharge/?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=top-badge)

面向中文开发者的 OpenAI Codex（桌面端 / VS Code 插件 / Codex CLI）实操核对清单与轻量自检脚本，重点解决首次登录 `auth.openai.com/add-phone` 验证、开通 Plus 后仍报 `insufficient_quota`（`OPENAI_API_KEY` 冲突）、以及 Plus 订阅 / Codex 点数加购 / API 额度选型问题。

> **English TL;DR:** Troubleshooting checklist and zero-secret environment diagnostic scripts (`scripts/check-codex-env.sh` & `scripts/check-codex-env.ps1`) for **OpenAI Codex CLI / App** billing conflicts (`insufficient_quota` caused by leftover `OPENAI_API_KEY` when signed in with ChatGPT Plus/Pro), `auth.openai.com/add-phone` SMS verification checks, and comparing ChatGPT Plus/Pro subscriptions vs. Codex Credits vs. API billing.

## 目录
- [1. 一键诊断脚本（不打印明文 Key）](#1-一键诊断脚本不打印明文-key)
- [2. 两种计费模式速查](#2-两种计费模式速查)
- [3. 高频报错速查（insufficient_quota / add-phone）](#3-高频报错速查insufficient_quota--add-phone)
- [4. 官方免费与开源福利入口](#4-官方免费与开源福利入口)
- [5. 延伸阅读与完整图文教程](#5-延伸阅读与完整图文教程)
- [6. 专题文档：国内 GPT 怎么充值](docs/chatgpt-recharge-guide.md)

## 1. 一键诊断脚本（不打印明文 Key）

已开通 ChatGPT Plus 却在终端报 `insufficient_quota`？先运行仓库内自检脚本，排查是否残留 `OPENAI_API_KEY` / `OPENAI_BASE_URL` 导致 CLI 误走 API 计费：

```bash
# macOS / Linux / WSL2（支持 --redact 脱敏模式与 --no-pause 自动化模式）
bash scripts/check-codex-env.sh
```

```powershell
# Windows PowerShell（支持 -Redact 脱敏模式与 -NoPause 自动化模式，运行结束自动保持界面不闪退）
powershell -ExecutionPolicy Bypass -File scripts/check-codex-env.ps1
```

> 也可以直接前往右侧 **[Releases](https://github.com/betterzhu6-glitch/codex-cli-setup-and-billing-guide-zh/releases)** 下载独立脚本文件，无需安装 Git。Windows 下载 `check-codex-env.ps1` 后右键选择 **「使用 PowerShell 运行」**，自检完毕会自动保持界面并提供快捷跳转菜单。

![Codex CLI 环境变量冲突与计费自检脱敏运行效果（-Redact）](assets/demo-terminal-redacted.svg)

## 2. 两种计费模式速查

| 使用方式 | 实际消耗来源 | 是否受 `OPENAI_API_KEY` 影响 | 适用场景 |
| :--- | :--- | :--- | :--- |
| 账号登录（Sign in with ChatGPT） | ChatGPT Plus / Pro 订阅配额 + 可选 Codex Credits 点数加购 | 若终端残留环境变量，CLI 可能误走 API 计费 | 日常主力开发 + 网页聊天 |
| API Key 接入（官方 / 自定义 Base URL） | OpenAI API 组织预付余额或第三方中转 API 额度包 | 直接由配置的 Key 与 Base URL 决定 | 自动化脚本、短期大流量冲刺、无客户端验证场景 |

## 3. 高频报错速查（insufficient_quota / add-phone）

### Q1: 已开通 ChatGPT Plus，但 Codex CLI 提示 `insufficient_quota`
检查当前终端是否残留旧的 `OPENAI_API_KEY`（可直接运行上方脚本，或手动核对）：

```bash
# macOS / Linux
env | grep -i OPENAI

# Windows PowerShell
Get-ChildItem Env:OPENAI*
```

移除冲突环境变量后重新使用 ChatGPT 账号登录，或在对应 API 平台检查组织余额。

### Q2: 首次登录卡在 `auth.openai.com/add-phone`
- 确保浏览器 OAuth 回调页与客户端处于同一稳定网络节点。
- 避免使用公开免费接码站与常规 VoIP 虚拟号段（如 Google Voice）。
- 输入号码前先选好国家区号，勿重复输入国家码，通道选择 SMS。
- 验证通过后建议立即开启本地 TOTP 2FA 验证器。

## 4. 官方免费与开源福利入口
- OpenAI Codex 官方文档与 CLI 仓库：https://github.com/openai/codex
- OpenAI Codex for Open Source（活跃开源项目维护者申请）：https://developers.openai.com/community/codex-for-oss

## 5. 延伸阅读与完整图文教程
- [GPT 怎么充值？2026 国内 ChatGPT Plus / Pro 与 API 充值完整指南（本仓库专题文档）](docs/chatgpt-recharge-guide.md)
- [Codex 登录与手机验证 6 项深度诊断工具（OAuth / IPv6 / ASN / HLR 排查）](https://github.com/betterzhu6-glitch/codex-login-troubleshooter)
- [Codex 怎么充值？2026 Plus/Pro 订阅、点数加购与 API 完整教程](https://gptwelfare.com/guides/codex-recharge/?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=footer-codex-recharge)（AI 福利站）
- [GPT 怎么充值？ChatGPT Plus 开通与 OpenAI API 排查教程](https://gptwelfare.com/guides/gpt-recharge/?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=footer-gpt-recharge)（AI 福利站）
- [Codex 免费福利申请与手机短信接码避坑指南](https://gptwelfare.com/guides/codex-welfare-sms-guide/?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=footer-codex-sms)（AI 福利站）
- [Codex 入门教程：安装登录、首个项目与用量检查](https://goodshopit.online/blog/codex-getting-started?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=footer-codex-started)
- [Codex 点数是什么？与 Plus、Pro 订阅及 API 额度的区别](https://goodshopit.online/blog/plans-and-codex-credits?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=footer-codex-credits)
- [GPT 充值方式与商品区别说明](https://goodshopit.online/blog/gpt-recharge-options?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=footer-gpt-options) ｜ [GPT & Codex 实时价格与现货分类核对](https://goodshopit.online/categories/gpt-recharge?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=footer-shop-cat)
