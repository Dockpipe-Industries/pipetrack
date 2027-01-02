#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
set -euo pipefail
source tooling/host.sh
root=$(pwd -P)
app="$root/$1$suffix"
fixtures="$root/tests/fixtures/rig"
work=$(mktemp -d "$root/bin/rig.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
for name in unison triplets whistle faults overflow; do
    fixture="$fixtures/$name"
    mkdir "$work/$name"
    cp "$fixture/project.json" "$fixture/rig.json" "$work/$name/"
    (
        cd "$work/$name"
        status=0
        "$app" --project trace >stdout 2>stderr || status=$?
        if [[ $name == overflow ]]; then
            test "$status" = 1
            grep -F 'Trace overflow' stderr
        elif [[ $status != 0 ]]; then
            cat stderr >&2
            exit "$status"
        fi
        cmp "$fixture/expected.json" ledger.json
        echo "Verified $name"
    )
done

cd "$work/unison"
echo '{"devices":[],"faults":[],"capacity":0}' >rig.json
status=0
"$app" --project trace >stdout 2>stderr || status=$?
test "$status" = 1
grep -F 'Invalid rig' stderr
cmp "$fixtures/unison/expected.json" ledger.json

# Unknown fault names must fail before replacing a valid trace.
jq '.faults = [{"route":1,"tick":0,"action":"reconnect"}]' "$fixtures/unison/rig.json" >rig.json
status=0
"$app" --project trace >stdout 2>stderr || status=$?
test "$status" = 1
grep -F 'Invalid rig' stderr
cmp "$fixtures/unison/expected.json" ledger.json
