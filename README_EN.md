# IP Quality Check (`ip.sh`)

[简体中文](README.md) | English

A fast, concurrent, ad-free Bash script for IPv4/IPv6 IP quality analysis, authoritative RIR/BGP history lookup, streaming & AI unlock verification, email reputation checks, and automatic PNG report sharing.

## Features

- **Authoritative RIR & BGP Metadata**: Queries RIPE NCC, 5-RIR RDAP, and ASN DNS mirrors directly for ASN, org, prefix assignment, IP lease platforms (`IPXO`, `LARUS`, `InterLIR`, etc.), Native vs. Broadcast status, and BGP routing history.
- **Multi-Source Risk & 7-DB Atomic Geo Consensus**: Aggregates IPPure, IPForAI (IP2Proxy PX12), ipregistry, Scamalytics, IPWHOIS, IPinfo, IPQuery, ip-api, and IPLark for residential/hosting classification, 0–100 risk scores, and proxy/VPN/Tor/abuse factors; uses **7-DB atomic city/postal/coords/timezone clustering + WHOIS `RFC 8805 Geofeed` LPM + PTR IATA tie-breaking** to eliminate cross-DB stitching on leased subnets (e.g., IPXO).
- **Google & Meta Real-Time Geo**: Detects server-side IP geolocation perceived by Google and Meta, highlighting CN/restricted misrouting and cross-country drift.
- **Global, AI, Search/WAF Risk Access & Smart Regional Unlock**: Tests 7 global platforms, 5 AI services, 4 passive single-shot **Search & Web Risk Access** checks (Google Search, DuckDuckGo, Cloudflare WAF, and Wikimedia `blocks|globalblocks` API — zero CAPTCHA interaction), and auto-selected regional streaming suites based on detected country (distinguishing Native vs. DNS unlock).
- **Email Deliverability & Reputation**: Runs Port 25 ESMTP handshakes across 10 major MX providers (compatible with SOCKS5 proxies), alongside FCrDNS checks, Spamhaus authoritative NS, MXToolbox, Blocklist.de, StopForumSpam, and 36 DNSBLs.
- **Lossless Report Image & Exports**: Built-in dark-card renderer converts reports to lossless PNG via [wsrv.nl](https://wsrv.nl/) and uploads to uncompressed permanent hosts ([Freeimage.host](https://freeimage.host/) primary, [BeeIMG](https://beeimg.com/) and [pomf2.lain.la](https://pomf2.lain.la/) failover); supports masked IPs, dual-stack SOCKS5, JSON stdout (`-j`), and local `.txt`/`.ansi`/`.json`/`.svg` exports.

## Quick Start

Default run (dual-stack, masked IP, PNG report URL):

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Stance-git/ip-quality/main/ip.sh) -E
```

Run with options (IPv4 only, skip mail checks):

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
| `-4` / `-6` | Test IPv4 only / IPv6 only (default: dual-stack; recommended when pairing with `-i <source_ip>`) |
| `-f` | Display full IP addresses, unmasked prefixes, and WHOIS maintainer handles (default: masked) |
| `-i <iface\|ip>` | Bind to an outbound interface (e.g. `eth1`, `wg0`) or local source IP; bypasses env proxies & `.curlrc` when `-x` is unset |
| `-x <proxy_url>` | Use an `http(s)://` or `socks5(h)://` proxy; SOCKS5 supports dual-stack & Port 25 checks, HTTP skips Port 25 |
| `-R <region>` | Regional streaming suite: `auto` (default), `us`, `gb`, `jp`, `tw`, `hk`, `sg`, `kr`, `eu`, `au`, `cn`, `none` (skip) |
| `-S` | Skip Port 25 SMTP, FCrDNS, mail reputation, and DNSBL checks |
| `-I`, `--no-img` | Disable PNG report generation & upload (enabled by default) |
| `-l <cn\|en>` / `-E` | Report language: `cn` (CST, default) or `-l en` / `-E` (UTC) |
| `-o <filepath>` | Save report locally (no overwrite): `.txt`, `.ansi`, `.json`, `.svg` (dual-stack SVG saves `*_v4.svg` & `*_v6.svg`) |
| `-j` | Output JSON to `stdout` (object for single-stack, array for dual-stack; includes `head.imageUrl` unless `-I` is set) |
| `-n` / `-y` | Skip dependency check / Auto-install missing dependencies |
| `-h`, `--help` | Show help message |

