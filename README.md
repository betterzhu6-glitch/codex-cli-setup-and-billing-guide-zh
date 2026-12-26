# 2026 Codex 怎么充值？GPT 怎么充值 / ChatGPT Plus 订阅、点数与 API 计费排坑指南

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![在线文档页](https://img.shields.io/badge/GitHub%20Pages-%E5%9C%A8%E7%BA%BF%E5%85%85%E5%80%BC%E6%8C%87%E5%8D%97-6366f1)](https://betterzhu6-glitch.github.io/codex-cli-setup-and-billing-guide-zh/)
[![Codex 怎么充值](https://img.shields.io/badge/Codex%20%E6%80%8E%E4%B9%88%E5%85%85%E5%80%BC-2026%20%E5%AE%8C%E6%95%B4%E6%95%99%E7%A8%8B-2563eb)](https://gptwelfare.com/guides/codex-recharge/?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=top-badge)
[![GPT 怎么充值](https://img.shields.io/badge/GPT%20%E6%80%8E%E4%B9%88%E5%85%85%E5%80%BC-Plus%20%E9%81%BF%E5%9D%91%E6%8C%87%E5%8D%97-10b981)](https://gptwelfare.com/guides/gpt-recharge/?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=top-badge-gpt)

面向中文开发者的 **2026 Codex 怎么充值 / GPT 怎么充值** 实操对照与轻量自检脚本（覆盖 OpenAI Codex 桌面端 / VS Code 插件 / Codex CLI），重点解决首次登录 `auth.openai.com/add-phone` 手机验证、开通 Plus 后仍报 `insufficient_quota`（`OPENAI_API_KEY` 冲突）、以及 ChatGPT Plus / Pro 订阅、Codex 点数加购与 API 额度选型问题。

> **60 秒速查（2026 Codex / GPT 怎么充值？）**
> 1. **日常写代码 + 聊天最稳路线**：开通 **ChatGPT Plus（$20/月）** 后直接用账号登录 Codex；国内无外币卡可优先走「美区 Apple ID + 免税州 + 正规苹果礼品卡内购」，完整图解见 [Codex 怎么充值（2026 完整教程）](https://gptwelfare.com/guides/codex-recharge/?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=tldr-codex-recharge) 与 [GPT 怎么充值（2026 国内 ChatGPT Plus 避坑）](https://gptwelfare.com/guides/gpt-recharge/?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=tldr-gpt-recharge)。
> 2. **配额触顶补充**：已有 Plus/Pro 周期内用完额度，可按需加购 **Codex Credits 点数**（仅限账号登录态，不转入 API 余额）。
> 3. **跳过客户端验证 / 跑脚本冲刺**：单独给 `platform.openai.com` 预付费余额（$5 起）或配置兼容 API Key；**注意与 Plus 订阅完全不互通**。
>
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
- [Codex 怎么充值（2026 完整教程）：Plus/Pro 订阅、点数加购与 API 实测对照](https://gptwelfare.com/guides/codex-recharge/?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=footer-codex-recharge)（AI 福利站）
- [GPT 怎么充值（2026 国内 ChatGPT Plus 充值避坑与苹果礼品卡教程）](https://gptwelfare.com/guides/gpt-recharge/?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=footer-gpt-recharge)（AI 福利站）
- [Codex 免费福利申请与手机短信接码避坑指南](https://gptwelfare.com/guides/codex-welfare-sms-guide/?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=footer-codex-sms)（AI 福利站）
- [Codex 登录与手机验证 7 项深度诊断工具（OAuth / IPv6 / ASN / HLR 排查）](https://github.com/betterzhu6-glitch/codex-login-troubleshooter) ｜ [三大 AI CLI 一键体检工具（ai-cli-env-doctor）](https://github.com/betterzhu6-glitch/ai-cli-env-doctor)
- [Codex 入门教程：安装登录、首个项目与用量检查](https://goodshopit.online/blog/codex-getting-started?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=footer-codex-started) ｜ [Codex 点数与 Plus/Pro 区别](https://goodshopit.online/blog/plans-and-codex-credits?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=footer-codex-credits)
- [GPT 充值方式与商品区别说明](https://goodshopit.online/blog/gpt-recharge-options?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=footer-gpt-options) ｜ [GPT & Codex 实时价格与现货分类核对](https://goodshopit.online/categories/gpt-recharge?utm_source=github&utm_medium=readme&utm_campaign=codex-cli-guide&utm_content=footer-shop-cat)

### 社区图文专栏与排坑实录（知乎 / 腾讯云 / CSDN / 掘金）
- **知乎专栏**：[2026 国内 GPT 怎么充值不踩坑？美区苹果礼品卡内购全步骤 + 4 条防封红线](https://zhuanlan.zhihu.com/p/2119950981580571862) ｜ [ChatGPT Plus、Codex 点数与 API 计费边界拆解](https://zhuanlan.zhihu.com/p/2117437100450752411) ｜ [Codex / GPT 充值高频实测问答](https://www.zhihu.com/question/2031458671385911868/answer/2118003820424848695)
- **腾讯云开发者社区**：[2026 国内 GPT 怎么充值与 OpenAI 结算架构排查](https://cloud.tencent.com/developer/article/2821724) ｜ [Codex CLI 计费与登录排坑实录](https://cloud.tencent.com/developer/article/2815527) ｜ [Codex 手机验证 add-phone 排查清单](https://cloud.tencent.com/developer/article/2815782)
- **CSDN 博客**：[三大 AI 编程 CLI（Codex / Claude Code / Gemini CLI）401/403/429 排错全指南](https://blog.csdn.net/qq_60901210/article/details/173005885) ｜ [Codex CLI 环境变量冲突与登录排坑](https://blog.csdn.net/qq_60901210/article/details/172894553)
- **稀土掘金**：[OpenAI Codex CLI 429/1455/配置冲突排查实测](https://juejin.cn/post/7723080415805112339) ｜ [Codex CLI 计费与 ChatGPT Plus 实测排坑](https://juejin.cn/post/7720539940791320614)
