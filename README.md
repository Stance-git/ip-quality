# IP 质量与流媒体/AI 解锁体检脚本（`ip.sh`）

简体中文 | [English](README_EN.md)

一款无广告、高并发的 IPv4/IPv6 IP 质量与流媒体/AI 解锁体检脚本，集成五大 RIR 权威注册局直查、多源风控交叉校验、按地区智能流媒体检测、邮局信誉核验与自动 PNG 报告出图。

## 核心特性

- **五大 RIR 权威数据 & BGP 历史**：直连 RIPE NCC、五大 RIR RDAP 与 ASN DNS 镜像，获取 ASN、组织、网段归属、网段租赁（`IPXO`、`LARUS`、`InterLIR` 等）、原生/广播判定及 BGP 路由历史。
- **多源风险与 7 库原子共识定位**：聚合 IPPure、IPForAI（IP2Proxy PX12）、ipregistry、Scamalytics、IPWHOIS、IPinfo、IPQuery、ip-api、IPLark，交叉判定家宽/机房属性、0–100 风险评分及代理/VPN/Tor/滥用风险因子；采用 **7 库原子地理元组聚类投票 + WHOIS `RFC 8805 Geofeed` 最长前缀匹配 + PTR 机场码破平局**，彻底消除租赁网段（如 IPXO）跨库错位缝合。
- **Google & Meta 实时定位**：检测 Google 与 Meta 服务端识别的 IP 归属地，自动高亮送中、受限区误判与跨国定位偏移。
- **跨国 / AI / 搜索风控准入 / 地区智能解锁**：检测 7 项跨国流媒体与社交、5 项主流 AI 服务、4 项被动式**搜索与站点风控准入**（Google Search、DuckDuckGo、Cloudflare WAF、Wikipedia 匿名编辑封禁 API，单次轻量只读请求、零验证码交互），并按 IP 所属地区自动匹配当地流媒体测试（区分原生与 DNS 解锁）。
- **邮局直投与信誉核验**：实测 10 大主流邮局 25 端口 ESMTP 握手（支持 SOCKS5 代理），配合 FCrDNS 校验、Spamhaus 权威 NS、MXToolbox、Blocklist.de、StopForumSpam 及 36 家并发 DNSBL。
- **无损出图 & 多格式导出**：内置零依赖暗色卡片渲染，默认经 [wsrv.nl](https://wsrv.nl/) 转为无损 PNG 并上传至无压缩永久图床（[Freeimage.host](https://freeimage.host/) 主用，[BeeIMG](https://beeimg.com/) 与 [pomf2.lain.la](https://pomf2.lain.la/) 容灾），支持 IP 打码、双栈 SOCKS5、JSON 输出（`-j`）及 `.txt`/`.ansi`/`.json`/`.svg` 本地导出。

## 快速开始

默认运行（双栈检测、IP 打码、生成 PNG 报告链接）：

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Stance-git/ip-quality/main/ip.sh)
```

带参数运行（仅测 IPv4、跳过邮局检测）：

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Stance-git/ip-quality/main/ip.sh) -4 -S
```

克隆至本地运行：

```bash
git clone https://github.com/Stance-git/ip-quality.git && cd ip-quality && chmod +x ip.sh && ./ip.sh
```

## 参数说明

| 参数 | 说明 |
| --- | --- |
| `-4` / `-6` | 仅测试 IPv4 / 仅测试 IPv6（默认双栈；配合 `-i <源IP>` 时建议显式指定） |
| `-f` | 显示完整 IP、未打码网段与 WHOIS 维护者标识（默认打码） |
| `-i <iface\|ip>` | 指定出站网卡（如 `eth1`、`wg0`）或本机源 IP；未指定 `-x` 时自动忽略环境变量代理与 `.curlrc` |
| `-x <proxy_url>` | 指定 `http(s)://` 或 `socks5(h)://` 代理；SOCKS5 支持双栈与 25 端口检测，HTTP 代理自动跳过 25 端口 |
| `-R <region>` | 地区流媒体套组：`auto`（默认）、`us`、`gb`、`jp`、`tw`、`hk`、`sg`、`kr`、`eu`、`au`、`cn`、`none`（跳过） |
| `-S` | 跳过 25 端口邮局、FCrDNS、邮件信誉与 DNSBL 检测 |
| `-I`, `--no-img` | 关闭报告 PNG 生成与图床上传（默认开启） |
| `-l <cn\|en>` / `-E` | 报告语言：默认 `cn`（CST 时间），`-l en` 或 `-E` 切换英文（UTC 时间） |
| `-o <filepath>` | 导出本地报告（不覆盖已有文件），支持 `.txt` / `.ansi` / `.json` / `.svg`（双栈 SVG 自动拆分为 `*_v4.svg` / `*_v6.svg`） |
| `-j` | 输出 JSON 至 `stdout`（单栈为对象，双栈为数组；未加 `-I` 时 `head.imageUrl` 含报告图链接） |
| `-n` / `-y` | 跳过依赖检查 / 自动安装缺失依赖 |
| `-h`, `--help` | 显示帮助信息 |

