# SPDX-License-Identifier: Apache-2.0
# Shared by the direct application build and the cross-target contract workflow.
root=$PWD
release=sdk-dev-e25c0648d9012563111c68e0df4329826d5862bb
manifest_hash=b9fb9e1f36b1ed4f991fc5232aa090bd919f7ee39ef982ed26d89bbd269a8927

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
        echo "$digest  $archive.part" | sha256sum -c -
        mv "$archive.part" "$archive"
    fi
    echo "$digest  $archive" | sha256sum -c -
}

fetch_sdk linux-x64
work=$(mktemp -d "$root/bin/native.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
tar -xzf "$archive" -C "$work"
sdk="$work/sdk"
model="$sdk/share/pipelang-model"
native="$model/native-application"
sdk_args=(--sdk-prefix "$sdk" --sdk-manifest "$model/sdk-manifest.json" --sdk-manifest-sha256 "$manifest_hash")
"$sdk/bin/pipelang-sdk-tool" verify --prefix "$sdk" --manifest "$model/sdk-manifest.json" --sha256 "$manifest_hash"