## Examples

```bash
# Default dual-stack check
./ip.sh -E

# Full IPv4 details locally without image upload
./ip.sh -4 -f -E -I

# Fast global & AI unlock check (skip regional suite and mail)
./ip.sh -4 -E -R none -S

# Bind to a specific interface or source IP
./ip.sh -i wg0 -4 -E
./ip.sh -i 203.0.113.10 -4 -E
./ip.sh -i 2001:db8::10 -6 -E

# Probe via SOCKS5 or HTTP proxy
./ip.sh -E -x socks5://user:pass@198.51.100.10:1080
./ip.sh -4 -E -x http://127.0.0.1:7890 -S

# Force Japan regional suite
./ip.sh -4 -E -R jp -I

# Local file export & JSON parsing
./ip.sh -4 -E -I -o report.svg
./ip.sh -E -I -o report.json
./ip.sh -4 -I -j | jq '{ip: .head.ip, risk: .scores, ai: .unlock.ai}'
```

## Streaming & AI Coverage

- **Global**: TikTok, Disney+, Netflix, YouTube Premium, Amazon Prime Video, Spotify, Reddit
- **AI**: ChatGPT, Claude, Gemini, Grok, Meta AI
- **Search & Web Risk Access (Passive Single-Shot)**: Google Search (`200` Clean vs `429`/`/sorry/` CAPTCHA), DuckDuckGo (`200` Clean vs `202`/`418` anomaly gate), Cloudflare WAF (`cf-mitigated: challenge` passive header check), Wikipedia Edit (`blocks|globalblocks` official API)

| Region (`-R`) | Services |
| --- | --- |
| `us` (US/CA/MX) | HBO Max, Hulu, Peacock, Paramount+, Discovery+, AMC+, Sling TV, Fubo TV, Tubi TV, Pluto TV, Philo, BritBox |
| `gb` (GB) | BBC iPlayer, ITVX, Channel 4, Channel 5, Sky / NOW TV, Discovery+, Paramount+, Pluto TV |
| `jp` (JP) | AbemaTV, DMM TV, DMM, Hulu JP, TVer, Lemino, FOD, Telasa, Niconico, Radiko, Rakuten TV JP |
| `tw` (TW) | Bilibili TW, KKTV, LiTV, MyVideo, Hami Video, 4GTV, CatchPlay+, HBO Max, iQIYI |
| `hk` (HK/MO) | Bilibili HK/MO/TW, Viu.com, ViuTV, MyTVSuper, Now TV, TVBAnywhere+, HBO Max, iQIYI |
| `sg` (SG/SEA) | B-Global, MeWatch, Viu.com, CatchPlay+, TVBAnywhere+, HBO Max, iQIYI, Paramount+ |
| `kr` (KR) | Wavve, Tving, KBS, Naver TV, SOOP, iQIYI |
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

Licensed under the [Stance Non-Commercial Share-Alike + No Claude License (NCSA-NC-1.0)](LICENSE) (`LicenseRef-Stance-NCSA-NoClaude-1.0`): derivative works must be open-sourced under the same license with per-file headers intact; commercial, sponsored, or ad-supported use and Anthropic / Claude use are prohibited.

## Acknowledgments

- Thanks to [wsrv.nl](https://wsrv.nl/) (with transient staging via [PixelVault](https://pixelvault.dev/)) for free, reliable cloud SVG-to-PNG rasterization with CJK font support on minimal systems.
- Thanks to [Freeimage.host](https://freeimage.host/), [BeeIMG](https://beeimg.com/), and [pomf2.lain.la](https://pomf2.lain.la/) for free, no-login, uncompressed permanent PNG hosting and failover.
- Terminal report layout inspired by [xykt/IPQuality](https://github.com/xykt/IPQuality).
