#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
set -euo pipefail
source workflows/native/assets/scripts/sdk.sh

objects="$root/bin/objects"
contracts="$work/contracts"
mkdir -p "$contracts/src"
cp -R src/transport src/project/Song.pipe src/engine src/session \
    tests/TransportContract.pipe tests/SessionContract.pipe "$contracts/src/"
compiler="$native/pipelang-objectc"
"$sdk/bin/pipelang" package install --offline --project-root "$root"
references=(--source-libraries "$root/.pipelang/references.json" "${sdk_args[@]}")

for target in linux-x64 linux-arm64 macos-arm64 macos-x64 windows-x64 windows-arm64; do
    fetch_sdk "$target"
    bundle="$objects/$target"
    mkdir -p "$bundle"
    tar -xzf "$archive" -C "$bundle" \
        sdk/share/pipelang-model/native-application/libpipelang_native_app_runtime.a \
        sdk/share/pipelang-model/licenses
    extension=o
    llc=/usr/bin/llc-18
    case "$target" in
        windows-*) extension=obj ;;
        linux-*) llc="$root/workflows/objects/assets/scripts/llc-pic.sh" ;;
    esac

    "$compiler" --source "$root/src/Pitch.pipe" --entry PipeTrack.Pitch.Classify \
        --target "$target" --llc /usr/bin/llc-18 --output "$objects/$target.$extension"
    runtime=(--runtime --target "$target" --llc "$llc")
    "$compiler" "${runtime[@]}" "${references[@]}" --project-root "$root" \
        --project-entry Headless.pipe --entry Headless.Application.Run --output "$bundle/session.$extension"
    "$compiler" "${runtime[@]}" --project-root "$contracts" \
        --project-entry SessionContract.pipe --entry SessionContract.Contract.Run --output "$bundle/contract.$extension"
    "$compiler" "${runtime[@]}" "${references[@]}" --project-root "$contracts" \
        --project-entry TransportContract.pipe --entry TransportContract.Contract.Run --output "$bundle/transport.$extension"
done
