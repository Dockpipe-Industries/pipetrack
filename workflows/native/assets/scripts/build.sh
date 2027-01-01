#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
set -euo pipefail
source workflows/native/assets/scripts/sdk.sh

link="$work/link"
bash workflows/native/assets/scripts/stage-runtime-sdk.sh \
    "$native/pipelang-objectc" "$native/libpipelang_native_app_runtime.a" \
    "$link" /usr/bin/g++ "$sdk/bin/pipelang-sdk-tool"

output="$root/bin/native/pipetrack"
selection=()
if [[ $# == 1 && $1 == --local ]]; then
    selection=(--local)
    output="$root/.pipelang/local/bin/pipetrack"
elif [[ $# != 0 ]]; then
    echo "Expected no arguments or --local" >&2
    exit 2
fi
mkdir -p "$(dirname "$output")"
"$sdk/bin/pipelang" build --project-root "$root" --project-entry Headless.pipe \
    --entry Headless.Application.Run --target linux-x64 --offline "${sdk_args[@]}" \
    --llc /usr/bin/llc-18 --linker /usr/bin/ld --link-sdk "$link" \
    --link-sdk-sha256 "$(<"$link/link-sdk.sha256")" "${selection[@]}" --output "$output"
