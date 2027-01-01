# The published Windows runtime uses LLVM-MinGW UCRT. Keep MSVC for the ABI fixture.
set(version 20260616)
set(tool llvm-mingw-${version}-ucrt-x86_64)
set(archive "${CMAKE_BINARY_DIR}/${tool}.zip")
set(digest b9b68a4d276e16fa25802aaba458e4638f64b3884c290aaccdc2d87083b6ca35)
file(DOWNLOAD "https://github.com/mstorsjo/llvm-mingw/releases/download/${version}/${tool}.zip"
     "${archive}" TLS_VERIFY ON EXPECTED_HASH "SHA256=${digest}")
file(ARCHIVE_EXTRACT INPUT "${archive}" DESTINATION "${CMAKE_BINARY_DIR}")
if(cpu STREQUAL "arm64")
    set(triple aarch64-w64-mingw32)
else()
    set(triple x86_64-w64-mingw32)
endif()
set(linker "${CMAKE_BINARY_DIR}/${tool}/bin/${triple}-clang++.exe")
