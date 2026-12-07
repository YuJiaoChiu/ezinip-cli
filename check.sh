#!/usr/bin/env bash
# EZinIP Terminal Deep Preflight Script (ezinip.com)
# Source: https://github.com/YuJiaoChiu/ezinip-cli/blob/main/check.sh
# Usage: curl -sL https://ezinip.com/check.sh | bash
set -u

BOLD="\033[1m"; DIM="\033[2m"; RED="\033[31m"; GRN="\033[32m"; YEL="\033[33m"; CYN="\033[36m"; RST="\033[0m"
UA="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"

printf "\n${BOLD}${CYN}########################################################################${RST}\n"
printf "${BOLD}${CYN}  EZinIP · AI + 流媒体解锁 + 14 域防漏 + 多库终端深度体检 (ezinip.com)${RST}\n"
printf "${DIM}########################################################################${RST}\n"

# 1. Local terminal environment signals
LOCAL_TZ="${TZ:-$(date +%Z 2>/dev/null || echo unknown)}"
LOCAL_LANG="${LC_ALL:-${LANG:-unset}}"
PROXY_VAL="${HTTPS_PROXY:-${https_proxy:-${HTTP_PROXY:-${http_proxy:-${ALL_PROXY:-none}}}}}"
BASE_URL="${ANTHROPIC_BASE_URL:-official}"

printf "${BOLD}[1/5] 终端环境变量检查:${RST}\n"
if printf "%s" "$LOCAL_TZ" | grep -qiE "Shanghai|Chongqing|Urumqi|CST|PRC|Hong_Kong"; then
  printf "  ${RED}[WARN]${RST} TZ 时区      : %s  ${DIM}(建议: export TZ=America/New_York)${RST}\n" "$LOCAL_TZ"
else
  printf "  ${GRN}[PASS]${RST} TZ 时区      : %s\n" "$LOCAL_TZ"
fi

if printf "%s" "$LOCAL_LANG" | grep -qiE "^zh"; then
  printf "  ${YEL}[WARN]${RST} LANG 语言    : %s  ${DIM}(建议: export LANG=en_US.UTF-8)${RST}\n" "$LOCAL_LANG"
else
  printf "  ${GRN}[PASS]${RST} LANG 语言    : %s\n" "$LOCAL_LANG"
fi
printf "  ${DIM}[INFO]${RST} 终端代理     : %s | ANTHROPIC_URL: %s\n" "$PROXY_VAL" "$BASE_URL"