## 使用示例

```bash
# 默认双栈检测
./ip.sh

# 本机 IPv4 完整信息自查（不上传图床）
./ip.sh -4 -f -I

# 快速检测跨国流媒体与 AI（跳过地区流媒体与邮局）
./ip.sh -4 -R none -S

# 指定网卡或源 IP 出站
./ip.sh -i wg0 -4
./ip.sh -i 203.0.113.10 -4
./ip.sh -i 2001:db8::10 -6

# 通过 SOCKS5 / HTTP 代理检测
./ip.sh -x socks5://user:pass@198.51.100.10:1080
./ip.sh -4 -x http://127.0.0.1:7890 -S

# 强制日本区流媒体 + 英文报告
./ip.sh -4 -E -R jp -I

# 导出本地文件或解析 JSON
./ip.sh -4 -I -o report.svg
./ip.sh -I -o report.json
./ip.sh -4 -I -j | jq '{ip: .head.ip, risk: .scores, ai: .unlock.ai}'
```

## 流媒体与 AI 检测覆盖

- **跨国流媒体与社交**：TikTok、Disney+、Netflix、YouTube Premium、Amazon Prime Video、Spotify、Reddit
- **AI 服务**：ChatGPT、Claude、Gemini、Grok、Meta AI
- **搜索与站点风控准入（被动单次探测）**：Google 搜索（`200` 直通 vs `429`/`/sorry/` 拦截）、DuckDuckGo（`200` 直通 vs `202`/`418` 异常验证）、Cloudflare WAF（高敏站点边缘 `cf-mitigated: challenge` 标记）、Wikipedia 编辑准入（MediaWiki 官方 `blocks|globalblocks` API 封禁核查）

| 分区（`-R`） | 检测平台 |
| --- | --- |
| `us`（北美） | HBO Max、Hulu、Peacock、Paramount+、Discovery+、AMC+、Sling TV、Fubo TV、Tubi TV、Pluto TV、Philo、BritBox |
| `gb`（英国） | BBC iPlayer、ITVX、Channel 4、Channel 5、Sky / NOW TV、Discovery+、Paramount+、Pluto TV |
| `jp`（日本） | AbemaTV、DMM TV、DMM、Hulu JP、TVer、Lemino、FOD、Telasa、Niconico、Radiko、Rakuten TV JP |
| `tw`（台湾） | Bilibili 台湾、KKTV、LiTV、MyVideo、Hami Video、4GTV、CatchPlay+、HBO Max、iQIYI |
| `hk`（港澳） | Bilibili 港澳台、Viu.com、ViuTV、MyTVSuper、Now TV、TVBAnywhere+、HBO Max、iQIYI |
| `sg`（东南亚） | B-Global、MeWatch、Viu.com、CatchPlay+、TVBAnywhere+、HBO Max、iQIYI、Paramount+ |
| `kr`（韩国） | Wavve、Tving、KBS、Naver TV、SOOP、iQIYI |
| `eu`（欧洲） | 德语区：ZDF、Joyn、Sky DE · 法语区：Canal+、Molotov · 泛欧：SkyShowtime、ARTE、RaiPlay、HBO Max、Discovery+、Paramount+、Pluto TV |
| `au`（大洋洲） | Binge、SBS On Demand、ABC iView、9Now、10 play、BritBox、Paramount+、HBO Max、TVBAnywhere+ |
| `cn`（中国大陆） | Bilibili 大陆 |

## 依赖与测试

- **必需**：`bash >= 4.0`、`curl`、`jq`
- **可选**（用于 DNSBL / FCrDNS / DNS 解锁方式检测）：`dig`（`dnsutils` / `bind-utils`）、`openssl`

```bash
bash tests/smoke_test.sh
```

## 开源协议

本项目采用 [Stance Non-Commercial Share-Alike + No Claude License (NCSA-NC-1.0)](LICENSE)（`LicenseRef-Stance-NCSA-NoClaude-1.0`）：衍生作品必须按同协议完整开源并保留源码头部版权声明，禁止商业及含广告/赞助项目使用，禁止 Anthropic / Claude 使用。

## 致谢

- 感谢 [wsrv.nl](https://wsrv.nl/)（以及临时中转服务 [PixelVault](https://pixelvault.dev/)）提供免费稳定的云端图像渲染支持，使脚本在无本地字体与图形库的精简环境下也能生成清晰的无损 PNG 报告。
- 感谢 [Freeimage.host](https://freeimage.host/)、[BeeIMG](https://beeimg.com/) 与 [pomf2.lain.la](https://pomf2.lain.la/) 提供免费、免登录、无压缩的永久图片托管与容灾支持。
- 终端报表排版风格参考自 [xykt/IPQuality](https://github.com/xykt/IPQuality)。
