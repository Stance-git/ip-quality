#!/usr/bin/env bash
# Copyright (c) 2026 Stance-git
# SPDX-License-Identifier: AGPL-3.0-only
# Smoke & Static Verification Test for ip.sh
# Note: Contains zero private proxy credentials; safe to commit and run in CI.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET="$SCRIPT_DIR/ip.sh"

echo "[1/6] Checking Bash syntax..."
bash -n "$TARGET"

echo "[2/6] Running ShellCheck (if available)..."
if command -v shellcheck >/dev/null 2>&1; then
    shellcheck -S warning "$TARGET"
    echo "      ShellCheck passed with 0 warnings."
else
    echo "      ShellCheck not installed, skipping."
fi

echo "[3/6] Checking CLI --help (-h)..."
help_out=$("$TARGET" -h)
grep -q "IP QUALITY & STREAMING/AI UNLOCK CHECK SCRIPT" <<<"$help_out"
grep -q "\-R <region>" <<<"$help_out"
grep -q "\.svg" <<<"$help_out"

echo "[4/6] Verifying copyright headers, forbidden domains, credentials and personal paths..."
hdr_top=$(head -n 15 "$TARGET")
if ! grep -qF "Copyright (c) 2026 Stance-git" <<<"$hdr_top" || \
   ! grep -qF "SPDX-License-Identifier: AGPL-3.0-only" <<<"$hdr_top"; then
    echo "FAIL: Missing copyright or SPDX license header in $TARGET!" >&2
    exit 1
fi
if grep -qF "check.place" "$TARGET"; then
    echo "FAIL: Found forbidden third-party endpoint check.place in $TARGET!" >&2
    exit 1
fi
if grep -qiE "duckduckgo|DuckGo|w_ddg" "$TARGET" "$SCRIPT_DIR/README.md" "$SCRIPT_DIR/README_EN.md"; then
    echo "FAIL: Found residual DuckDuckGo/DuckGo reference in $SCRIPT_DIR!" >&2
    exit 1
fi
if grep -v 'user:pass@host:port' "$TARGET" | grep -qE 'socks5h?://[^ "<>]+@'; then
    echo "FAIL: Found hardcoded proxy credentials in $TARGET!" >&2
    exit 1
fi
if grep -qE '/root/|/home/[A-Za-z0-9._-]+/' "$TARGET"; then
    echo "FAIL: Found hardcoded local home path in $TARGET!" >&2
    exit 1
fi

echo "[5/6] Verifying all runtime curl calls use -q and explicit browser User-Agent (-A)..."
if grep -nE '(^|[[:space:](])curl[[:space:]]' "$TARGET" | grep -vE '^[0-9]+:[[:space:]]*#|curl -q -A|command -v curl|install.*curl|apk add.*curl|pacman.*curl|brew install.*curl'; then
    echo "FAIL: Found runtime curl call missing -q or -A in $TARGET!" >&2
    exit 1
fi

echo "[6/6] Verifying 72-column layout & ISO lookup..."
bash -c '
set -euo pipefail
TMP_LIB=$(mktemp)
trap "rm -f \"$TMP_LIB\"" EXIT
sed "\$d" "'"$TARGET"'" >"$TMP_LIB"
# shellcheck disable=SC1090
source "$TMP_LIB"

[[ "$(iso3_to_iso2 IRL)" == "IE" ]] || { echo "FAIL: IRL -> IE"; exit 1; }
[[ "$(iso3_to_iso2 BLR)" == "BY" ]] || { echo "FAIL: BLR -> BY"; exit 1; }
[[ "$(iso3_to_iso2 PRK)" == "KP" ]] || { echo "FAIL: PRK -> KP"; exit 1; }
[[ "$(iso3_to_iso2 AUT)" == "AT" ]] || { echo "FAIL: AUT -> AT"; exit 1; }
[[ "$(iso3_to_iso2 ARE)" == "AE" ]] || { echo "FAIL: ARE -> AE"; exit 1; }
[[ "$(iso3_to_iso2 CHL)" == "CL" ]] || { echo "FAIL: CHL -> CL"; exit 1; }
[[ "$(iso3_to_iso2 EST)" == "EE" ]] || { echo "FAIL: EST -> EE"; exit 1; }
[[ "$(iso3_to_iso2 ISR)" == "IL" ]] || { echo "FAIL: ISR -> IL"; exit 1; }
[[ "$(iso3_to_iso2 ZZZ)" == "" ]]   || { echo "FAIL: ZZZ -> empty"; exit 1; }