# 2. Real split-tunnel exit IP check (breaks browser CORS limit!)
printf "\n${BOLD}[2/5] 真实出口一致性 + AI 与流媒体真解锁检测:${RST}\n"
CLAUDE_TRACE=$(curl -sS --max-time 6 https://claude.ai/cdn-cgi/trace 2>/dev/null || true)
CLAUDE_IP=$(printf "%s\n" "$CLAUDE_TRACE" | awk -F= '$1=="ip"{print $2}' | tr -d '\r')
CLAUDE_LOC=$(printf "%s\n" "$CLAUDE_TRACE" | awk -F= '$1=="loc"{print $2}' | tr -d '\r')

ANTH_TRACE=$(curl -sS --max-time 5 https://www.anthropic.com/cdn-cgi/trace 2>/dev/null || true)
ANTH_IP=$(printf "%s\n" "$ANTH_TRACE" | awk -F= '$1=="ip"{print $2}' | tr -d '\r')
ANTH_LOC=$(printf "%s\n" "$ANTH_TRACE" | awk -F= '$1=="loc"{print $2}' | tr -d '\r')

GPT_TRACE=$(curl -sS --max-time 5 https://chatgpt.com/cdn-cgi/trace 2>/dev/null || true)
GPT_IP=$(printf "%s\n" "$GPT_TRACE" | awk -F= '$1=="ip"{print $2}' | tr -d '\r')
GPT_LOC=$(printf "%s\n" "$GPT_TRACE" | awk -F= '$1=="loc"{print $2}' | tr -d '\r')

CF_TRACE=$(curl -sS --max-time 5 https://1.1.1.1/cdn-cgi/trace 2>/dev/null || true)
CF_IP=$(printf "%s\n" "$CF_TRACE" | awk -F= '$1=="ip"{print $2}' | tr -d '\r')
CF_LOC=$(printf "%s\n" "$CF_TRACE" | awk -F= '$1=="loc"{print $2}' | tr -d '\r')

printf "  出口对比  : claude.ai=${BOLD}%s${RST}(%s) | anthropic=${BOLD}%s${RST}(%s) | chatgpt=${BOLD}%s${RST}(%s) | CF=${BOLD}%s${RST}(%s)\n" \
  "${CLAUDE_IP:-失败}" "${CLAUDE_LOC:--}" "${ANTH_IP:-失败}" "${ANTH_LOC:--}" "${GPT_IP:-失败}" "${GPT_LOC:--}" "${CF_IP:-失败}" "${CF_LOC:--}"

if [ -n "$CLAUDE_IP" ] && [ -n "$ANTH_IP" ] && [ "$CLAUDE_IP" != "$ANTH_IP" ]; then
  printf "  ${RED}[LEAK]${RST} claude.ai 与 anthropic.com 出口不一致！两地 IP 同时挂号极易触发风控！\n"
fi
if printf "%s" "$CLAUDE_IP" | grep -q ":"; then
  printf "  ${RED}[WARN]${RST} claude.ai 实际走了 IPv6 出口 (%s)，Claude Code 强烈建议关闭代理 IPv6！\n" "$CLAUDE_IP"
fi

# Streaming & AI Unlock Matrix (9 services)
print_unlock() {
  local svc="$1" st="$2" color="$3" detail="$4"
  printf "  %-14s ${color}[%-8s]${RST} %s\n" "$svc" "$st" "$detail"
}

# Claude Web
if [ -n "$CLAUDE_LOC" ]; then
  if printf "%s" "$CLAUDE_LOC" | grep -qiE "^(CN|HK|MO|RU|BY|KP|IR|SY|CU)$"; then
    print_unlock "Claude" "不支持" "$RED" "出口地区 [${CLAUDE_LOC}] 受限"
  else
    print_unlock "Claude" "解锁" "$GRN" "地区 [${CLAUDE_LOC}] · IP ${CLAUDE_IP}"
  fi
else
  print_unlock "Claude" "超时" "$YEL" "无法连接 claude.ai"
fi

# ChatGPT
GPT_IOS=$(curl -sS -o /dev/null --max-time 5 -w "%{http_code}" -A "$UA" "https://ios.chat.openai.com/public-api/mobile/server_status/v1" 2>/dev/null || echo "000")
if { [ "$GPT_IOS" = "200" ] || [ "$GPT_IOS" = "403" ]; } && [ -n "$GPT_LOC" ]; then
  if printf "%s" "$GPT_LOC" | grep -qiE "^(CN|HK|MO|RU|BY|KP|IR|SY|CU)$"; then
    print_unlock "ChatGPT" "不支持" "$RED" "出口地区 [${GPT_LOC}] 受限"
  elif [ "$GPT_IOS" = "200" ]; then
    print_unlock "ChatGPT" "解锁" "$GRN" "地区 [${GPT_LOC}] · 网页+App 正常"
  else
    print_unlock "ChatGPT" "仅网页" "$YEL" "地区 [${GPT_LOC}] · App 接口 HTTP ${GPT_IOS}"
  fi
else
  print_unlock "ChatGPT" "受阻" "$YEL" "地区 [${GPT_LOC:--}] · HTTP ${GPT_IOS}"
fi

# Google Gemini
GEM_BODY=$(curl -sSL --max-time 6 -A "$UA" "https://gemini.google.com/" 2>/dev/null | head -c 24000 || true)
if [ -z "$GEM_BODY" ]; then
  print_unlock "Gemini" "超时" "$YEL" "无法连接 gemini.google.com"
elif printf "%s" "$GEM_BODY" | grep -qiE "45631641|not available in your country|isn.?t currently supported in your country"; then
  print_unlock "Gemini" "不支持" "$RED" "当前出口地区被 Google Gemini 限制"
else
  GEM_CC=$(printf "%s" "$GEM_BODY" | grep -oE '"[A-Z]{2}"' | head -n 1 | tr -d '"' || true)
  print_unlock "Gemini" "解锁" "$GRN" "可正常访问 [${GEM_CC:-${CF_LOC:-OK}}]"
fi

# Reddit
RED_CODE=$(curl -sS -o /dev/null --max-time 5 -w "%{http_code}" -A "$UA" "https://www.reddit.com/" 2>/dev/null || echo "000")
if [ "$RED_CODE" = "200" ] || [ "$RED_CODE" = "301" ] || [ "$RED_CODE" = "302" ]; then
  print_unlock "Reddit" "解锁" "$GRN" "HTTP ${RED_CODE} 正常访问"
elif [ "$RED_CODE" = "403" ]; then
  print_unlock "Reddit" "屏蔽" "$RED" "HTTP 403 (IP 被 Reddit 封禁/要求登录)"
else
  print_unlock "Reddit" "受阻" "$YEL" "HTTP ${RED_CODE}"
fi

# Netflix (Non-original 81280792 + Original 80018499)
NF_FULL=$(curl -sS -o /dev/null --max-time 6 -w "%{http_code}" -A "$UA" "https://www.netflix.com/title/81280792" 2>/dev/null || echo "000")
if [ "$NF_FULL" = "200" ]; then
  NF_LOC=$(curl -sSI --max-time 5 -A "$UA" "https://www.netflix.com/title/81280792" 2>/dev/null | grep -i "^x-originating-url:" | grep -oE '/[a-z]{2}(-[a-z]{2})?/' | head -n 1 | tr -d '/' | tr '[:lower:]' '[:upper:]' || true)
  print_unlock "Netflix" "完整解锁" "$GRN" "支持非自制剧 [${NF_LOC:-${CF_LOC:-OK}}]"
else
  NF_ORIG=$(curl -sS -o /dev/null --max-time 6 -w "%{http_code}" -A "$UA" "https://www.netflix.com/title/80018499" 2>/dev/null || echo "000")
  if [ "$NF_ORIG" = "200" ]; then
    print_unlock "Netflix" "仅自制剧" "$YEL" "仅解锁 Netflix 原创剧 (非自制 HTTP ${NF_FULL})"
  else
    print_unlock "Netflix" "未解锁" "$RED" "HTTP ${NF_FULL}/${NF_ORIG}"
  fi
fi

# Disney+
DP_CODE=$(curl -sS -o /dev/null --max-time 6 -w "%{http_code}" -A "$UA" "https://www.disneyplus.com/" 2>/dev/null || echo "000")
DP_LOC=$(curl -sSI --max-time 6 -A "$UA" "https://www.disneyplus.com/" 2>/dev/null | grep -i "^location:" | head -n 1 || true)
if [ "$DP_CODE" = "200" ] || [ "$DP_CODE" = "301" ] || [ "$DP_CODE" = "302" ]; then
  if printf "%s" "$DP_LOC" | grep -qi "unavailable"; then
    print_unlock "Disney+" "不支持" "$RED" "当前地区暂未开放 Disney+"
  else
    print_unlock "Disney+" "解锁" "$GRN" "地区 [${CF_LOC:-OK}] · HTTP ${DP_CODE}"
  fi
else
  print_unlock "Disney+" "受阻" "$YEL" "HTTP ${DP_CODE}"
fi

# YouTube Premium
YT_BODY=$(curl -sSL --max-time 6 -A "$UA" -H "Accept-Language: en-US,en;q=0.9" "https://www.youtube.com/premium" 2>/dev/null | head -c 40000 || true)
YT_GL=$(printf "%s" "$YT_BODY" | grep -oE '"GL":"[A-Z]{2}"' | head -n 1 | cut -d'"' -f4 || true)
if [ -z "$YT_BODY" ]; then
  print_unlock "YouTube" "超时" "$YEL" "无法连接 youtube.com"
elif printf "%s" "$YT_BODY" | grep -qi "is not available in your country"; then
  print_unlock "YouTube" "受限" "$YEL" "Premium 不可用 [${YT_GL:-?}]"
else
  print_unlock "YouTube" "解锁" "$GRN" "地区 [${YT_GL:-${CF_LOC:-OK}}] · 支持 Premium"
fi

# TikTok
TT_BODY=$(curl -sSL --max-time 6 -A "$UA" "https://www.tiktok.com/" 2>/dev/null | head -c 30000 || true)
TT_REG=$(printf "%s" "$TT_BODY" | grep -oE '"region":"[A-Z]{2}"' | head -n 1 | cut -d'"' -f4 || true)
if [ -n "$TT_REG" ]; then
  print_unlock "TikTok" "解锁" "$GRN" "识别地区 [${TT_REG}]"
elif [ -z "$TT_BODY" ]; then
  print_unlock "TikTok" "超时" "$YEL" "连接超时"
else
  print_unlock "TikTok" "受限" "$YEL" "未检出可用地区标签 (可能被限流/风控)"
fi

# Amazon Prime Video
PV_BODY=$(curl -sSL --max-time 6 -A "$UA" "https://www.primevideo.com/" 2>/dev/null | head -c 35000 || true)
PV_REG=$(printf "%s" "$PV_BODY" | grep -oE '"currentTerritory":"[A-Z]{2}"' | head -n 1 | cut -d'"' -f4 || true)
if [ -n "$PV_REG" ]; then
  print_unlock "AmazonPV" "解锁" "$GRN" "识别地区 [${PV_REG}]"
elif [ -z "$PV_BODY" ]; then
  print_unlock "AmazonPV" "超时" "$YEL" "连接超时"
else
  print_unlock "AmazonPV" "受限" "$YEL" "未识别可用区域"
fi

# 3. Claude 14-domain anti-leak reachability & RTT check
printf "\n${BOLD}[3/5] Claude 14 关联域防漏连通自检 (客服/监控/支付/反欺诈/推送):${RST}\n"
OK_CNT=0
FAIL_LIST=""
for DOM in claude.ai anthropic.com claude.com claudeusercontent.com claude.app claudemcpcontent.com clau.de api-iam.intercom.io nexus-websocket-a.intercom.io us5.datadoghq.com r.stripe.com us.sentry.io siftscience.com fcmtoken.googleapis.com; do
  T_SEC=$(curl -sS -o /dev/null --max-time 4 -w "%{time_connect}" "https://${DOM}/" 2>/dev/null || echo "fail")
  if [ "$T_SEC" = "fail" ] || [ "$T_SEC" = "0.000000" ]; then
    FAIL_LIST="${FAIL_LIST} ${DOM}"
  else
    OK_CNT=$((OK_CNT + 1))
  fi
done
if [ "$OK_CNT" -eq 14 ]; then
  printf "  ${GRN}[PASS]${RST} 全部 14/14 个关联域均可达 (规则订阅: https://ezinip.com/rules/claude.list 含 34.8.0.0/16)\n"
else
  printf "  ${YEL}[WARN]${RST} 仅 %d/14 域可达，异常域:%s\n" "$OK_CNT" "$FAIL_LIST"
  printf "  ${DIM}[INFO] 完整规则订阅: https://ezinip.com/rules/claude.list (含 34.8.0.0/16)${RST}\n"
fi

# 4. Local SMTP Port 25 outbound check (for VPS mail capability)
printf "\n${BOLD}[4/5] 本地 25 端口邮局出站检测:${RST}\n"
if command -v timeout >/dev/null 2>&1 && timeout 2 bash -c 'exec 3<>/dev/tcp/gmail-smtp-in.l.google.com/25' 2>/dev/null; then
  printf "  ${GRN}[OPEN]${RST} 本地 25 端口出站开放 (可连接远端 SMTP 25)\n"
else
  printf "  ${YEL}[BLOCKED]${RST} 本地 25 端口出站阻断 (普通 AI/代理使用不受影响，仅发信邮局受限)\n"
fi

# 5. Query EZinIP backend full multi-DB report + 12-source DNSBL + 5 AI Matrix
printf "\n${BOLD}[5/5] 正在拉取 EZinIP 6 源多库交叉矩阵 + 12 源黑名单 + 5 大 AI 适配报告...${RST}\n"
TARGET_IP="${CLAUDE_IP:-$CF_IP}"
if [ -n "$TARGET_IP" ]; then
  curl -sS --max-time 12 "https://ezinip.com/api/cli?ip=${TARGET_IP}" || printf "${RED}无法连接 ezinip.com${RST}\n"
else
  curl -sS --max-time 12 "https://ezinip.com/api/cli" || printf "${RED}无法连接 ezinip.com${RST}\n"
fi
