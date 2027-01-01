# SPDX-License-Identifier: Apache-2.0
suffix=
case "$(uname -s)" in
    Darwin) os=macos ;;
    Linux) os=linux ;;
    MINGW*|MSYS*) os=windows; suffix=.exe ;;
    *) exit 1 ;;
esac
case "${PROCESSOR_ARCHITEW6432:-${PROCESSOR_ARCHITECTURE:-$(uname -m)}}" in
    AMD64|amd64|x86_64) cpu=x64 ;;
    ARM64|arm64|aarch64) cpu=arm64 ;;
    *) exit 1 ;;
esac
target="$os-$cpu"