[[ "$(country_name_to_iso2 "Homieĺ, Belarus")" == "BY" ]] || { echo "FAIL: Belarus"; exit 1; }
[[ "$(country_name_to_iso2 "Ouro Preto - State of Minas Gerais, Brazil")" == "BR" ]] || { echo "FAIL: Brazil"; exit 1; }
[[ "$(country_name_to_iso2 "Sham Shui Po - Hong Kong")" == "HK" ]] || { echo "FAIL: HK dash"; exit 1; }
[[ "$(country_name_to_iso2 "Singapore 179098")" == "SG" ]] || { echo "FAIL: SG postal"; exit 1; }
[[ "$(country_name_to_iso2 "Yangon, Myanmar (Burma)")" == "MM" ]] || { echo "FAIL: Myanmar (Burma)"; exit 1; }
[[ "$(country_name_to_iso2 "Abidjan, Côte d’Ivoire")" == "CI" ]] || { echo "FAIL: Cote dIvoire"; exit 1; }

sample_anycast_cidrs="1.1.1.0/24
8.8.8.0/24
104.16.0.0/13
2606:4700:4700::/48"
[[ "$(ip_in_cidr_list "8.8.8.8" <<<"$sample_anycast_cidrs")" == "1" ]]               || { echo "FAIL: 8.8.8.8 CIDR match"; exit 1; }
[[ "$(ip_in_cidr_list "104.16.132.229" <<<"$sample_anycast_cidrs")" == "1" ]]        || { echo "FAIL: 104.16/13 CIDR match"; exit 1; }
[[ "$(ip_in_cidr_list "5.196.83.10" <<<"$sample_anycast_cidrs")" == "0" ]]           || { echo "FAIL: OVH unicast must not match"; exit 1; }
[[ "$(ip_in_cidr_list "2606:4700:4700::1111" <<<"$sample_anycast_cidrs")" == "1" ]]  || { echo "FAIL: IPv6 anycast CIDR match"; exit 1; }
[[ "$(ip_in_cidr_list "2001:41d0:2:966b::1" <<<"$sample_anycast_cidrs")" == "0" ]]   || { echo "FAIL: OVH IPv6 unicast must not match"; exit 1; }
[[ "$(build_cymru_origin_qname "5.196.83.10")" == "10.83.196.5.origin.asn.cymru.com" ]] || { echo "FAIL: Cymru v4 qname"; exit 1; }
[[ "$(build_cymru_origin_qname "2001:41d0:2:966b::1")" == "1.0.0.0.0.0.0.0.0.0.0.0.0.0.0.0.b.6.6.9.2.0.0.0.0.d.1.4.1.0.0.2.origin6.asn.cymru.com" ]] || { echo "FAIL: Cymru v6 qname"; exit 1; }
[[ "$(resolve_consensus_geo_cc "US" "FR" "BE" "FR" "FR")" == "FR" ]]                 || { echo "FAIL: GeoIP consensus vote"; exit 1; }
[[ "$(resolve_is_native_ip "FR" "FR" "FR" "ALLOCATED PA FR-OVH" "0")" == "1" ]]      || { echo "FAIL: OVH FR must be native"; exit 1; }
[[ "$(resolve_is_native_ip "US" "US" "US" "ALLOCATED GOGL" "1")" == "0" ]]           || { echo "FAIL: BGP Anycast must be broadcast"; exit 1; }
[[ "$(resolve_is_native_ip "FR" "FR" "FR" "ASSIGNED ANYCAST" "0")" == "0" ]]         || { echo "FAIL: RIR ANYCAST must be broadcast"; exit 1; }
[[ "$(resolve_is_native_ip "HK" "US" "US" "ALLOCATED PA" "0")" == "0" ]]             || { echo "FAIL: cross-country BGP broadcast"; exit 1; }
[[ "$(resolve_is_native_ip "JP" "HK" "SG" "ALLOCATED PA" "0")" == "0" ]]             || { echo "FAIL: subnet country mismatch"; exit 1; }
[[ "$(resolve_is_native_ip "GB" "US" "GB" "ASSIGNED PA EXAMPLE-GB-SUB" "0")" == "1" ]] || { echo "FAIL: US LIR assigning GB RIPE subnet in GB must be native"; exit 1; }
[[ "$(resolve_is_native_ip "DE" "GB" "FR" "ASSIGNED PA" "0")" == "0" ]]              || { echo "FAIL: child subnet country mismatch must be broadcast"; exit 1; }
[[ "$(resolve_is_native_ip "HK" "US" "" "ALLOCATED PA" "0")" == "0" ]]               || { echo "FAIL: parent country mismatch without child subnet must be broadcast"; exit 1; }

