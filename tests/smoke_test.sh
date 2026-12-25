#!/usr/bin/env bash
# ==============================================================================
# Copyright (c) 2026 Stance-git (https://github.com/Stance-git/ip-quality)
# SPDX-License-Identifier: LicenseRef-Stance-NCSA-NoClaude-1.0
# License: NCSA-NC-1.0 (Share-Alike | Non-Commercial & Ad-Free | No Claude)
# ------------------------------------------------------------------------------
# Smoke & Static Verification Test for ip.sh
# Note: Contains zero private proxy credentials; safe to commit and run in CI.
# ==============================================================================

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
   ! grep -qF "SPDX-License-Identifier: LicenseRef-Stance-NCSA-NoClaude-1.0" <<<"$hdr_top"; then
    echo "FAIL: Missing copyright or SPDX license header in $TARGET!" >&2
    exit 1
fi
if grep -qF "check.place" "$TARGET"; then
    echo "FAIL: Found forbidden third-party endpoint check.place in $TARGET!" >&2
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
