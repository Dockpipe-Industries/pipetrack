#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
set -euo pipefail
source tooling/host.sh
work=$(mktemp -d "$PWD/bin/release.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
tar -xzf "bin/$target.tar.gz" -C "$work"
[[ $(<"$work/target") == "$target" ]]
candidate="$work/candidate"
mkdir -p "$candidate/bin" "$candidate/packages" "$candidate/licenses"
cp LICENSE README.md SECURITY.md "$candidate/"
cp -R packages/pipetrack "$candidate/packages/"
cp -R "$work/licenses" "$candidate/licenses/pipelang"
for name in pipetrack pipetrack-pitch; do
    cp "$work/$name$suffix" "$candidate/bin/"
    chmod 755 "$candidate/bin/$name$suffix"
done
tar -czf "$work/pipetrack.tar.gz" -C "$candidate" .
if [[ -d bin/candidate ]]; then
    mv bin/candidate "$work/previous"
fi
mv "$candidate" bin/candidate
mv "$work/pipetrack.tar.gz" bin/pipetrack.tar.gz