# Verify Google Search & Cloudflare WAF passive classifiers and quorum logic
TMP_WH=$(mktemp)
TMP_WB=$(mktemp)
printf "HTTP/1.1 200 Connection established\r\nLocation: http://evil-proxy.local/sorry/\r\n\r\nHTTP/2 200 \r\nserver: gws\r\n\r\n" >"$TMP_WH"
printf "<!DOCTYPE html><html lang=\"en-GB\"><head><title>Google Search</title></head><body><meta content=\"0;url=/httpservice/retry/enablejs?sei=abc\" http-equiv=\"refresh\"></body></html>" >"$TMP_WB"
[[ "$(classify_google_web_response "200" "$TMP_WH" "$TMP_WB")" == "pass|GB|http_200" ]] || { echo "FAIL: Google enablejs en-GB"; exit 1; }

printf "HTTP/2 200 \r\nserver: gws\r\n\r\n" >"$TMP_WH"
printf "<html><head><title>Google</title><script>if(a.pathname.indexOf(\"/sorry/index\")>-1)reload();</script></head><body><div class=\"uU7dJb O3yKUb\">United States</div></body></html>" >"$TMP_WB"
[[ "$(classify_google_web_response "200" "$TMP_WH" "$TMP_WB")" == "pass|US|http_200" ]] || { echo "FAIL: Google JS /sorry/index false-positive guard"; exit 1; }

printf "HTTP/2 302 \r\nlocation: https://www.google.com/sorry/index?continue=https://www.google.com/search\r\n\r\n" >"$TMP_WH"
: >"$TMP_WB"
[[ "$(classify_google_web_response "302" "$TMP_WH" "$TMP_WB")" == "captcha||google_sorry" ]] || { echo "FAIL: Google 302 /sorry/"; exit 1; }

printf "HTTP/2 302 \r\nlocation: https://www.google.cn/\r\n\r\n" >"$TMP_WH"
: >"$TMP_WB"
[[ "$(classify_google_web_response "302" "$TMP_WH" "$TMP_WB")" == "cn|CN|google_cn" ]] || { echo "FAIL: Google CN redirect"; exit 1; }

printf "HTTP/1.1 200 OK\r\nServer: nginx\r\n\r\n" >"$TMP_WH"
printf "<html><body>Welcome to Hotel Wi-Fi Login Portal</body></html>" >"$TMP_WB"
[[ "$(classify_google_web_response "200" "$TMP_WH" "$TMP_WB")" == "bad||http_200" ]] || { echo "FAIL: Google captive portal 200 guard"; exit 1; }

printf "HTTP/2 403 \r\nserver: cloudflare\r\ncf-mitigated: challenge\r\ncf-ray: 89abcdef-LHR\r\n\r\n" >"$TMP_WH"
printf "<html><head><title>Just a moment...</title></head></html>" >"$TMP_WB"
[[ "$(classify_cf_waf_response "403" "$TMP_WH" "$TMP_WB")" == "challenge|LHR|cf_mitigated" ]] || { echo "FAIL: CF cf-mitigated challenge"; exit 1; }

printf "HTTP/2 200 \r\nserver: cloudflare\r\ncf-ray: 89abcdef-HKG\r\n\r\n" >"$TMP_WH"
printf "<html><head><title>Online Courses | Udemy</title></head><body><script src=\"/cdn-cgi/challenge-platform/scripts/jsd/main.js\"></script><div class=\"cf-turnstile\"></div></body></html>" >"$TMP_WB"
[[ "$(classify_cf_waf_response "200" "$TMP_WH" "$TMP_WB")" == "pass|HKG|http_200" ]] || { echo "FAIL: CF 200 with jsd/precursor beacon must pass"; exit 1; }

printf "HTTP/2 403 \r\nserver: cloudflare\r\ncf-ray: 89abcdef-ICN\r\n\r\n" >"$TMP_WH"
printf "error code: 1006" >"$TMP_WB"
[[ "$(classify_cf_waf_response "403" "$TMP_WH" "$TMP_WB")" == "block|ICN|cf_block_403" ]] || { echo "FAIL: CF plain error code: 1006 block"; exit 1; }

