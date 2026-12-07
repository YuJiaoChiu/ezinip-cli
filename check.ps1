# EZinIP Windows PowerShell Terminal Preflight (ezinip.com)
# Source: https://github.com/YuJiaoChiu/ezinip-cli/blob/main/check.ps1
# Usage: irm https://ezinip.com/check.ps1 | iex
$ErrorActionPreference = 'SilentlyContinue'
Write-Host ""
Write-Host "########################################################################" -ForegroundColor Cyan
Write-Host "  EZinIP · Windows AI + 流媒体解锁 + 14 域防漏 + 多库终端体检 (ezinip.com)" -ForegroundColor Cyan
Write-Host "########################################################################" -ForegroundColor DarkGray

$tz = if ($env:TZ) { $env:TZ } else { (Get-TimeZone).Id }
$culture = (Get-Culture).Name
$proxy = if ($env:HTTPS_PROXY) { $env:HTTPS_PROXY } elseif ($env:HTTP_PROXY) { $env:HTTP_PROXY } else { "system/none" }

Write-Host "[1/4] 本地终端环境:" -ForegroundColor White
if ($tz -match "China|Shanghai|Taipei|Hong") {
  Write-Host ('  [WARN] 时区: ' + $tz + '  (运行 Claude Code 前建议: $env:TZ="America/New_York")') -ForegroundColor Yellow
} else {
  Write-Host "  [PASS] 时区: $tz" -ForegroundColor Green
}
Write-Host "  [INFO] 系统区域: $culture | 代理变量: $proxy" -ForegroundColor Gray

Write-Host ""
Write-Host "[2/4] 真实 AI 出口与流媒体解锁检测:" -ForegroundColor White
function Get-Trace([string]$url) {
  try {
    $raw = (Invoke-WebRequest -Uri $url -TimeoutSec 6 -UseBasicParsing).Content
    $map = @{}
    foreach ($line in ($raw -split "\r?\n")) {
      if ($line -match "^([^=]+)=(.*)$") { $map[$matches[1]] = $matches[2] }
    }
    return $map
  } catch { return @{} }
}

$claude = Get-Trace "https://claude.ai/cdn-cgi/trace"
$anth   = Get-Trace "https://www.anthropic.com/cdn-cgi/trace"
$gpt    = Get-Trace "https://chatgpt.com/cdn-cgi/trace"
$cf     = Get-Trace "https://1.1.1.1/cdn-cgi/trace"

function Get-MapVal($map, [string]$key, [string]$fallback) {
  if ($map -and $map[$key]) { return $map[$key] }
  return $fallback
}

Write-Host ("  claude.ai 出口 : " + (Get-MapVal $claude "ip" "探测失败") + " (" + (Get-MapVal $claude "loc" "-") + ")")
Write-Host ("  anthropic 出口 : " + (Get-MapVal $anth "ip" "探测失败") + " (" + (Get-MapVal $anth "loc" "-") + ")")
Write-Host ("  chatgpt   出口 : " + (Get-MapVal $gpt "ip" "探测失败") + " (" + (Get-MapVal $gpt "loc" "-") + ")")
Write-Host ("  Cloudflare 出口: " + (Get-MapVal $cf "ip" "探测失败") + " (" + (Get-MapVal $cf "loc" "-") + ")")

if ($claude["ip"] -and $anth["ip"] -and $claude["ip"] -ne $anth["ip"]) {
  Write-Host "  [LEAK] claude.ai 与 anthropic.com 出口不一致！两地 IP 同时挂号极易触发风控！" -ForegroundColor Red
}
if ($claude["ip"] -and $claude["ip"] -like "*:*") {
  Write-Host "  [WARN] 检测到 IPv6 出口，Claude Code 强烈建议禁用代理 IPv6！" -ForegroundColor Red
}

# Quick Streaming & Reddit probe
$ua = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"
foreach ($svc in @(
  @{ Name="Netflix"; Url="https://www.netflix.com/title/81280792" },
  @{ Name="Disney+"; Url="https://www.disneyplus.com/" },
  @{ Name="YouTube"; Url="https://www.youtube.com/premium" },
  @{ Name="Reddit";  Url="https://www.reddit.com/" }
)) {
  try {
    $resp = Invoke-WebRequest -Uri $svc.Url -Headers @{ "User-Agent"=$ua } -TimeoutSec 6 -UseBasicParsing
    Write-Host ("  " + $svc.Name.PadRight(10) + " [解锁] HTTP " + $resp.StatusCode) -ForegroundColor Green
  } catch {
    $code = $_.Exception.Response.StatusCode.value__
    if (-not $code) { $code = "ERR" }
    Write-Host ("  " + $svc.Name.PadRight(10) + " [受阻] HTTP " + $code) -ForegroundColor Yellow
  }
}

Write-Host ""
Write-Host "[3/4] Claude 14 关联域防漏连通自检 (含 34.8.0.0/16 规则):" -ForegroundColor White
$claudeDomains = @(
  "claude.ai","anthropic.com","claude.com","claudeusercontent.com","claude.app","claudemcpcontent.com","clau.de",
  "api-iam.intercom.io","nexus-websocket-a.intercom.io","us5.datadoghq.com","r.stripe.com","us.sentry.io","siftscience.com","fcmtoken.googleapis.com"
)
$okCnt = 0
foreach ($dom in $claudeDomains) {
  try {
    $null = Invoke-WebRequest -Uri ("https://" + $dom + "/") -Method Head -TimeoutSec 4 -UseBasicParsing
    $okCnt++
  } catch {
    if ($_.Exception.Response) { $okCnt++ }
  }
}
Write-Host ("  可达域名: " + $okCnt + "/14  | 规则订阅: https://ezinip.com/rules/claude.list") -ForegroundColor Cyan

Write-Host ""
Write-Host "[4/4] 6 源多库交叉矩阵 + 12 源黑名单 + 5 大 AI 适配报告:" -ForegroundColor White
$target = if ($claude["ip"]) { $claude["ip"] } else { $cf["ip"] }
$cliUrl = if ($target) { "https://ezinip.com/api/cli?ip=$target" } else { "https://ezinip.com/api/cli" }
try {
  (Invoke-WebRequest -Uri $cliUrl -TimeoutSec 12 -UseBasicParsing).Content
} catch {
  Write-Host "无法连接 ezinip.com" -ForegroundColor Red
}
