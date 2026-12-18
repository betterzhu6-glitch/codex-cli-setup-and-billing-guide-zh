# OpenAI Codex 中文上手与计费排坑清单（2026）

面向中文开发者的 OpenAI Codex（桌面端 / VS Code 插件 / Codex CLI）实操核对清单，重点解决首次登录 `add-phone` 验证、Plus 订阅与 API Key 扣费冲突、周期配额触顶选型等高频问题。

## 目录
- [1. 两种计费模式速查](#1-两种计费模式速查)
- [2. 高频报错速查（insufficient_quota / add-phone）](#2-高频报错速查insufficient_quota--add-phone)
- [3. 官方免费与开源福利入口](#3-官方免费与开源福利入口)
- [4. 延伸阅读与完整图文教程](#4-延伸阅读与完整图文教程)

## 1. 两种计费模式速查

| 使用方式 | 实际消耗来源 | 是否受 `OPENAI_API_KEY` 影响 | 适用场景 |
| :--- | :--- | :--- | :--- |
| 账号登录（Sign in with ChatGPT） | ChatGPT Plus / Pro 订阅配额 + 可选 Codex Credits 点数加购 | 若终端残留环境变量，CLI 可能误走 API 计费 | 日常主力开发 + 网页聊天 |
| API Key 接入（官方 / 自定义 Base URL） | OpenAI API 组织预付余额或第三方中转 API 额度包 | 直接由配置的 Key 与 Base URL 决定 | 自动化脚本、短期大流量冲刺、无客户端验证场景 |

## 2. 高频报错速查（insufficient_quota / add-phone）

### Q1: 已开通 ChatGPT Plus，但 Codex CLI 提示 `insufficient_quota`
检查当前终端是否残留旧的 `OPENAI_API_KEY`：

```bash
# macOS / Linux
env | grep -i OPENAI

# Windows PowerShell
Get-ChildItem Env:OPENAI*
```

移除冲突环境变量后重新使用 ChatGPT 账号登录，或在对应 API 平台检查组织余额。

### Q2: 首次登录卡在 `auth.openai.com/add-phone`
- 确保浏览器 OAuth 回调页与客户端处于同一稳定网络节点。
- 避免使用公开免费接码站与常规 VoIP 虚拟号段。
- 输入号码前先选好国家区号，勿重复输入国家码，通道选择 SMS。
- 验证通过后建议立即开启本地 TOTP 2FA 验证器。

## 3. 官方免费与开源福利入口
- OpenAI Codex 官方文档与 CLI 仓库：https://github.com/openai/codex
- OpenAI Codex for Open Source（活跃开源项目维护者申请）：https://developers.openai.com/community/codex-for-oss

## 4. 延伸阅读与完整图文教程
- [Codex 怎么充值？2026 Plus/Pro 订阅、点数加购与 API 完整教程](https://gptwelfare.com/guides/codex-recharge/)（AI 福利站）
- [GPT 怎么充值？ChatGPT Plus 开通与 OpenAI API 排查教程](https://gptwelfare.com/guides/gpt-recharge/)（AI 福利站）
- [Codex 免费福利申请与手机短信接码避坑指南](https://gptwelfare.com/guides/codex-welfare-sms-guide/)（AI 福利站）
- [Codex 入门教程：安装登录、首个项目与用量检查](https://goodshopit.online/blog/codex-getting-started)
- [Codex 点数是什么？与 Plus、Pro 订阅及 API 额度的区别](https://goodshopit.online/blog/plans-and-codex-credits)