printf "HTTP/2 403 \r\nserver: cloudflare\r\ncf-ray: 89abcdef-LAX\r\n\r\n" >"$TMP_WH"
printf "<html><head><title>Attention Required! | Cloudflare</title></head><body><h1>Sorry, you have been blocked</h1><script src=\"/cdn-cgi/challenge-platform/scripts/precursor/main.js\"></script></body></html>" >"$TMP_WB"
[[ "$(classify_cf_waf_response "403" "$TMP_WH" "$TMP_WB")" == "block|LAX|cf_block_403" ]] || { echo "FAIL: CF Attention Required blocked HTML with precursor beacon"; exit 1; }

printf "HTTP/2 403 \r\nserver: cloudflare\r\ncf-ray: 89abcdef-ORD\r\n\r\n" >"$TMP_WH"
printf "<html><head><title>Attention Required! | Cloudflare</title></head><body>Please complete the security check</body></html>" >"$TMP_WB"
[[ "$(classify_cf_waf_response "403" "$TMP_WH" "$TMP_WB")" == "challenge|ORD|cf_challenge_403" ]] || { echo "FAIL: CF Attention Required interstitial without hard block"; exit 1; }

printf "HTTP/2 301 \r\nserver: cloudflare\r\nlocation: https://www.example.com/\r\ncf-ray: 89abcdef-SIN\r\n\r\n" >"$TMP_WH"
: >"$TMP_WB"
[[ "$(classify_cf_waf_response "301" "$TMP_WH" "$TMP_WB")" == "err|SIN|http_301" ]] || { echo "FAIL: CF unfollowed 301 edge redirect must abstain (err)"; exit 1; }

printf "HTTP/2 503 \r\nserver: cloudflare\r\ncf-ray: 89abcdef-SIN\r\n\r\n" >"$TMP_WH"
printf "<html><body>503 Upstream Service Temporarily Unavailable</body></html>" >"$TMP_WB"
[[ "$(classify_cf_waf_response "503" "$TMP_WH" "$TMP_WB")" == "err|SIN|http_503" ]] || { echo "FAIL: CF origin 503 must not be challenge"; exit 1; }
rm -f "$TMP_WH" "$TMP_WB"

[[ "$(aggregate_cf_waf_quorum "GB" "LHR" "err||http_000" "err||http_000" "err||http_000")" == "bad|||http_000" ]] || { echo "FAIL: CF trace-only fake-pass guard"; exit 1; }
[[ "$(aggregate_cf_waf_quorum "GB" "LHR" "pass|LHR|http_200" "pass|LHR|http_200" "challenge|LHR|cf_mitigated")" == "pass|GB||LHR" ]] || { echo "FAIL: CF 2/3 pass single-site JA3 guard"; exit 1; }
[[ "$(aggregate_cf_waf_quorum "GB" "LHR" "pass|LHR|http_200" "challenge|LHR|cf_mitigated" "challenge|LHR|cf_mitigated")" == "captcha|GB||LHR" ]] || { echo "FAIL: CF 2/3 challenge quorum"; exit 1; }
[[ "$(aggregate_cf_waf_quorum "KR" "ICN" "pass|ICN|http_200" "challenge|ICN|cf_mitigated" "block|ICN|cf_block_403")" == "captcha|KR||ICN" ]] || { echo "FAIL: CF mixed challenge+block quorum"; exit 1; }
[[ "$(aggregate_cf_waf_quorum "KR" "ICN" "pass|ICN|http_200" "block|ICN|cf_block_403" "err||http_000")" == "captcha|KR||ICN" ]] || { echo "FAIL: CF 1-block 1-pass 1-err conservative captcha"; exit 1; }
[[ "$(aggregate_cf_waf_quorum "US" "DFW" "pass|DFW|http_200" "pass|DFW|http_200" "pass|DFW|http_200" "pass|DFW|http_200" "challenge|DFW|cf_mitigated")" == "pass|US||DFW" ]] || { echo "FAIL: CF 5-zone 1/5 single-site drift must pass"; exit 1; }
[[ "$(aggregate_cf_waf_quorum "US" "LAX" "challenge|LAX|cf_mitigated" "challenge|LAX|cf_mitigated" "pass|LAX|http_200" "pass|LAX|http_200" "pass|LAX|http_200")" == "captcha|US||LAX" ]] || { echo "FAIL: CF 5-zone >=2/5 challenge threshold"; exit 1; }
[[ "$UA_CHROME" == *"Chrome/159.0.0.0"* && "$SEC_CH_UA_FULL_VERSION" == "159.0.8154.117" && "$SEC_CH_UA_FULL_VERSION_LIST" == *"159.0.8154.117"* ]] || { echo "FAIL: Chrome 159 UA & full-version client-hint watermark"; exit 1; }

