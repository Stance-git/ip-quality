# IP Quality Check (`ip.sh`)

[简体中文](README.md) | English

A fast, concurrent, ad-free Bash script for IPv4/IPv6 IP quality analysis, authoritative RIR/BGP history lookup, streaming & AI unlock verification, email reputation checks, and automatic PNG report sharing.

## Features

- **Authoritative RIR & BGP Metadata**: Queries RIPE NCC (`stat.ripe.net`), 5-RIR RDAP (ARIN/RIPE/APNIC/LACNIC/AFRINIC), and ASN DNS mirrors directly for ASN, org, prefix assignment, IP lease platforms (`IPXO`, `LARUS`, `InterLIR`, etc.), Native vs. Broadcast status, and BGP routing history.
- **Multi-Source Risk Cross-Validation**: Aggregates IPPure, IPForAI (IP2Proxy PX12), ipregistry, Scamalytics, IPWHOIS, IPinfo, IPQuery, ip-api, and IPLark with cross-database voting for residential/hosting classification, 0–100 risk scores, and proxy/VPN/Tor/abuse factors.
- **Google Real-Time Geo**: Reads Google's internal SWML IP location via Gemini `K4WWud` RPC (flags CN misrouting).
- **Global, AI & Smart Regional Unlock**: Tests 7 global platforms, 5 AI services, and auto-selected regional streaming suites based on detected country (with Native vs. DNS unlock detection).
- **Email Deliverability & Reputation**: Runs real ESMTP Port 25 handshakes (`curl smtp://` with `/dev/tcp` fallback, compatible with local `:25` listeners and SOCKS5 proxies) across 10 major MX providers, FCrDNS validation (without exposing raw PTR hostnames), Spamhaus authoritative NS, MXToolbox, Blocklist.de, StopForumSpam, and 36 DNSBLs.
- **Zero-Dependency Lossless Report Image & Exports**: Built-in dark-theme renderer automatically converts per-stack reports to lossless PNG via [wsrv.nl](https://wsrv.nl/) and uploads them to permanent uncompressed image hosts ([Freeimage.host](https://freeimage.host/) primary, with [BeeIMG](https://beeimg.com/) and [pomf2.lain.la](https://pomf2.lain.la/) failover) with zero local residue (disable with `-I`); also supports dual-stack SOCKS5 proxies, masked IPs by default, JSON stdout (`-j`), and local `.txt`/`.ansi`/`.json`/`.svg` exports.

## Quick Start

```bash
# Run directly
bash <(curl -fsSL https://raw.githubusercontent.com/Stance-git/ip-quality/main/ip.sh)

# Or clone and run locally
git clone https://github.com/Stance-git/ip-quality.git
cd ip-quality && chmod +x ip.sh
./ip.sh
```

## Options

| Option | Description |
| --- | --- |
| `-4` / `-6` | Test IPv4 only / IPv6 only (default: both) |
| `-f` | Show full IP addresses (default: masked) |
| `-i <iface\|ip>` | Bind to a specific network interface or source IP (bypasses env proxies & `.curlrc`) |
| `-x <proxy_url>` | Use an HTTP/HTTPS/SOCKS5 proxy (e.g. `socks5://user:pass@host:port`) |
| `-l <cn\|en>` | Report language (`cn` default, or `en`) |
| `-E` | Shortcut for English output (`-l en`) |
| `-R <region>` | Regional streaming suite: `auto` (default), `us`, `gb`, `jp`, `tw`, `hk`, `sg`, `kr`, `eu`, `au`, `cn`, `none` |
| `-S` | Skip Port 25 SMTP, FCrDNS, and DNSBL checks |
| `-I`, `--no-img` | Disable automatic report image generation & upload (enabled by default) |
| `-j` | Output structured JSON to stdout |
| `-o <filepath>` | Save report as `.txt`, `.ansi`, `.json`, or `.svg` (dual-stack SVG saves `*_v4.svg` & `*_v6.svg`) |
| `-n` / `-y` | Skip dependency check / Auto-install missing dependencies |
| `-h` | Show help message |

## Examples

```bash
# Default dual-stack check (masked IP, auto regional unlock, PNG image upload)
./ip.sh -E

# IPv4 only with full IP displayed
./ip.sh -4 -f -E

# Probe a dual-stack SOCKS5 proxy
./ip.sh -E -x socks5://user:pass@198.51.100.10:1080

# Force Japan regional streaming suite without uploading report image
./ip.sh -4 -E -R jp -I

# Export dark-theme SVG locally only
./ip.sh -4 -E -I -o report.svg

# Output JSON for automation
./ip.sh -4 -I -j | jq .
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
