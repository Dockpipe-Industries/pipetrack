#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
set -euo pipefail
scripts=workflows/build/assets/scripts
local_build=false
if [[ ${1:-} == --local ]]; then
    local_build=true
    shift
fi
source "$scripts/sdk.sh"
suffix=
object=pitch.o
scalar_backend=(--llc /usr/bin/llc-18)
case "$host/$target" in
    linux-x64/linux-x64|linux-arm64/linux-arm64)
        bash "$scripts/linux.sh" "$native/pipelang-objectc" "$runtime" "$link" /usr/bin/g++ "$sdk/bin/pipelang-sdk-tool"
        backend=(--llc /usr/bin/llc-18)
        platform=(--linker /usr/bin/ld)
        pitch=(/usr/bin/g++)
        ;;
    linux-x64/windows-x64|linux-x64/windows-arm64)
        source "$scripts/windows.sh"
        ;;
    macos-arm64/macos-*)
        mkdir "$link"
        cp "$runtime" "$link/"
        manifest libpipelang_native_app_runtime.a
        scalar_backend=(--llc "$(brew --prefix llvm@20)/bin/llc")
        minimum=11.0
        arch=arm64
        if [[ $target == macos-x64 ]]; then
            # Two members of the pinned Intel runtime set LC_BUILD_VERSION to 26.0.
            minimum=26.0
            arch=x86_64
        fi
        backend=(--llvm-clang "$(xcrun --sdk macosx --find clang)")
        platform=(--linker "$(xcrun --sdk macosx --find ld)"
                  --macos-deployment-target "$minimum"
                  --dsymutil "$(xcrun --sdk macosx --find dsymutil)"
                  --macos-sysroot "$(xcrun --sdk macosx --show-sdk-path)"
                  --macos-sdk-version "$(xcrun --sdk macosx --show-sdk-version)")
        pitch=(xcrun --sdk macosx clang++ -arch "$arch" -mmacosx-version-min="$minimum")
        ;;
    *) echo "Unsupported compiler and target pair $host/$target" >&2; exit 1 ;;
esac

cli="$sdk/bin/pipelang"
flags=(--target "$target" --offline --link-sdk "$link" --link-sdk-sha256 "$(<"$link/link-sdk.sha256")"
       "${backend[@]}" "${platform[@]}" "${sdk_args[@]}")
out="$work/products"
mkdir "$out"
if [[ $local_build == true ]]; then
    flags+=(--local)
    out="$root/.pipelang/local/bin"
    mkdir -p "$out"
fi
if [[ $host != linux-x64 && ! -e pipelang.host.json ]]; then
    "$cli" package bind-host --project-root "$root"
fi
"$cli" build "${flags[@]}" --project-root "$root" --project-entry Headless.pipe \
    --resource-budget "$root/workflows/build/assets/compiler-budget.json" \
    --entry Headless.Application.Run --output "$out/pipetrack$suffix"
if [[ $local_build == true ]]; then
    exit 0
fi

contracts="$work/contracts"
mkdir -p "$contracts/src"
cp -R src/transport src/project/Song.pipe src/engine src/session \
    tests/TransportContract.pipe tests/SessionContract.pipe "$contracts/src/"
cp pipelang.json pipelang.lock.json "$contracts/"
"$cli" package bind-host --project-root "$contracts"
"$cli" build "${flags[@]}" --project-root "$contracts" --project-entry SessionContract.pipe \
    --entry SessionContract.Contract.Run --output "$out/session-contract$suffix"
"$cli" build "${flags[@]}" --project-root "$contracts" --project-entry TransportContract.pipe \
    --entry TransportContract.Contract.Run --output "$out/transport-contract$suffix"

# Only this ABI probe intentionally links a PipeLang scalar object with a C++ caller.
"$native/pipelang-objectc" --source "$root/src/Pitch.pipe" --entry PipeTrack.Pitch.Classify \
    --target "$target" "${scalar_backend[@]}" --output "$work/$object"
"${pitch[@]}" -std=c++17 tests/PitchContract.cpp "$work/$object" -o "$out/pipetrack-pitch$suffix"
cp -R "$target_model/licenses" "$out/licenses"
echo "$target" >"$out/target"
tar -czf "$work/products.tar.gz" -C "$out" .
mv "$work/products.tar.gz" "$root/bin/$target.tar.gz"