fit40=$(_fit_spinner_prefix "[203.0.*.*]# 正在检测邮局连通性及 DNSBL 黑名单 ..." 32)
(( $(display_width "$fit40") <= 32 )) || { echo "FAIL: _fit_spinner_prefix width > 32"; exit 1; }
if command -v python3 >/dev/null 2>&1; then
    python3 - "$TMP_LIB" <<'"'"'PY'"'"'
import os, pty, fcntl, termios, struct, select, subprocess, sys, time
lib_path = sys.argv[1]
master, slave = pty.openpty()
fcntl.ioctl(slave, termios.TIOCSWINSZ, struct.pack("HHHH", 24, 40, 0, 0))
cmd = [
    "bash", "-c",
    f"source {lib_path!r}; "
    "start_spinner \"203.0.*.*\" \"正在检测邮局连通性及 DNSBL 黑名单 ...\" 82; "
    "(sleep 0.35) & wait; stop_spinner; echo DONE_OK"
]
p = subprocess.Popen(cmd, stdin=slave, stdout=slave, stderr=slave, close_fds=True)
os.close(slave)
buf = b""
deadline = time.time() + 4.0
while time.time() < deadline:
    r, _, _ = select.select([master], [], [], 0.1)
    if r:
        try:
            c = os.read(master, 4096)
            if not c:
                break
            buf += c
        except OSError:
            break
    if p.poll() is not None:
        while True:
            r2, _, _ = select.select([master], [], [], 0.05)
            if not r2:
                break
            try:
                c2 = os.read(master, 4096)
                if not c2:
                    break
                buf += c2
            except OSError:
                break
        break
os.close(master)
if p.returncode is None:
    try:
        p.wait(timeout=1.0)
    except subprocess.TimeoutExpired:
        p.kill()
assert p.returncode == 0, f"PTY spinner test timed out or failed: rc={p.returncode}"
txt = buf.decode("utf-8", "replace")
assert "DONE_OK" in txt, f"Missing DONE_OK in {txt!r}"
assert "\x1b[?7l" in txt and "\x1b[?7h" in txt, f"Missing DEC auto-wrap escape in {txt!r}"
assert "\n" not in txt.split("DONE_OK")[0], f"Spinner wrapped onto newline: {txt!r}"
PY
fi

# Verify 7-DB Atomic City/Region/Postal/Coords/Timezone Consensus & RFC 8805 Geofeed / PTR tie-break
kc_candidates="ipinfo|1.4|US|Missouri|Kansas City|64106|39.0997|-94.5786|America/Chicago||
ipregistry|1.3|US|Missouri|Kansas City|64106|39.0997|-94.5786|America/Chicago||
ippure|1.2|US|Missouri|Kansas City|64106|39.0997|-94.5786|America/Chicago||
ipforai|1.0|US|Washington|Seattle|98101|47.6061|-122.333|America/Los_Angeles|华盛顿州|西雅图"
[[ "$(resolve_consensus_geo_tuple "US" "" "" "cn" <<<"$kc_candidates")" == "密苏里州|堪萨斯城|64106|39.0997|-94.5786|America/Chicago" ]] || { echo "FAIL: Kansas City CN consensus"; exit 1; }
[[ "$(resolve_consensus_geo_tuple "US" "" "" "en" <<<"$kc_candidates")" == "Missouri|Kansas City|64106|39.0997|-94.5786|America/Chicago" ]] || { echo "FAIL: Kansas City EN consensus"; exit 1; }

sample_gf="# RFC 8805 Geofeed
65.110.0.0/16,US,US-WA,Seattle,98101
65.110.45.0/24,US,US-MO,Kansas City,64106"
[[ "$(resolve_rfc8805_geofeed_entry "65.110.45.10" <<<"$sample_gf")" == "US|MO|Kansas City|64106" ]] || { echo "FAIL: RFC 8805 Geofeed LPM"; exit 1; }

