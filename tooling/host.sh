# SPDX-License-Identifier: Apache-2.0
suffix=
machine=$(uname -m)
case "$(uname -s)" in
    Darwin) os=macos ;;
    Linux) os=linux ;;
    MINGW*|MSYS*)
        os=windows
        suffix=.exe
        # Git Bash can be an emulated x64 process on an ARM64 operating system.
        machine=$(pwsh.exe -NoProfile -NonInteractive -Command '[Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString()')
        machine=${machine%$'\r'}
        ;;
    *) exit 1 ;;
esac
case "$machine" in
    X64|x86_64) cpu=x64 ;;
    Arm64|ARM64|arm64|aarch64) cpu=arm64 ;;
    riscv64) cpu=riscv64 ;;
    *) echo "Unknown host architecture $machine" >&2; exit 1 ;;
esac
target="$os-$cpu"
