# IP 质量与流媒体/AI 解锁体检脚本（`ip.sh`）

简体中文 | [English](README_EN.md)

一款无广告、高并发的 IPv4/IPv6 IP 质量与流媒体/AI 解锁体检脚本，集成五大 RIR 权威注册局直查、多源风控交叉校验、按地区智能流媒体检测、邮局信誉核验与自动 PNG 报告出图。

## 核心特性

- **五大 RIR 权威数据 & BGP 历史直取**：直连 RIPE NCC（`stat.ripe.net`）、五大 RIR RDAP（ARIN/RIPE/APNIC/LACNIC/AFRINIC）与 ASN DNS 镜像，获取 ASN、组织、网段归属、网段租赁（`IPXO`、`LARUS`、`InterLIR` 等）、原生/广播判定及 BGP 路由流转历史。
- **多源风险交叉校验**：聚合 IPPure、IPForAI（含 IP2Proxy PX12）、ipregistry、Scamalytics、IPWHOIS、IPinfo、IPQuery、ip-api、IPLark，通过多库投票判定家宽/机房属性、0–100 风险评分及代理/VPN/Tor/滥用风险因子。
- **Google 实时定位**：通过 Gemini `K4WWud` RPC 读取 Google 内部 SWML 实时归属地，自动标红被误判至 CN 的异常节点。
- **跨国 / AI / 地区智能解锁**：检测 7 项跨国流媒体与社交、5 项主流 AI 服务，并按识别出的 IP 所属地区自动调度当地常用流媒体测试（区分原生与 DNS 解锁）。
- **邮局直投与信誉核验**：基于 `curl smtp://`（含 `/dev/tcp` 回退）实测 10 大主流邮局 25 端口 ESMTP 握手（兼容本机已监听 25 端口与 SOCKS5 代理），配合 FCrDNS 闭环校验（不暴露裸 PTR 主机名）、Spamhaus 权威 NS、MXToolbox、Blocklist.de、StopForumSpam 及 36 家并发 DNSBL。
- **零依赖无损出图 & 多格式导出**：内置零依赖暗色主题渲染，默认将 IPv4/IPv6 报告经 [wsrv.nl](https://wsrv.nl/) 转为无损 PNG 并上传至永久无压缩图床（[Freeimage.host](https://freeimage.host/) 主用，[BeeIMG](https://beeimg.com/) 与 [pomf2.lain.la](https://pomf2.lain.la/) 自动容灾），本地零残留（可用 `-I` 关闭）；同时支持默认 IP 打码、双栈 SOCKS5 代理穿透、JSON 输出（`-j`）与 `.txt`/`.ansi`/`.json`/`.svg` 本地保存。

## 快速开始

```bash
# 一键运行
bash <(curl -fsSL https://raw.githubusercontent.com/Stance-git/ip-quality/main/ip.sh)

# 或克隆后本地运行
git clone https://github.com/Stance-git/ip-quality.git
cd ip-quality && chmod +x ip.sh
./ip.sh
```

## 常用参数

| 参数 | 说明 |
| --- | --- |
| `-4` / `-6` | 仅测试 IPv4 / 仅测试 IPv6（默认双栈） |
| `-f` | 展示完整 IP 地址（默认打码保护隐私） |
| `-i <iface\|ip>` | 指定检测网卡或本机出口 IP（自动忽略环境变量代理与 `.curlrc`） |
| `-x <proxy_url>` | 指定 HTTP/HTTPS/SOCKS5 代理（如 `socks5://user:pass@host:port`） |
| `-l <cn\|en>` | 报告语言（默认 `cn`，可选 `en`） |
| `-E` | 英文报告快捷参数（等同 `-l en`） |
| `-R <region>` | 地区流媒体分区：`auto`（默认自动识别）、`us`、`gb`、`jp`、`tw`、`hk`、`sg`、`kr`、`eu`、`au`、`cn`、`none` |
| `-S` | 跳过 25 端口邮局、FCrDNS 与 DNSBL 黑名单检测 |
| `-I`, `--no-img` | 关闭报告图片自动生成与图床上传（默认开启） |
| `-j` | 输出结构化 JSON 至 stdout |
| `-o <filepath>` | 保存报告为 `.txt` / `.ansi` / `.json` / `.svg`（双栈 SVG 自动保存为 `*_v4.svg` 与 `*_v6.svg`） |
| `-n` / `-y` | 跳过依赖检查 / 自动安装缺失依赖 |
| `-h` | 显示帮助信息 |

## 使用示例

```bash
# 默认双栈检测（IP 打码、自动识别地区、自动生成 PNG 分享链接）
./ip.sh

# 仅检测 IPv4 并显示完整 IP
./ip.sh -4 -f

# 通过 SOCKS5 代理检测双栈节点
./ip.sh -x socks5://user:pass@198.51.100.10:1080

# 英文报告 + 强制日本区流媒体 + 关闭图床上传
./ip.sh -4 -E -R jp -I

# 仅本地导出暗色主题 SVG 报告
./ip.sh -4 -I -o report.svg

# 输出 JSON 供脚本解析
./ip.sh -4 -I -j | jq .
```

## 流媒体与 AI 检测覆盖

- **跨国流媒体与社交**：TikTok、Disney+、Netflix、YouTube Premium、Amazon Prime Video、Spotify、Reddit
- **AI 服务**：ChatGPT、Claude、Gemini、Grok、Meta AI

| 分区（`-R`） | 检测平台 |
| --- | --- |
| `us`（北美） | HBO Max、Hulu、Peacock、Paramount+、Discovery+、AMC+、Sling TV、Fubo TV、Tubi TV、Pluto TV、Philo、BritBox |
| `gb`（英国） | BBC iPlayer、ITVX、Channel 4、Channel 5、Sky / NOW TV、Discovery+、Paramount+、Pluto TV |
| `jp`（日本） | AbemaTV、DMM TV、DMM、Hulu JP、TVer、Lemino、FOD、Telasa、Niconico、Radiko、Rakuten TV JP |
| `tw`（台湾） | Bilibili 台湾、KKTV、LiTV、MyVideo、Hami Video、4GTV、CatchPlay+、HBO Max、iQIYI |
| `hk`（港澳） | Bilibili 港澳台、Viu.com、ViuTV、MyTVSuper、Now E、TVBAnywhere+、HBO Max、iQIYI |
| `sg`（东南亚） | B-Global、MeWatch、Viu.com、CatchPlay+、TVBAnywhere+、HBO Max、iQIYI、Paramount+ |
| `kr`（韩国） | Wavve、Tving、Coupang Play、Naver TV、SOOP、iQIYI |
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

本项目采用 [MIT + NO CLAUDE License (MITNC-1.0)](LICENSE)。

## 致谢

- 感谢 [wsrv.nl](https://wsrv.nl/)（以及临时中转服务 [PixelVault](https://pixelvault.dev/)）提供免费稳定的云端图像渲染支持，使脚本在无本地字体与图形库的精简环境下也能生成清晰的无损 PNG 报告。
- 感谢 [Freeimage.host](https://freeimage.host/)、[BeeIMG](https://beeimg.com/) 与 [pomf2.lain.la](https://pomf2.lain.la/) 提供免费、免登录、无压缩的永久图片托管与容灾支持。
- 终端报表排版风格参考自 [xykt/IPQuality](https://github.com/xykt/IPQuality)。
