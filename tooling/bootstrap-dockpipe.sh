#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Only the locked coordinator may run the repository workflows.
set -euo pipefail
out=${1:?Supply a fresh absolute output directory}
[[ $out == /* && ! -e $out ]]
lock=dockpipe.lock.json
case "$(uname -s)" in
    MINGW*|MSYS*) jq() { command jq -b "$@"; } ;;
esac
version=${DOCKPIPE_VERSION:-}
if [[ -f dockpipe.config.json ]]; then
    version=$(jq -er .dockpipe_version dockpipe.config.json)
fi
[[ -n $version ]]
jq -e --arg version "$version" '
    .dockpipe | .version == $version and
    (.release | test("^[a-zA-Z0-9._-]+$")) and
    (.artifacts | (keys - ["linux/riscv64"]) ==
        ["darwin/amd64","darwin/arm64","linux/amd64","linux/arm64","windows/amd64","windows/arm64"]) and
    (.artifacts | all(.[];
        (.sha256 | test("^[a-f0-9]{64}$")) and
        (.executable_sha256 | test("^[a-f0-9]{64}$")))) and
    (.artifacts | length as $count |
        ([.[].sha256] | unique | length == $count) and
        ([.[].url] | unique | length == $count) and
        ([.[].executable_sha256] | unique | length == $count))
' "$lock" >/dev/null

case "$(uname -s)" in
    Darwin) os=darwin ;;
    Linux) os=linux ;;
    MINGW*|MSYS*) os=windows ;;
    *) exit 1 ;;
esac
case "${PROCESSOR_ARCHITEW6432:-${PROCESSOR_ARCHITECTURE:-$(uname -m)}}" in
    AMD64|amd64|x86_64) cpu=amd64 ;;
    ARM64|arm64|aarch64) cpu=arm64 ;;
    riscv64) cpu=riscv64 ;;
    *) exit 1 ;;
esac

pin=$(jq -ce --arg host "$os/$cpu" '.dockpipe.artifacts[$host]' "$lock")
release=$(jq -er .dockpipe.release "$lock")
url=$(jq -er .url <<<"$pin")
exe=$(jq -er .executable <<<"$pin")
[[ $url == "https://github.com/Dockpipe-Industries/dockpipe/releases/download/$release/"* ]]
[[ $exe == dockpipe || $exe == dockpipe.exe ]]
mkdir -p "$(dirname "$out")"
mkdir "$out"
tmp=$(mktemp -d "$out/staging.XXXXXXXX")
trap 'rm -rf -- "$tmp"' EXIT

verify() {
    local path=$1
    local prefix=$2
    local hash
    [[ -f $path && ! -L $path ]]
    [[ $(wc -c <"$path") -eq $(jq -er ".${prefix}size_bytes" <<<"$pin") ]]
    if command -v sha256sum >/dev/null; then
        hash=$(sha256sum <"$path")
    else
        hash=$(shasum -a 256 <"$path")
    fi
    [[ ${hash%% *} == "$(jq -er ".${prefix}sha256" <<<"$pin")" ]]
}

if [[ -n ${ARCHIVE:-} ]]; then
    cp "$ARCHIVE" "$tmp/payload"
else
    curl -fsSL --proto '=https' --max-time 90 --retry 2 "$url" -o "$tmp/payload"
fi
verify "$tmp/payload" ""
if [[ $os == windows ]]; then
    # Windows ships libarchive tar with ZIP support. Git Bash also bundles GNU tar.
    "$(cygpath -u "$SYSTEMROOT")/System32/tar.exe" -xOf "$tmp/payload" "$exe" >"$tmp/$exe"
else
    tar -xzOf "$tmp/payload" "$exe" >"$tmp/$exe"
fi
verify "$tmp/$exe" executable_
chmod 755 "$tmp/$exe"
"$tmp/$exe" --version >"$tmp/version" 2>"$tmp/errors"
[[ ! -s $tmp/errors ]]
printf '%s\n' "$version" | cmp - "$tmp/version"
mv "$tmp/$exe" "$out/$exe"
if [[ -n ${GITHUB_ENV:-} ]]; then
    printf 'DOCKPIPE_BIN=%s\n' "$out/$exe" >>"$GITHUB_ENV"
fi
echo "Verified DockPipe $version for $os/$cpu"
