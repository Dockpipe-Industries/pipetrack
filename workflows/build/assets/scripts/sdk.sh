# SPDX-License-Identifier: Apache-2.0
# Shared by the direct application build and the cross-target contract workflow.
root=$PWD
release=sdk-dev-e25c0648d9012563111c68e0df4329826d5862bb

fetch_sdk() {
    local target=$1
    local tag=$release
    local digest
    case "$target" in
        linux-arm64) digest=8c71f04c83bff86c9f8be69404ccf260df746b6b498b2680bad917e85d4deebf ;;
        linux-x64) digest=a43ca5b5d48034f85d75664283a6c115da73dbe6f1f578f3b69fb0d9e80edfd9 ;;
        macos-arm64) digest=9b0dd0afb9faa508cc68baa20bfeb4ce29140d1cb4a47ea59932641f2e8eb8fc ;;
        windows-arm64) digest=9bcbea16d1b625f3636c8cf04c2d17e7f814b3008df01577d6d7c93aa120faaa ;;
        windows-x64) digest=6419ec5e64f4948885dda29f69b1580e8c0cbd0325f49e3648d74a898fbd9c21 ;;
        macos-x64)
            tag=sdk-dev-d84947c3e500781827c352eceb6e58e07102c58c
            digest=bac2d84d574d9b302b954163e06137de81d7c0f81d3f982e248e7ba673ef6ad9
            ;;
        *) return 1 ;;
    esac
    local cache="$root/bin/$tag"
    mkdir -p "$cache"
    archive="$cache/$target.tar.gz"
    if [[ ! -f "$archive" ]]; then
        local url="https://github.com/Dockpipe-Industries/pipelang/releases/download/$tag"
        curl -fsSL --retry 3 "$url/pipelang-sdk-$target.tar.gz" -o "$archive.part"
        echo "$digest  $archive.part" | check_digest
        mv "$archive.part" "$archive"
    fi
    echo "$digest  $archive" | check_digest
}

hash_file() {
    if command -v sha256sum >/dev/null; then
        sha256sum "$1"
    else
        shasum -a 256 "$1"
    fi
}

check_digest() {
    if command -v sha256sum >/dev/null; then
        sha256sum -c -
    else
        shasum -a 256 -c -
    fi
}

case "$(uname -s)-$(uname -m)" in
    Linux-x86_64) host=linux-x64 ;;
    Linux-aarch64) host=linux-arm64 ;;
    Darwin-arm64) host=macos-arm64 ;;
    *) echo "Build on Linux x64/arm64 or Apple Silicon" >&2; exit 1 ;;
esac
fetch_sdk "$host"
work=$(mktemp -d "$root/bin/native.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
tar -xzf "$archive" -C "$work"
sdk="$work/sdk"
model="$sdk/share/pipelang-model"
native="$model/native-application"
# The enclosing archive has been authenticated against the target pin.
manifest_hash=$(hash_file "$model/sdk-manifest.json" | cut -d ' ' -f1)
sdk_args=(--sdk-prefix "$sdk" --sdk-manifest "$model/sdk-manifest.json" --sdk-manifest-sha256 "$manifest_hash")
"$sdk/bin/pipelang-sdk-tool" verify --prefix "$sdk" --manifest "$model/sdk-manifest.json" --sha256 "$manifest_hash"

target=${1:-$host}
target_model=$model
if [[ $target != "$host" ]]; then
    fetch_sdk "$target"
    mkdir "$work/target"
    tar -xzf "$archive" -C "$work/target" sdk/share/pipelang-model/native-application/libpipelang_native_app_runtime.a sdk/share/pipelang-model/licenses
    target_model="$work/target/sdk/share/pipelang-model"
fi
runtime="$target_model/native-application/libpipelang_native_app_runtime.a"
link="$work/link"

manifest() {
    "$sdk/bin/pipelang-sdk-tool" manifest --prefix "$link" --manifest "$link/link-sdk.json" --roots "$@"
    hash_file "$link/link-sdk.json" | cut -d ' ' -f1 >"$link/link-sdk.sha256"
}
