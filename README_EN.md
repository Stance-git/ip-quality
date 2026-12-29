# IP Quality Check (`ip.sh`)

[简体中文](README.md) | English

Concurrent `IPv4/IPv6` Bash script for IP quality inspection, RIR/BGP routing attribution, multi-source risk scoring, streaming & AI unlock checks, and email reputation checks, with default privacy masking and lossless PNG report cards.

## Overview

- **RIR/WHOIS & BGP History**: Queries 5-RIR RDAP/WHOIS and routing mirrors for ASN, prefix ownership, subnet lease platforms (`IPXO`, `LARUS`, `InterLIR`, etc.), Native vs. Broadcast & residential/hosting classification, and BGP routing history.
- **Multi-Source Types, Risk Scores & Geo**: Cross-checks usage types, 4-source 0–100 risk scores (`IPPure`, `Scamalytics`, `ProxyCheck`, `IPForAI`), and proxy/VPN/Tor/server/abuse factors, with multi-DB city consensus and Google / Meta geolocation drift detection.
- **Streaming, AI & Web Risk Access**: Tests 7 global platforms, 5 AI services, 3 web access checks (Google Search, Cloudflare WAF, Wikipedia edit block), and auto-selected regional streaming suites (Native vs. DNS unlock).
- **Email Connectivity & DNSBL**: Runs Port 25 ESMTP handshakes across 10 MX providers (SOCKS5 supported), FCrDNS checks, mail reputation lookups, and concurrent dual-stack DNSBL checks.
- **Privacy Masking & Exports**: Masks IPs, prefixes, and WHOIS handles by default; supports lossless PNG card uploads, JSON stdout (`-j`), and local `.txt/.ansi/.json/.md/.svg` exports.

## Quick Start

Default dual-stack check:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Stance-git/ip-quality/main/ip.sh) -E
```

IPv4 only, skipping mail checks:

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
| `-4` / `-6` | Test IPv4 only / Test IPv6 only (default: dual-stack) |
| `-f` | Show full IPs, prefixes, and WHOIS handles (default: masked) |
| `-i <iface\|ip>` | Bind to an outbound interface or local source IP |
| `-x <proxy_url>` | Use an `http(s)://` or `socks5(h)://` proxy |
| `-R <region>` | Regional streaming suite: `auto` (default), `us`, `gb`, `jp`, `tw`, `hk`, `sg`, `kr`, `eu`, `au`, `cn`, `none` |
| `-S` | Skip Port 25 SMTP, FCrDNS, and DNSBL checks |
| `-I`, `--no-img` | Disable PNG report card generation and upload |
| `-l <cn\|en>` / `-E` | Report language: `cn` (CST, default) or `-l en` / `-E` (UTC) |
| `-o <filepath>` | Export report locally (no overwrite): `.txt` / `.ansi` / `.json` / `.md` / `.svg` |
| `-j` | Output structured JSON to `stdout` (object for single-stack, array for dual-stack) |
| `-n` / `-y` | Skip dependency check / Auto-install missing dependencies |
| `-V`, `--version` | Show version information |
| `-h`, `--help` | Show help message |

## Examples

```bash
# Default dual-stack check
./ip.sh -E

# Full IPv4 details locally without image upload
./ip.sh -4 -f -E -I

# Fast global & AI unlock check (skip regional suite and mail)
./ip.sh -4 -E -R none -S

# Bind to an interface or probe via proxy
./ip.sh -i wg0 -4 -E
./ip.sh -E -x socks5://user:pass@198.51.100.10:1080

# Local file export & JSON parsing
./ip.sh -E -I -o report.json
./ip.sh -4 -E -I -j | jq '{ip: .head.ip, risk: .scores, ai: .unlock.ai}'
```

## Coverage

- **Global**: TikTok, Disney+, Netflix, YouTube Premium, Amazon Prime Video, Spotify, Reddit
- **AI**: ChatGPT, Claude, Gemini, Grok, Meta AI
- **Web Access**: Google Search, Cloudflare WAF, Wikipedia Edit

| Region (`-R`) | Services |
| --- | --- |
| `us` (US/CA/MX) | HBO Max, Hulu, Peacock, Paramount+, Discovery+, AMC+, Sling TV, Fubo TV, Tubi TV, Pluto TV, Philo, BritBox |
| `gb` (GB) | BBC iPlayer, ITVX, Channel 4, Channel 5, Sky / NOW TV, Discovery+, Paramount+, Pluto TV |
| `jp` (JP) | AbemaTV, DMM TV, DMM, Hulu JP, TVer, Lemino, FOD, Telasa, Niconico, Radiko, Rakuten TV JP |
| `tw` (TW) | Bilibili TW, KKTV, LiTV, MyVideo, Hami Video, 4GTV, CatchPlay+, HBO Max, iQIYI |
| `hk` (HK/MO) | Bilibili HK/MO/TW, Viu.com, ViuTV, MyTVSuper, Now TV, TVBAnywhere+, HBO Max, iQIYI |
| `sg` (SG/SEA) | B-Global, MeWatch, Viu.com, CatchPlay+, TVBAnywhere+, HBO Max, iQIYI, Paramount+ |
| `kr` (KR) | Wavve, Tving, KBS, Naver TV, SOOP, iQIYI |
| `eu` (DE/FR/EU) | ZDF, Joyn, Sky DE, Canal+, Molotov, SkyShowtime, ARTE, RaiPlay, HBO Max, Discovery+, Paramount+, Pluto TV |
| `au` (AU/NZ) | Binge, SBS On Demand, ABC iView, 9Now, 10 play, BritBox, Paramount+, HBO Max, TVBAnywhere+ |
| `cn` (CN) | Bilibili CN |

## Requirements

- **Required**: `bash >= 4.0`, `curl`, `jq`
- **Optional** (for DNSBL / FCrDNS / DNS unlock checks): `dig` (`dnsutils` / `bind-utils`), `openssl`

## License

[GNU Affero General Public License v3.0 (AGPL-3.0)](LICENSE)

## Acknowledgments

- Image rendering & hosting: [wsrv.nl](https://wsrv.nl/), [Freeimage.host](https://freeimage.host/), [BeeIMG](https://beeimg.com/), [pomf2.lain.la](https://pomf2.lain.la/)
- Layout reference: [xykt/IPQuality](https://github.com/xykt/IPQuality)
