#!/usr/bin/env bash
# Smoke & Static Verification Test for ip.sh
# Note: Contains zero private proxy credentials; safe to commit and run in CI.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET="$SCRIPT_DIR/ip.sh"

echo "[1/5] Checking Bash syntax..."
bash -n "$TARGET"

echo "[2/5] Running ShellCheck (if available)..."
if command -v shellcheck >/dev/null 2>&1; then
    shellcheck -S warning "$TARGET"
    echo "      ShellCheck passed with 0 warnings."
else
    echo "      ShellCheck not installed, skipping."
fi

echo "[3/5] Checking CLI --help (-h)..."
help_out=$("$TARGET" -h)
grep -q "IP QUALITY & STREAMING/AI UNLOCK CHECK SCRIPT" <<<"$help_out"
grep -q "\-R <region>" <<<"$help_out"
grep -q "\.svg" <<<"$help_out"

echo "[4/5] Verifying absence of hardcoded credentials and personal paths..."
if grep -v 'user:pass@host:port' "$TARGET" | grep -qE 'socks5h?://[^ "<>]+@'; then
    echo "FAIL: Found hardcoded proxy credentials in $TARGET!" >&2
    exit 1
fi
if grep -qE '/root/|/home/[A-Za-z0-9._-]+/' "$TARGET"; then
    echo "FAIL: Found hardcoded local home path in $TARGET!" >&2
    exit 1
fi

echo "[5/5] Verifying all runtime curl calls use -q (~/.curlrc isolation)..."
if grep -nE '(^|[[:space:](])curl[[:space:]]' "$TARGET" | grep -vE '^[0-9]+:[[:space:]]*#|curl -q|command -v curl|install.*curl|apk add.*curl|pacman.*curl|brew install.*curl'; then
    echo "FAIL: Found runtime curl call missing -q in $TARGET!" >&2
    exit 1
fi

echo "All smoke checks passed!"
