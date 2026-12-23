# IP Quality Check (`ip.sh`)

[简体中文](README.md) | English

A fast, concurrent, ad-free Bash script for IPv4/IPv6 IP quality analysis, authoritative RIR/BGP history lookup, streaming & AI unlock verification, email reputation checks, and automatic PNG report sharing.

## Features

- **Authoritative RIR & BGP Metadata**: Queries RIPE NCC (`stat.ripe.net`), 5-RIR RDAP (ARIN/RIPE/APNIC/LACNIC/AFRINIC), and ASN DNS mirrors directly for ASN, org, prefix assignment, IP lease platforms (`IPXO`, `LARUS`, `InterLIR`, etc.), Native vs. Broadcast status, and BGP routing history.
- **Multi-Source Risk Cross-Validation**: Aggregates IPPure, IPForAI (IP2Proxy PX12), ipregistry, Scamalytics, IPWHOIS, IPinfo, IPQuery, ip-api, and IPLark with cross-database voting for residential/hosting classification, 0–100 risk scores, and proxy/VPN/Tor/abuse factors.
- **Google Real-Time Geo**: Cross-verifies Google's internal SWML IP location via Gemini `K4WWud` RPC and WIZ session country (with Search footer fallback), highlighting CN/restricted misrouting in red and cross-country geo drift in yellow.
- **Global, AI & Smart Regional Unlock**: Tests 7 global platforms, 5 AI services, and auto-selected regional streaming suites based on detected country (with Native vs. DNS unlock detection).
- **Email Deliverability & Reputation**: Runs real ESMTP Port 25 handshakes (`curl smtp://` with `/dev/tcp` fallback, compatible with local `:25` listeners and SOCKS5 proxies) across 10 major MX providers, FCrDNS validation (without exposing raw PTR hostnames), Spamhaus authoritative NS, MXToolbox, Blocklist.de, StopForumSpam, and 36 DNSBLs.
- **Zero-Dependency Lossless Report Image & Exports**: Built-in dark-theme renderer automatically converts per-stack reports to lossless PNG via [wsrv.nl](https://wsrv.nl/) and uploads them to permanent uncompressed image hosts ([Freeimage.host](https://freeimage.host/) primary, with [BeeIMG](https://beeimg.com/) and [pomf2.lain.la](https://pomf2.lain.la/) failover) with zero local residue (disable with `-I`); also supports dual-stack SOCKS5 proxies, masked IPs by default, JSON stdout (`-j`), and local `.txt`/`.ansi`/`.json`/`.svg` exports.

## Quick Start

Run directly (default: dual-stack, masked IP, lossless PNG report link):

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Stance-git/ip-quality/main/ip.sh) -E
```

Run directly with flags (e.g. IPv4 only, skip mail checks):

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Stance-git/ip-quality/main/ip.sh) -4 -E -S
```

Clone and run locally:

```bash
git clone https://github.com/Stance-git/ip-quality.git && cd ip-quality && chmod +x ip.sh && ./ip.sh -E
```

## Options

| Option | Description |
| --- | --- |
| `-4` / `-6` | Test IPv4 only / IPv6 only. Defaults to dual-stack; recommended when pairing with `-i <source_ip>` or on single-stack hosts |
| `-f` | Display full IP addresses, unmasked prefixes, and WHOIS maintainer handles (default masks last two IPv4 octets & IPv6 suffix for safe sharing) |
| `-i <iface\|ip>` | Bind to an outbound interface (e.g. `eth1`, `wg0`; requires root / `CAP_NET_RAW`) or local source IP; automatically bypasses env proxies & `.curlrc` when `-x` is unset |
| `-x <proxy_url>` | Probe a remote node via `http(s)://` or `socks5(h)://` (supports `user:pass@host:port`); SOCKS5 natively supports dual-stack IPv4/IPv6 & Port 25 ESMTP checks, while HTTP proxies skip Port 25 |
| `-R <region>` | Regional streaming suite: `auto` (default, matched by detected country), `us`, `gb`, `jp`, `tw`, `hk`, `sg`, `kr`, `eu`, `au`, `cn`, or `none` (skip regional suite for faster runs) |
| `-S` | Skip Section 6 (Port 25 ESMTP handshakes, FCrDNS, mail reputation sites, and 36 DNSBLs) for faster unlock-only checks |
| `-I`, `--no-img` | Disable automatic PNG report rendering & image host upload (enabled by default; returns one lossless PNG URL per stack) |
| `-l <cn\|en>` / `-E` | Report language: `cn` (Chinese, CST timestamp; default) or `-l en` / `-E` (English, UTC timestamp) |
| `-o <filepath>` | Export report locally (refuses to overwrite existing files); format inferred from extension: `.txt` (plain text), `.ansi` (ANSI colored), `.json` (structured data), `.svg` (local dark-theme vector card; dual-stack writes `*_v4.svg` & `*_v6.svg`) |
| `-j` | Print structured JSON only to `stdout` (silences spinner; outputs a single object for single-stack or an array for dual-stack; includes `head.imageUrl` unless `-I` is passed) |
| `-n` / `-y` | `-n` skips dependency checks (for minimal containers with `curl` + `jq`); `-y` auto-installs missing packages non-interactively |
| `-h`, `--help` | Show CLI help message |

