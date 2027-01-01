# SPDX-License-Identifier: Apache-2.0
# Use PipeLang's published runtime and stage only the LLVM-MinGW inputs it admits.
version=20260616
tool="llvm-mingw-$version-ucrt-ubuntu-22.04-x86_64"
payload="$root/bin/$tool.tar.xz"
digest=534b92e067b22a6b4441f48ae9240a3341b17825d04d577eab0cf85c44b4deda
if [[ ! -f "$payload" ]]; then
    curl -fsSL --retry 3 "https://github.com/mstorsjo/llvm-mingw/releases/download/$version/$tool.tar.xz" -o "$payload.part"
    echo "$digest  $payload.part" | check_digest
    mv "$payload.part" "$payload"
fi
echo "$digest  $payload" | check_digest
tar -xJf "$payload" -C "$work"
architecture=x86_64
if [[ $target == windows-arm64 ]]; then
    architecture=aarch64
fi
bin="$work/$tool/bin"
compiler="$bin/$architecture-w64-mingw32-clang++"
mkdir -p "$link/link"
cp "$runtime" "$link/link/"
inputs=(crt2.o crtbegin.o crtend.o libc++.a libmingw32.a libunwind.a libmoldname.a
        libmingwex.a libmsvcrt.a libpthread.a libadvapi32.a libshell32.a libuser32.a
        libkernel32.a libws2_32.a libntdll.a libcrypt32.a libbcrypt.a libuserenv.a
        libsynchronization.a libbcryptprimitives.a)
for input in "${inputs[@]}"; do
    path=$("$compiler" "-print-file-name=$input")
    [[ $path == /* && -f $path ]]
    cp "$path" "$link/link/$input"
done
resource=$("$compiler" -print-resource-dir)
cp "$resource/lib/windows/libclang_rt.builtins-$architecture.a" "$link/link/"
manifest link
backend=(--llc /usr/bin/llc-18)
platform=(--linker "$bin/ld.lld")
pitch=("$compiler" -static)
suffix=.exe
object=pitch.obj
