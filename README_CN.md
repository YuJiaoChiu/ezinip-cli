<div align="center">

<a href="https://ezinip.com">
  <img src="https://ezinip.com/og-image.jpg" alt="EZinIP — AI IP 纯净度与防封环境检测台" width="840" />
</a>

# EZinIP CLI · AI IP 纯净度与防封环境检测台

**看穿每一层网络伪装 —— 面向 Claude、Claude Code、ChatGPT、Gemini 与 Cursor 的免费免登录 IP 纯净度、6 源风控矩阵、12 源 DNSBL 与泄露检测工具。**

[English](./README.md) | 简体中文

[![中文首页](https://img.shields.io/badge/%E5%AE%98%E7%BD%91-ezinip.com-0f172a?style=flat-square)](https://ezinip.com)
[![English](https://img.shields.io/badge/English-ezinip.com%2Fen-334155?style=flat-square)](https://ezinip.com/en)
[![llms.txt](https://img.shields.io/badge/GEO-llms.txt-10b981?style=flat-square)](https://ezinip.com/llms.txt)
[![License: MIT](https://img.shields.io/badge/License-MIT-64748b?style=flat-square)](./LICENSE)

[![EZinIP Live Badge](https://ezinip.com/badge.svg?ip=1.1.1.1&label=Demo%201.1.1.1)](https://ezinip.com/ip/1.1.1.1)

</div>

---

## 一键终端检测（CLI）

两个客户端脚本源码已完整开源在本仓库（[`check.sh`](./check.sh) 与 [`check.ps1`](./check.ps1)），与官网 `ezinip.com` 托管版本**逐字节一致**。你可以先审查代码，再通过官网、GitHub Raw 或本地下载运行。

### Linux / macOS（Bash）
```bash
# 方式 1：通过官网一键运行
curl -sL https://ezinip.com/check.sh | bash

# 方式 2：直接通过本 GitHub 仓库运行
curl -sL https://raw.githubusercontent.com/YuJiaoChiu/ezinip-cli/main/check.sh | bash

# 方式 3：先下载审查再执行
git clone https://github.com/YuJiaoChiu/ezinip-cli.git
cd ezinip-cli && less check.sh && bash ./check.sh
```

### Windows（兼容 PowerShell 5.1 与 7+）
```powershell
# 方式 1：通过官网一键运行
irm https://ezinip.com/check.ps1 | iex

# 方式 2：直接通过本 GitHub 仓库运行
irm https://raw.githubusercontent.com/YuJiaoChiu/ezinip-cli/main/check.ps1 | iex
```

### 校验官网与 GitHub 脚本一致性
```bash
diff -u <(curl -sL https://ezinip.com/check.sh) <(curl -sL https://raw.githubusercontent.com/YuJiaoChiu/ezinip-cli/main/check.sh) && echo "完全一致"
```

### 查询指定 IP（彩色 ANSI 终端报告）
```bash
curl -s "https://ezinip.com/api/cli?ip=1.1.1.1"
```

### 轻量纯文本 / JSON 接口
```bash
# 4 行极简纯文本输出
curl -s "https://ezinip.com/api/geo"

# JSON 输出（适合自动化脚本与监控）
curl -s "https://ezinip.com/api/geo?ip=1.1.1.1&format=json"
```

---

## 核心检测能力

- **6 源风控库并行对照**：`ipapi.is`、`AbuseIPDB`、`proxycheck.io`、`IPinfo`、`ipwho.is` 与五大 RIR `RDAP`，扣分项完全透明。
- **原生 IP / 广播 IP 判定**：比对 RIR 注册国（`ARIN`/`RIPE`/`APNIC`/`LACNIC`/`AFRINIC`）与实际 GeoIP 落地国。
- **12 源国际 DNSBL 黑名单**：实时检测 `Spamhaus ZEN`、`SpamCop`、`Barracuda`、`SORBS`、`Abuseat CBL`、`DroneBL` 等 12 个主流黑名单。
- **5 大 AI 平台适配矩阵**：独立评估 `Claude Web`、`Claude Code`（与浏览器指纹解耦 + 高滥用熔断）、`ChatGPT / OpenAI`、`Google Gemini`、`Cursor / AI IDE`。
- **9 项 AI 与流媒体解锁（终端脚本）**：支持 `Claude`、`ChatGPT`、`Gemini`、`Reddit`、`Netflix`、`Disney+`、`YouTube Premium`、`TikTok`、`Amazon Prime` + 本地 **25 端口出站检测**。
- **Claude 14 域防漏审计**：覆盖 7 个官方核心域 + 7 个隐藏第三方域（`Intercom`、`Datadog`、`Stripe`、`Sentry`、`Sift Science`、`FCM`）及 `34.8.0.0/16`。
- **双源 DNS / WebRTC 防泄露（网页端）**：无需 53 端口，600ms 内捕获真实递归解析器与 ECS 泄露，并提供 HTTP / IP / JS 三层透视对比（`/see-through`）。
- **批量验货与自动打码战报**：一次支持检测 **30 个 IP** 并导出 CSV；长图战报默认自动对 IP 与 rDNS 打码。

---

## Claude 14 域远程规则订阅

将 `claude.ai`、`anthropic.com`、7 个第三方隐藏域、`34.8.0.0/16` 与 `ezinip.com` 统一固定到同一条纯净出口节点：

- **Shadowrocket / Surge / Quantumult X（`.list`）**：`https://ezinip.com/rules/claude.list`
- **Clash / Mihomo Rule-Provider（`.yaml`）**：
  ```yaml
  rule-providers:
    claude-ezinip:
      type: http
      behavior: classical
      url: "https://ezinip.com/rules/claude-clash.yaml"
      path: ./ruleset/claude-ezinip.yaml
      interval: 86400
  ```

---

## 动态 SVG 纯净度徽章

可直接嵌入 GitHub README、VPS 测评贴或博客侧栏：

```markdown
[![EZinIP](https://ezinip.com/badge.svg?ip=1.1.1.1&label=Node)](https://ezinip.com/ip/1.1.1.1)
```

---

## 常用页面与实战指南

- 全景体检：https://ezinip.com
- Claude 专项 + 14 域审计：https://ezinip.com/claude
- ChatGPT 防降智检测：https://ezinip.com/gpt
- Gemini 原生 IP 合规：https://ezinip.com/gemini
- 透视眼（三层身份对比）：https://ezinip.com/see-through
- Cloudflare 边缘与 ECH 体检：https://ezinip.com/cloudflare
- 32 站点连通延迟矩阵：https://ezinip.com/connectivity
- 10 大 AI 官方状态大盘：https://ezinip.com/status
- 8 篇防封实战指南与工具横评：https://ezinip.com/guides
- AI / LLM 友好文档：https://ezinip.com/llms.txt · https://ezinip.com/llms-full.txt

---

## 仓库文件与开源范围说明

| 文件 | 说明 |
| --- | --- |
| [`check.sh`](./check.sh) | Linux / macOS Bash 客户端脚本（本地环境变量、9 项解锁、Claude 14 域、25 端口检测，仅调用公开 `/api/cli`） |
| [`check.ps1`](./check.ps1) | Windows PowerShell 客户端脚本（兼容系统自带 PowerShell 5.1 与 7+） |
| [`rules/claude.list`](./rules/claude.list) | Shadowrocket / Surge / Quantumult X 14 域 + `34.8.0.0/16` 分流规则集 |
| [`rules/claude-clash.yaml`](./rules/claude-clash.yaml) | Clash / Mihomo `rule-providers` 规则文件 |
| [`LICENSE`](./LICENSE) | MIT 开源协议 |

> **开源范围说明**：本仓库开源所有在用户本机执行的**客户端检测脚本与公开分流规则**，方便安全审查与离线复用；服务端多库聚合逻辑、限流缓存及上游风控 API Key（`.env`）继续保持私有。

## 隐私声明

- 所有浏览器指纹与环境风险项均在**本地浏览器计算**，绝不上传原始设备指纹。
- 30 天 `/24` 网段共享热度仅统计**不可逆单向脱敏哈希**，不关联个人身份。
- 检测历史仅保存于浏览器 `localStorage`，战报海报默认开启 IP 与 rDNS 自动打码。

## 开源协议

MIT © [EZinIP](https://ezinip.com)