# Verify Meta AI real-browser GraphQL classifier & CN/crawler false-positive guards
_meta_rsc_ok='\''e5:{\"isAllowed\":true,\"blockReason\":null,\"tosRegion\":\"ROW\"}'\''
_meta_rsc_qid='\''\"preloads\":{\"{\\\"queryId\\\":\\\"d5ff0463f8b75bb1fef52160099fcd8c\\\",\\\"variables\\\":{}}\":{\"variables\":{},\"promise\":\"$@bf\",\"persist\":false}},\"serverParamsMap\":{\"EctoLoggedOutSettingsMenuQuery\":{}}'\''
_meta_gql_geo='\''{"errors":[{"message":"Unexpected error.","path":["viewer","tosRegion"],"extensions":{"code":"INTERNAL_SERVER_ERROR","cause":"geo_restricted"}}],"data":{"viewer":{"__typename":"LoggedOutViewerContext","id":null,"tosRegion":null}}}'\''
_meta_gql_uk='\''{"data":{"viewer":{"__typename":"LoggedOutViewerContext","id":null,"tosRegion":"UK"}}}'\''
_meta_gql_row='\''{"data":{"viewer":{"__typename":"LoggedOutViewerContext","id":null,"tosRegion":"ROW"}}}'\''
[[ "$(extract_meta_ai_settings_query_id "$_meta_rsc_qid")" == "d5ff0463f8b75bb1fef52160099fcd8c" ]] || { echo "FAIL: extract_meta_ai_settings_query_id"; exit 1; }
[[ "$(classify_meta_ai_probe 4 native CN 200 "$_meta_gql_geo" 200 "$_meta_rsc_ok")" == "cn|CN||CN" ]] || { echo "FAIL: Meta AI CN geo_restricted must override Twitterbot isAllowed:true"; exit 1; }
[[ "$(classify_meta_ai_probe 4 native RU 200 "$_meta_gql_geo" 200 "$_meta_rsc_ok")" == "no|RU||RU" ]] || { echo "FAIL: Meta AI RU geo_restricted"; exit 1; }
[[ "$(classify_meta_ai_probe 4 native GB 200 "$_meta_gql_uk" 200 "$_meta_rsc_ok")" == "yes|GB|native|GB" ]] || { echo "FAIL: Meta AI UK allow"; exit 1; }
[[ "$(classify_meta_ai_probe 4 native HK 200 "$_meta_gql_row" 200 "$_meta_rsc_ok")" == "yes|HK|native|HK" ]] || { echo "FAIL: Meta AI HK ROW allow"; exit 1; }
[[ "$(classify_meta_ai_probe 4 dns CN 200 "$_meta_gql_row" 200 "$_meta_rsc_ok")" == "yes||dns|" ]] || { echo "FAIL: Meta AI DNS-unlock over CN IG must not stamp CN"; exit 1; }
[[ "$(classify_meta_ai_probe 4 dns CN 200 "$_meta_gql_uk" 200 "$_meta_rsc_ok")" == "yes|GB|dns|GB" ]] || { echo "FAIL: Meta AI DNS-unlock UK over CN IG"; exit 1; }
[[ "$(classify_meta_ai_probe 4 native CN 403 "" 200 "$_meta_rsc_ok")" == "cn|CN||CN" ]] || { echo "FAIL: Meta AI fallback must not let crawler SSR override CN"; exit 1; }
[[ "$(classify_meta_ai_probe 4 native RU 403 "" 200 "$_meta_rsc_ok")" == "no|RU||RU" ]] || { echo "FAIL: Meta AI fallback must not let crawler SSR override RU"; exit 1; }
[[ "$(classify_meta_ai_probe 4 native US 403 "" 200 "$_meta_rsc_ok")" == "yes|US|native|US" ]] || { echo "FAIL: Meta AI fallback US allow"; exit 1; }
[[ "$(classify_meta_ai_probe 4 native US 429 "" 200 "$_meta_rsc_ok")" == "limited|US||US" ]] || { echo "FAIL: Meta AI GraphQL 429 limited"; exit 1; }
[[ "$(classify_meta_ai_probe 6 native "" 000 "" 000 "")" == "noipv6|||" ]] || { echo "FAIL: Meta AI IPv6 unreachable noipv6"; exit 1; }

# Verify Amazon Prime Video classifier (DVWebNode/Fogg ATVServiceRestricted, CloudFront 503, WAF/CAPTCHA, territories)
TMP_PVH=$(mktemp)
TMP_PVB=$(mktemp)
printf "HTTP/2 200 \r\ncontent-type: text/html;charset=UTF-8\r\n\r\n" >"$TMP_PVH"
printf "<script>DVWebNode.pageType=\x27ATVHome\x27;</script><script id=\"dv-web-global-store-data\" type=\"application/json\">{\"RequestContext\":{\"recordTerritory\":\"GB\",\"currentTerritory\":\"GB\"}}</script>" >"$TMP_PVB"
[[ "$(classify_amazon_pv_response 4 native 200 "https://www.primevideo.com/" "$TMP_PVH" "$TMP_PVB")" == "yes|GB|native|http_200" ]] || { echo "FAIL: Amazon PV GB storefront 200"; exit 1; }
[[ "$(classify_amazon_pv_response 4 dns 200 "https://www.primevideo.com/help?next=/servicerestricted" "$TMP_PVH" "$TMP_PVB")" == "yes|GB|dns|http_200" ]] || { echo "FAIL: Amazon PV query /servicerestricted false-positive guard"; exit 1; }
[[ "$(classify_amazon_pv_response 4 native 200 "https://www.primevideo.com/region/eu/ServiceRestricted?ref=atv" "$TMP_PVH" "$TMP_PVB")" == "no|GB||service_restricted" ]] || { echo "FAIL: Amazon PV /ServiceRestricted route must block despite currentTerritory"; exit 1; }

printf "<script>DVWebNode.pageType=\x27ATVServiceRestricted\x27;DVWebNode.subPageType=\x27ServiceRestricted\x27;</script><script type=\"application/json\">{\"route\":{\"name\":\"service-restricted-roadblock\"},\"RequestContext\":{\"path\":\"/hp/video/servicerestricted\",\"currentTerritory\":\"VN\"}}</script>" >"$TMP_PVB"
[[ "$(classify_amazon_pv_response 4 native 200 "https://www.primevideo.com/" "$TMP_PVH" "$TMP_PVB")" == "no|VN||service_restricted" ]] || { echo "FAIL: Amazon PV inline ATVServiceRestricted VN"; exit 1; }

printf "<script>DVWebNode.pageType=\x27ATVServiceRestricted\x27;</script><script type=\"application/json\">{\"RequestContext\":{\"currentTerritory\":\"CN\"}}</script>" >"$TMP_PVB"
[[ "$(classify_amazon_pv_response 4 native 200 "https://www.primevideo.com/servicerestricted" "$TMP_PVH" "$TMP_PVB")" == "cn|CN||service_restricted" ]] || { echo "FAIL: Amazon PV ATVServiceRestricted CN"; exit 1; }

printf "{\"isServiceRestricted\":true,\"currentTerritory\":\"RU\"}" >"$TMP_PVB"
[[ "$(classify_amazon_pv_response 4 native 200 "https://www.primevideo.com/" "$TMP_PVH" "$TMP_PVB")" == "no|RU||service_restricted" ]] || { echo "FAIL: Amazon PV legacy isServiceRestricted:true"; exit 1; }

printf "{\\\"isServiceRestricted\\\": false, \\\"currentTerritory\\\": \\\"uk\\\"}" >"$TMP_PVB"
[[ "$(classify_amazon_pv_response 4 native 200 "https://www.primevideo.com/" "$TMP_PVH" "$TMP_PVB")" == "yes|GB|native|http_200" ]] || { echo "FAIL: Amazon PV escaped currentTerritory UK->GB"; exit 1; }

printf "{\"RequestContext\":{\"currentTerritory\":\"RU\"}}" >"$TMP_PVB"
[[ "$(classify_amazon_pv_response 4 native 200 "https://www.primevideo.com/" "$TMP_PVH" "$TMP_PVB")" == "no|RU||restricted_territory" ]] || { echo "FAIL: Amazon PV suspended territory RU guard"; exit 1; }

printf "{\"RequestContext\":{\"currentTerritory\":\"CN\"}}" >"$TMP_PVB"
[[ "$(classify_amazon_pv_response 4 native 200 "https://www.primevideo.com/" "$TMP_PVH" "$TMP_PVB")" == "cn|CN||restricted_territory" ]] || { echo "FAIL: Amazon PV restricted territory CN guard"; exit 1; }

printf "HTTP/2 503 \r\nx-cache: Error from cloudfront\r\n\r\n" >"$TMP_PVH"
printf "<html><head><title>Website Temporarily Unavailable</title></head><body></body></html>" >"$TMP_PVB"
[[ "$(classify_amazon_pv_response 4 native 503 "https://www.primevideo.com/" "$TMP_PVH" "$TMP_PVB")" == "bad|||http_503" ]] || { echo "FAIL: Amazon PV CloudFront 503 must be bad, not no"; exit 1; }

printf "HTTP/2 200 \r\n\r\n" >"$TMP_PVH"
printf "<html><body>To discuss automated access to Amazon data please contact api-services-support@amazon.com</body></html>" >"$TMP_PVB"
[[ "$(classify_amazon_pv_response 4 native 200 "https://www.primevideo.com/errors/validateCaptcha" "$TMP_PVH" "$TMP_PVB")" == "captcha|||amazon_waf" ]] || { echo "FAIL: Amazon PV bot validateCaptcha"; exit 1; }

printf "HTTP/2 202 \r\nx-amzn-waf-action: challenge\r\n\r\n" >"$TMP_PVH"
printf "<html><script>window.gokuProps={};</script></html>" >"$TMP_PVB"
[[ "$(classify_amazon_pv_response 4 native 202 "https://www.primevideo.com/" "$TMP_PVH" "$TMP_PVB")" == "captcha|||amazon_waf" ]] || { echo "FAIL: Amazon PV AWS WAF 202 challenge"; exit 1; }

printf "HTTP/2 403 \r\nx-amzn-waf-action: block\r\n\r\n" >"$TMP_PVH"
printf "Request blocked" >"$TMP_PVB"
[[ "$(classify_amazon_pv_response 4 native 403 "https://www.primevideo.com/" "$TMP_PVH" "$TMP_PVB")" == "no|||http_403" ]] || { echo "FAIL: Amazon PV AWS WAF 403 block"; exit 1; }

printf "HTTP/1.1 200 OK\r\n\r\n" >"$TMP_PVH"
printf "<html><body>Hotel Wi-Fi Login</body></html>" >"$TMP_PVB"
[[ "$(classify_amazon_pv_response 4 native 200 "http://portal.hotel.local/login" "$TMP_PVH" "$TMP_PVB")" == "bad|||offsite_redirect" ]] || { echo "FAIL: Amazon PV captive portal offsite guard"; exit 1; }
[[ "$(classify_amazon_pv_response 4 native 000 "" "$TMP_PVH" "$TMP_PVB")" == "bad|||http_000" ]] || { echo "FAIL: Amazon PV v4 000 network error"; exit 1; }
[[ "$(classify_amazon_pv_response 6 native 000 "" "$TMP_PVH" "$TMP_PVB")" == "noipv6|||http_000" ]] || { echo "FAIL: Amazon PV v6 000 noipv6"; exit 1; }
rm -f "$TMP_PVH" "$TMP_PVB"

for lc in cn en; do
    LANG_CODE="$lc"
    init_lang
    sample=$(
        head_lbl="${L[head_title]}"
        ip6_full="2001:0db8:85a3:0000:0000:8a2e:0370:7334"
        if (($(display_width "${head_lbl}${ip6_full} (IPv6)") > 72)); then
            head_lbl="${L[head_title_short]}"
        fi
        center_line_72 "${Font_B}${head_lbl}${Font_Cyan}${ip6_full} (IPv6)${Font_Suffix}"
        center_line_72 "${L[head_time]}  ${L[head_ver]}"
        [[ -n "${PROJECT_URL:-}" ]] && center_line_72 "${L[head_repo_lbl]}${Font_Cyan}${PROJECT_URL}${Font_Suffix}"
        print_section_header "${L[s1_title]}"
        print_s1_wrapped "${L[s1_org]}" "Republican Unitary Telecommunication Enterprise Beltelecom Joint Stock Company" "$Font_Green"
        print_s1_wrapped "${L[s1_l2]}" "177.152.*.*/20" "$Font_Green"
        print_s1_wrapped "" "Companhia Itabirana Telecomunicações Ltda (一级分配/LACNIC)" "$Font_Green"
        print_s1_wrapped "${L[s1_ggeo]}" "[BR] Ouro Preto - State of Minas Gerais, Federative Republic of Brazil" "$Font_Green"
        print_s1_wrapped "${L[s1_mgeo]}" "[BR]$(iso2_to_display_name BR)" "$Font_Green"
        print_section_header "${L[s3_title]}"
        render_score_bar "IPPure" "0" 0 25 55 100 8 "${L[r_vlow]}"
        render_score_bar "Scamalytics" "100" 100 20 60 100 13 "${L[r_vhigh]}"
        print_section_header "${L[s6_title]}"
        if [[ "$lc" == "en" ]]; then
            printf "${Font_Cyan}%s${Font_Yellow}Generic/Dynamic PTR (FCrDNS OK, spam risk)${Font_Suffix}\n" "${L[s6_rdns]}"
        fi
    )
    while IFS= read -r ln; do
        w=$(display_width "$ln")
        if ((w > 72)); then
            echo "FAIL [$lc]: line width $w > 72: $(clean_ansi "$ln")" >&2
            exit 1
        fi
    done <<<"$sample"
done
'

echo "All smoke checks passed!"
