# IP 质量与流媒体/AI 解锁体检脚本（`ip.sh`）

简体中文 | [English](README_EN.md)

并发检测 `IPv4/IPv6` IP 质量、RIR/BGP 路由归属、多库风险评分、流媒体与 AI 解锁及邮局信誉的 Bash 脚本，默认脱敏并支持生成无损 PNG 报告图。

## 功能概览

- **RIR/WHOIS 与 BGP 路由历史**：直连五大 RIR RDAP/WHOIS 与路由镜像，识别 ASN、网段归属、网段租赁（`IPXO`、`LARUS`、`InterLIR` 等）、原生/广播与家宽/机房属性及 BGP 历史变更。
- **多源类型、风险评分与地理定位**：交叉比对多库使用类型、四源 0–100 风险评分（`IPPure`、`Scamalytics`、`ProxyCheck`、`IPForAI`）与代理/VPN/Tor/服务器/滥用风险因子，聚合多源城市定位并检测 Google / Meta 服务端归属地偏移。
- **流媒体、AI 与站点风控准入**：检测 7 项跨国平台、5 项 AI 服务、3 项站点风控准入（Google Search、Cloudflare WAF、Wikipedia 编辑封禁）及按地区自动匹配的本土流媒体（区分原生与 DNS 解锁）。
- **邮局连通性与黑名单**：检测 10 家主流邮局 25 端口 ESMTP 握手（支持 SOCKS5 代理）、FCrDNS 正反向解析闭环、邮件信誉平台及双栈并发 DNSBL。
- **隐私脱敏与多格式导出**：默认脱敏 IP、网段与 WHOIS 标识；支持自动渲染上传无损 PNG 报告图、JSON 标准输出（`-j`）及本地 `.txt/.ansi/.json/.md/.svg` 导出。

## 快速开始

默认双栈检测：

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Stance-git/ip-quality/main/ip.sh)
```

仅测 IPv4 并跳过邮局检测：

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Stance-git/ip-quality/main/ip.sh) -4 -S
```

本地克隆运行：

```bash
git clone https://github.com/Stance-git/ip-quality.git && cd ip-quality && chmod +x ip.sh && ./ip.sh
```

## 参数说明

| 参数 | 说明 |
| --- | --- |
| `-4` / `-6` | 仅测试 IPv4 / 仅测试 IPv6（默认双栈） |
| `-f` | 显示完整 IP、网段与 WHOIS 标识（默认脱敏） |
| `-i <iface\|ip>` | 指定出站网卡或本机源 IP |
| `-x <proxy_url>` | 指定 `http(s)://` 或 `socks5(h)://` 代理 |
| `-R <region>` | 地区流媒体套组：`auto`（默认）、`us`、`gb`、`jp`、`tw`、`hk`、`sg`、`kr`、`eu`、`au`、`cn`、`none` |
| `-S` | 跳过 25 端口邮局、FCrDNS 与 DNSBL 检测 |
| `-I`, `--no-img` | 不生成和上传 PNG 报告图 |
| `-l <cn\|en>` / `-E` | 报告语言：默认 `cn`（CST），`-l en` 或 `-E` 切换英文（UTC） |
| `-o <filepath>` | 导出本地报告（不覆盖已有文件）：`.txt` / `.ansi` / `.json` / `.md` / `.svg` |
| `-j` | 输出结构化 JSON 至 `stdout`（单栈为对象，双栈为数组） |
| `-n` / `-y` | 跳过依赖检查 / 自动安装缺失依赖 |
| `-V`, `--version` | 显示版本信息 |
| `-h`, `--help` | 显示帮助信息 |

## 常用示例

```bash
# 默认双栈检测
./ip.sh

# 本机 IPv4 完整信息自查（不上传图片）
./ip.sh -4 -f -I

# 快速检测跨国流媒体与 AI（跳过地区流媒体与邮局）
./ip.sh -4 -R none -S

# 指定网卡、源 IP 或通过代理检测
./ip.sh -i wg0 -4
./ip.sh -x socks5://user:pass@198.51.100.10:1080

# 导出本地文件或提取 JSON 字段
./ip.sh -I -o report.json
./ip.sh -4 -I -j | jq '{ip: .head.ip, risk: .scores, ai: .unlock.ai}'
```

## 检测范围

- **跨国平台**：TikTok、Disney+、Netflix、YouTube Premium、Amazon Prime Video、Spotify、Reddit
- **AI 服务**：ChatGPT、Claude、Gemini、Grok、Meta AI
- **站点风控准入**：Google Search、Cloudflare WAF、Wikipedia 编辑准入

| 分区（`-R`） | 检测平台 |
| --- | --- |
| `us`（北美） | HBO Max、Hulu、Peacock、Paramount+、Discovery+、AMC+、Sling TV、Fubo TV、Tubi TV、Pluto TV、Philo、BritBox |
| `gb`（英国） | BBC iPlayer、ITVX、Channel 4、Channel 5、Sky / NOW TV、Discovery+、Paramount+、Pluto TV |
| `jp`（日本） | AbemaTV、DMM TV、DMM、Hulu JP、TVer、Lemino、FOD、Telasa、Niconico、Radiko、Rakuten TV JP |
| `tw`（台湾） | Bilibili 台湾、KKTV、LiTV、MyVideo、Hami Video、4GTV、CatchPlay+、HBO Max、iQIYI |
| `hk`（港澳） | Bilibili 港澳台、Viu.com、ViuTV、MyTVSuper、Now TV、TVBAnywhere+、HBO Max、iQIYI |
| `sg`（东南亚） | B-Global、MeWatch、Viu.com、CatchPlay+、TVBAnywhere+、HBO Max、iQIYI、Paramount+ |
| `kr`（韩国） | Wavve、Tving、KBS、Naver TV、SOOP、iQIYI |
| `eu`（欧洲） | ZDF、Joyn、Sky DE、Canal+、Molotov、SkyShowtime、ARTE、RaiPlay、HBO Max、Discovery+、Paramount+、Pluto TV |
| `au`（大洋洲） | Binge、SBS On Demand、ABC iView、9Now、10 play、BritBox、Paramount+、HBO Max、TVBAnywhere+ |
| `cn`（中国大陆） | Bilibili 大陆 |

## 运行依赖

- **必需**：`bash >= 4.0`、`curl`、`jq`
- **可选**（用于 DNSBL / FCrDNS / DNS 解锁检测）：`dig`（`dnsutils` / `bind-utils`）、`openssl`

## 开源协议

[GNU Affero General Public License v3.0 (AGPL-3.0)](LICENSE)

## 致谢

- 图片渲染与托管：[wsrv.nl](https://wsrv.nl/)、[Freeimage.host](https://freeimage.host/)、[BeeIMG](https://beeimg.com/)、[pomf2.lain.la](https://pomf2.lain.la/)
- 报表排版参考：[xykt/IPQuality](https://github.com/xykt/IPQuality)
