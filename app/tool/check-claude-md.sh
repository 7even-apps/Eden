#!/usr/bin/env bash
# check-claude-md.sh — anti-drift guard for THIS repo's CLAUDE.md.
#
# Compares what CLAUDE.md CLAIMS against what the code actually says. That
# direction is the point: a guard that only asserts "the code still has X" passes
# happily while the doc rots — which is exactly what happened across this monorepo
# (the versioned CLAUDE.md claimed 5/19 migrations when there were 6/22, and "6
# roles" when there were 7, for weeks, with a green guard).
#
# Exit 0 = doc and code agree. Exit 1 = drift; fix one side or the other.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DOC="${ROOT}/CLAUDE.md"
FAIL=0
PASS_COUNT=0

pass() { printf "  [PASS] %s\n" "$1"; PASS_COUNT=$((PASS_COUNT + 1)); }
fail() { printf "  [FAIL] %s\n" "$1" >&2; FAIL=1; }

# check_claim <label> <value-read-from-code> <what to grep for in CLAUDE.md>
# The third argument is a literal string; it is what the doc must contain for the
# claim to count as present and correct.
check_claim() {
    local label="$1" from_code="$2" needle="$3"
    if [[ -z "$from_code" ]]; then
        fail "${label}: could not read the value from the code (the check itself is broken)"
        return
    fi
    # Whitespace-insensitive on purpose: the two web repos run prettier on .md in a
    # pre-commit hook, and it pads markdown table cells. A guard that breaks when the
    # repo's own formatter runs is a guard people delete.
    # Matched against a here-string, not `tr < DOC | grep -q`: grep -q exits on the first hit,
    # tr dies of SIGPIPE, and under pipefail a claim that IS in the doc reads as missing.
    if grep -qF -- "$(printf '%s' "$needle" | tr -s ' ')" <<< "$DOC_SQUEEZED"; then
        pass "${label} (${from_code})"
    else
        fail "${label}: code says '${from_code}', but CLAUDE.md does not state it"
    fi
}

if [[ ! -f "$DOC" ]]; then
    echo "==> FAIL: no CLAUDE.md at ${DOC}" >&2
    exit 1
fi
DOC_SQUEEZED="$(tr -s ' ' < "$DOC")"

echo "==> Anti-drift guard: CLAUDE.md vs code"

BUNDLE=$(grep -m1 -oE 'applicationId = "[^"]+"' "${ROOT}/android/app/build.gradle.kts" | sed 's/.*"\(.*\)"/\1/')
GATE=$(grep -oE "coverage.sh --check [0-9]+" "${ROOT}/../.github/workflows/app.yml" | grep -oE "[0-9]+$" | head -1)
APP_CODE=$(grep -m1 -oE "'APP_APPLICATION_CODE': '[^']+'" "${ROOT}/lib/core/config/load_env.dart" | sed "s/.*: '\\(.*\\)'/\\1/")
PKG=$(grep -m1 "^name:" "${ROOT}/pubspec.yaml" | sed 's/name: *//')

check_claim "bundle id"       "$BUNDLE" "$BUNDLE"
check_claim "coverage gate"   "$GATE"   "--check $GATE"
check_claim "nome do pacote"  "$PKG"    "\`$PKG\`"
check_claim "applicationCode" "$APP_CODE" "\`$APP_CODE\`"

echo
echo "==> Summary: ${PASS_COUNT} passed, $([[ $FAIL -eq 0 ]] && echo 0 || echo "1+") failed"
if [[ $FAIL -ne 0 ]]; then
    echo "==> FAIL: CLAUDE.md no longer matches the code. Update whichever is wrong."
    exit 1
fi
echo "==> OK: every claim checked matches the code."
exit 0
