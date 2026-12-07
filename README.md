<div align="center">

<a href="https://ezinip.com/en">
  <img src="https://ezinip.com/og-image-en.jpg" alt="EZinIP — AI IP Purity & Network Leak Diagnostics" width="840" />
</a>

# EZinIP CLI & AI IP Purity Diagnostics

**See through every layer — Free, zero-login IP purity, 6-DB risk matrix, 12-source DNSBL & network leak checker for Claude, Claude Code, ChatGPT, Gemini & Cursor.**

English | [简体中文](./README_CN.md)

[![Web EN](https://img.shields.io/badge/Web%20(EN)-ezinip.com%2Fen-0f172a?style=flat-square)](https://ezinip.com/en)
[![Web CN](https://img.shields.io/badge/Web%20(%E4%B8%AD%E6%96%87)-ezinip.com-334155?style=flat-square)](https://ezinip.com)
[![llms.txt](https://img.shields.io/badge/GEO-llms.txt-10b981?style=flat-square)](https://ezinip.com/llms.txt)
[![License: MIT](https://img.shields.io/badge/License-MIT-64748b?style=flat-square)](./LICENSE)

[![EZinIP Live Badge](https://ezinip.com/badge.svg?ip=1.1.1.1&label=Demo%201.1.1.1)](https://ezinip.com/en/ip/1.1.1.1)

</div>

---

## Quick Start (One-Line CLI)

### Linux / macOS (Bash)
```bash
curl -sL https://ezinip.com/check.sh | bash
```

### Windows (PowerShell)
```powershell
irm https://ezinip.com/check.ps1 | iex
```

### Inspect a Specific IP (ANSI Colored Report)
```bash
curl -s "https://ezinip.com/api/cli?ip=1.1.1.1"
```

### Lightweight Geo & Purity API (Text / JSON)
```bash
# Compact 4-line text output
curl -s "https://ezinip.com/api/geo"

# JSON output for scripts & monitors
curl -s "https://ezinip.com/api/geo?ip=1.1.1.1&format=json"
```

---

## What EZinIP Checks

| Category | Details |
| --- | --- |
| **6-Database Cross-Check Matrix** | Parallel reputation lookup across `ipapi.is`, `AbuseIPDB`, `proxycheck.io`, `IPinfo`, `ipwho.is`, and RIR `RDAP` (`ARIN` / `RIPE` / `APNIC` / `LACNIC` / `AFRINIC`) |
| **Native vs Broadcast IP** | Cross-verifies RIR RDAP registered country against live GeoIP location to flag BGP broadcast ranges |
| **12-Source Real-Time DNSBL** | `Spamhaus ZEN`, `SpamCop`, `Barracuda`, `SORBS`, `Abuseat CBL`, `DroneBL`, `InterServer RBL`, `S5H All`, `UCEPROTECT L1`, `Passive Spam BL`, `SpamRATS NoPTR`, `NiX Spam` |
| **5-Platform AI Suitability** | Independent scoring for **Claude Web**, **Claude Code CLI** (decoupled from browser fingerprints with high-abuse circuit breaker), **ChatGPT / OpenAI**, **Google Gemini**, and **Cursor / AI IDE** |
| **9-Service Unlock Test (CLI)** | Live probes for `Claude`, `ChatGPT`, `Gemini`, `Reddit`, `Netflix` (Full/Originals), `Disney+`, `YouTube Premium`, `TikTok`, `Amazon Prime` + outbound **Port 25** check |
| **Claude 14-Domain Audit** | Audits 7 official + 7 hidden third-party domains (`Intercom`, `Datadog`, `Stripe`, `Sentry`, `Sift Science`, `FCM`) + `34.8.0.0/16` |
| **Browser Leak & Env Shield (Web)** | Dual-source DNS/ECS leak probe (<600ms, no port 53 required), WebRTC STUN leak check, local browser risk score (target `<=30`), and 3-layer HTTP/IP/JS diff (`/en/see-through`) |
| **Batch Audit & Share Posters** | Check up to **30 IPs** in one batch with CSV export; export auto-masked IP & rDNS verification report posters |

---

## Comparison with Other IP Checkers

| Tool | Web UI + Env Score | Multi-DB Matrix | DNSBL Audit | AI Suitability | One-Line CLI | Batch Check |
| --- | --- | --- | --- | --- | --- | --- |
| **EZinIP (`ezinip.com`)** | Yes (local only, `<=30`) | **6-DB parallel** | **12 real-time zones** | **5 AI + 14-domain audit** | **Bash + PowerShell** | **Up to 30 IPs + CSV** |
| IPQuality (`Check.Place`) | CLI-only | Multi-DB | Summary | ChatGPT unlock | Linux Bash | Single IP |
| `ping0.cc` | Web lookup (no env score) | Proprietary score | Basic flags | None | Simple `/geo` curl | Single IP |
| BrowserLeaks | Deep raw browser probes | None | None | None | None | None |

---

## Claude 14-Domain Split-Tunnel Rule-Sets

Keep `claude.ai`, `anthropic.com`, all 7 hidden third-party domains, `34.8.0.0/16`, and `ezinip.com` pinned to the exact same clean exit node:

- **Shadowrocket / Surge / Quantumult X (`.list`)**:
  ```text
  https://ezinip.com/rules/claude.list
  ```
- **Clash / Mihomo Rule-Provider (`.yaml`)**:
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

## Embeddable Live Purity Badge

Embed a dynamic SVG purity badge for any public IP in your GitHub README, server dashboard, or VPS review post:

```markdown
[![EZinIP](https://ezinip.com/badge.svg?ip=1.1.1.1&label=Node)](https://ezinip.com/en/ip/1.1.1.1)
```

Query parameters:
- `ip` — target IPv4/IPv6 (omit to display viewer's own exit IP)
- `label` — left-side badge text (max 20 chars, default `EZinIP`)

---

## Web Routes & Guides

- **Overview Workbench**: https://ezinip.com/en
- **Claude & 14-Domain Audit**: https://ezinip.com/en/claude
- **ChatGPT & Codex Diagnostics**: https://ezinip.com/en/gpt
- **Gemini & RDAP Native Check**: https://ezinip.com/en/gemini
- **See-Through (3-Layer Diff)**: https://ezinip.com/en/see-through
- **Cloudflare Edge / ECH Trace**: https://ezinip.com/en/cloudflare
- **32-Site Connectivity Matrix**: https://ezinip.com/en/connectivity
- **AI Official Status (10 Vendors)**: https://ezinip.com/en/status
- **8 Practical Guides**: https://ezinip.com/en/guides
- **Machine-Readable Docs (for AI Agents / LLMs)**: https://ezinip.com/llms.txt · https://ezinip.com/llms-full.txt

---

## Privacy

- All browser fingerprint and environment risk checks run **100% locally** inside your browser — raw fingerprints are never uploaded.
- 30-day `/24` subnet crowd heat records **irreversible one-way anonymous hashes** only.
- Scan history lives strictly in your browser's `localStorage`.
- Exported shareable report posters **auto-mask IP addresses and rDNS** by default.

## License

MIT © [EZinIP](https://ezinip.com/en)
