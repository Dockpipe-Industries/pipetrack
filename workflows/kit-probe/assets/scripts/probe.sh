#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Opt-in Linux rehearsal only. Keep the signed graph and local override separate
# from the product checkout and never emit the result into a release candidate.
set -euo pipefail
graph="$PWD/bin/kit-probe"
if [[ ! -f $graph/app/pipelang.lock.json || ! -d $graph/flat/src || ! -d $graph/cache ]]; then
    echo "Missing local PipeKit graph. See docs/architecture/editor.md." >&2
    exit 1
fi

source workflows/build/assets/scripts/sdk.sh
[[ $host == linux-x64 ]]
bash workflows/build/assets/scripts/linux.sh "$native/pipelang-objectc" "$runtime" "$link" \
    /usr/bin/g++ "$sdk/bin/pipelang-sdk-tool"

project="$work/app"
mkdir -p "$project/src"
cp "$graph/app/"{local.floor,local.pem,pipelang.lock.json} "$project/"
jq '.sdk_imports = {"libraries":["PipeLang.Json"]}' "$graph/app/pipelang.json" >"$project/pipelang.json"
jq -n --arg path "$graph/flat" '{
    protocol: "pipelang.packages.local.v1",
    overrides: [{identity:"PipeKit.Controls@0.1.5", publisher:"pipekit", path:$path}]
}' >"$project/pipelang.local.json"
cp src/project/{Song,Validation,PianoRoll}.pipe tests/pipekit/PianoRollCanvas.pipe "$project/src/"
cp tests/fixtures/rig/unison/project.json "$work/"
cli="$sdk/bin/pipelang"
local_args=(--project-root "$project" --cache "$graph/cache" --local --offline)
"$cli" package install "${local_args[@]}"
output="$project/.pipelang/local/bin/roll"
mkdir -p "$(dirname "$output")"
"$cli" build "${local_args[@]}" "${sdk_args[@]}" --target "$target" \
    --resource-budget "$root/workflows/build/assets/compiler-budget.json" \
    --llc /usr/bin/llc-18 --linker /usr/bin/ld --link-sdk "$link" \
    --link-sdk-sha256 "$(<"$link/link-sdk.sha256")" --project-entry PianoRollCanvas.pipe \
    --entry PianoRollCanvas.Checks.Run --output "$output"

cmp "$graph/app/pipelang.lock.json" "$project/pipelang.lock.json"
jq -e --arg path "$graph/flat" '
    (.overrides | length) == 1 and .overrides[0].identity == "PipeKit.Controls@0.1.5"
    and .overrides[0].locked_publisher == "pipekit" and .overrides[0].path == $path
' "$project/.pipelang/local/restore/install.receipt.json" >/dev/null
cd "$work"
"$output"
echo "PipeKit canvas to piano roll preview passed with unchanged rehearsal lock"
