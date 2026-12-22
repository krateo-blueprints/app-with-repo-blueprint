#!/usr/bin/env bash
# The chart's own refusal says which field is wrong and what is allowed, never the value that was entered. The schema's enum
# would refuse the size first, so this renders with the schema skipped to reach the chart's own check. A planted value is
# refused and is not in the message. Control: the previous text (which printed the value) is rendered the same way and does print it.
# Requires: helm >= 3.16.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
S="$(mktemp -d)"; trap 'rm -rf "$S"' EXIT
CH="$S/chart"; cp -R "$ROOT/chart" "$CH"; sed -i.bak "s/CHART_VERSION/0.0.0/g" "$CH/Chart.yaml"; rm -f "$CH"/*.bak
PLANT="planted-size-4711"
render() { helm template t "$1" -f "$1/ci/default-values.yaml" --skip-schema-validation --set "workload.size=$PLANT" 2>&1; }
out="$(render "$CH")"
echo "$out" | grep -q "workload.size must be one of small, medium, large" || { echo "FAIL  the refusal does not name the field and the allowed values: $out"; exit 1; }
echo "$out" | grep -q "$PLANT" && { echo "FAIL  the planted value is in the refusal: $out"; exit 1; }
echo "PASS  the refusal names the field and the allowed values, not the value"
OLD="$S/old"; cp -R "$CH" "$OLD"
python3 -I - "$OLD/templates/_helpers.tpl" <<'PY'
import sys
p = sys.argv[1]; s = open(p).read()
new = '{{- fail "workload.size must be one of small, medium, large" -}}'
assert new in s
open(p, "w").write(s.replace(new, '{{- fail (printf "workload.size must be small, medium or large, got %q" $size) -}}'))
PY
oldout="$(render "$OLD")"; echo "$oldout" | grep -q "$PLANT" || { echo "FAIL  control: the previous text did not print the planted value, so this check cannot fail"; exit 1; }
echo "PASS  control: the previous text prints it"