## Examples

```bash
# 1. Default dual-stack check (masked IP, auto regional suite, lossless PNG link)
./ip.sh -E

# 2. Private self-audit on IPv4 (full IP & prefix details, no image upload)
./ip.sh -4 -f -E -I

# 3. Fast streaming & AI unlock check (skip regional suite and mail/DNSBL)
./ip.sh -4 -E -R none -S

# 4. Multi-NIC / multi-IP server (bind to WireGuard wg0 or a specific source IP)
./ip.sh -i wg0 -4 -E
./ip.sh -i 203.0.113.10 -4 -E
./ip.sh -i 2001:db8::10 -6 -E

# 5. Test a remote SOCKS5 or HTTP proxy (dual-stack + Port 25 supported over SOCKS5)
./ip.sh -E -x socks5://user:pass@198.51.100.10:1080
./ip.sh -4 -E -x http://127.0.0.1:7890 -S

# 6. Force a target regional streaming suite (e.g. test DNS unlock for Japan)
./ip.sh -4 -E -R jp -I

# 7. Local report exports & JSON automation
./ip.sh -4 -E -I -o report.svg
./ip.sh -E -I -o report.json
./ip.sh -4 -I -j | jq '{ip: .head.ip, risk: .scores, ai: .unlock.ai}'
```

## Streaming & AI Coverage

- **Global**: TikTok, Disney+, Netflix, YouTube Premium, Amazon Prime Video, Spotify, Reddit
- **AI**: ChatGPT, Claude, Gemini, Grok, Meta AI

| Region (`-R`) | Services |
| --- | --- |
| `us` (US/CA/MX) | HBO Max, Hulu, Peacock, Paramount+, Discovery+, AMC+, Sling TV, Fubo TV, Tubi TV, Pluto TV, Philo, BritBox |
| `gb` (GB) | BBC iPlayer, ITVX, Channel 4, Channel 5, Sky / NOW TV, Discovery+, Paramount+, Pluto TV |
| `jp` (JP) | AbemaTV, DMM TV, DMM, Hulu JP, TVer, Lemino, FOD, Telasa, Niconico, Radiko, Rakuten TV JP |
| `tw` (TW) | Bilibili TW, KKTV, LiTV, MyVideo, Hami Video, 4GTV, CatchPlay+, HBO Max, iQIYI |
| `hk` (HK/MO) | Bilibili HK/MO/TW, Viu.com, ViuTV, MyTVSuper, Now E, TVBAnywhere+, HBO Max, iQIYI |
| `sg` (SG/SEA) | B-Global, MeWatch, Viu.com, CatchPlay+, TVBAnywhere+, HBO Max, iQIYI, Paramount+ |
| `kr` (KR) | Wavve, Tving, Coupang Play, Naver TV, SOOP, iQIYI |
| `eu` (DE/FR/EU) | DACH: ZDF, Joyn, Sky DE · FR: Canal+, Molotov · Pan-EU: SkyShowtime, ARTE, RaiPlay, HBO Max, Discovery+, Paramount+, Pluto TV |
| `au` (AU/NZ) | Binge, SBS On Demand, ABC iView, 9Now, 10 play, BritBox, Paramount+, HBO Max, TVBAnywhere+ |
| `cn` (CN) | Bilibili CN |

## Requirements & Testing

- **Required**: `bash >= 4.0`, `curl`, `jq`
- **Optional** (recommended for DNSBL / FCrDNS / DNS unlock checks): `dig` (`dnsutils` / `bind-utils`), `openssl`

```bash
bash tests/smoke_test.sh
```

## License

Licensed under the [MIT + NO CLAUDE License (MITNC-1.0)](LICENSE).

## Acknowledgments

- Thanks to [wsrv.nl](https://wsrv.nl/) (with transient staging via [PixelVault](https://pixelvault.dev/)) for free, reliable cloud SVG-to-PNG rasterization with CJK font support on minimal systems.
- Thanks to [Freeimage.host](https://freeimage.host/), [BeeIMG](https://beeimg.com/), and [pomf2.lain.la](https://pomf2.lain.la/) for free, no-login, uncompressed permanent PNG hosting and failover.
- Terminal report layout inspired by [xykt/IPQuality](https://github.com/xykt/IPQuality).
