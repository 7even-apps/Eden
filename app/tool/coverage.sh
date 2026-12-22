#!/usr/bin/env bash
# Honest line coverage for this Flutter package.
#
# WHY THIS EXISTS
# `flutter test --coverage` puts the GENERATED `lib/l10n/app_localizations_*.dart`
# files in the denominator. In this ecosystem they are 30-45% of every tracked line,
# so whether a widget test happens to instantiate the localizations decides thousands
# of "covered" lines — the raw number mostly measures that accident, not our code.
# On 2026-08-19 it inverted the ranking across the mobile apps: `professional` looked
# like the best app (58.98% raw) and was the worst (28.16% real); `business` looked
# like the worst (29.10% raw) and sat mid-table (43.92% real). A gate on the raw
# number would therefore be meaningless.
#
# Excluding a GENERATED file is not gaming: it removes from the denominator code
# nobody wrote and no test should exercise directly. Hand-written production code is
# NEVER excluded — the exclusion list below is generated-file patterns only.
#
# BASELINE (measured 2026-08-19 on this branch): REAL 52.87% line coverage (raw was 67.37%).
# This phase only makes the measurement honest; CI reports the real number but
# does not yet fail on it. The threshold gate (`--check`) lands in a later phase.
#
# USAGE
#   tool/coverage.sh                 # run the suite, print raw + real coverage
#   tool/coverage.sh --no-test       # reuse an existing coverage/lcov.info
#   tool/coverage.sh --check 40      # exit non-zero when REAL coverage < 40%
set -euo pipefail

SELF="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$(basename "${BASH_SOURCE[0]}")"
cd "$(dirname "$SELF")/.."

RUN_TESTS=1
MIN=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --check)
      MIN="${2:?--check needs a minimum, e.g. --check 40}"
      shift 2
      ;;
    --check=*)
      MIN="${1#*=}"
      shift
      ;;
    --no-test)
      RUN_TESTS=0
      shift
      ;;
    -h | --help)
      sed -n '/^# USAGE/,/^set -euo/p' "$SELF" | sed '$d;s/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "coverage.sh: unknown argument '$1' (see --help)" >&2
      exit 2
      ;;
  esac
done

if [[ -n "$MIN" ]]; then
  [[ "$MIN" =~ ^[0-9]+(\.[0-9]+)?$ ]] || {
    echo "coverage.sh: --check expects a number, got '$MIN'" >&2
    exit 2
  }
fi

if [[ $RUN_TESTS -eq 1 ]]; then
  flutter test --coverage
fi

# Fail loudly instead of reporting a fake 0%.
if [[ ! -f coverage/lcov.info ]]; then
  echo "coverage.sh: coverage/lcov.info not found — did 'flutter test --coverage' run?" >&2
  exit 1
fi

# GENERATED-file patterns. Nothing hand-written may be added here.
GENERATED='app_localizations|\.g\.dart|\.freezed\.dart|\.gen\.dart|\.mocks\.dart'

python3 - "$GENERATED" "${MIN:-}" <<'PY'
import re
import sys

generated = re.compile(sys.argv[1])
minimum = float(sys.argv[2]) if len(sys.argv) > 2 and sys.argv[2] else None

current = None
found_lf = tot_found = tot_hit = gen_found = gen_hit = 0
gen_files = []

with open("coverage/lcov.info") as fh:
    for line in fh:
        if line.startswith("SF:"):
            current = line[3:].strip()
        elif line.startswith("LF:"):
            found_lf += 1
            n = int(line[3:])
            tot_found += n
            if current and generated.search(current):
                gen_found += n
                gen_files.append(current)
        elif line.startswith("LH:"):
            n = int(line[3:])
            tot_hit += n
            if current and generated.search(current):
                gen_hit += n

if found_lf == 0 or tot_found == 0:
    sys.exit("coverage.sh: coverage/lcov.info has no LF records — coverage data is empty")

real_found = tot_found - gen_found
real_hit = tot_hit - gen_hit
raw_pct = 100.0 * tot_hit / tot_found
real_pct = 100.0 * real_hit / real_found if real_found else 0.0

print()
print("  raw  (generated INCLUDED) : {:6.2f}%  ({}/{})".format(raw_pct, tot_hit, tot_found))
print(
    "  generated excluded        : {} lines in {} files ({:.1f}% of tracked lines)".format(
        gen_found, len(gen_files), 100.0 * gen_found / tot_found
    )
)
print("  REAL (generated EXCLUDED) : {:6.2f}%  ({}/{})   <-- the number that counts".format(real_pct, real_hit, real_found))
print()

if real_found == 0:
    sys.exit("coverage.sh: every tracked file matched a generated pattern — nothing real to measure")

if minimum is not None:
    if real_pct + 1e-9 < minimum:
        sys.exit(
            "coverage.sh: REAL coverage {:.2f}% is below the required {:.2f}%".format(real_pct, minimum)
        )
    print("coverage.sh: REAL coverage {:.2f}% passes the {:.2f}% minimum".format(real_pct, minimum))
PY
