cmake_minimum_required(VERSION 3.21.1)
get_filename_component(root "${CMAKE_CURRENT_LIST_DIR}/.." ABSOLUTE)
find_program(llc NAMES llc-18 llc REQUIRED)
set(objects "${root}/bin/objects")
set(native sdk/share/pipelang-model/native-application)

function(fetch_sdk target compiler_only)
    string(JSON digest GET "${lock}" sha256 "${target}")
    set(archive "${cache}/${target}.tar.gz")
    if(NOT EXISTS "${archive}")
        file(DOWNLOAD "https://github.com/Dockpipe-Industries/pipelang/releases/download/${tag}/pipelang-sdk-${target}.tar.gz"
             "${archive}" TLS_VERIFY ON EXPECTED_HASH "SHA256=${digest}")
    endif()
    file(SHA256 "${archive}" actual)
    if(NOT actual STREQUAL digest)
        message(FATAL_ERROR "${target} SDK differs from tooling/${lock_name}")
    endif()
    message(STATUS "Verified ${target} SDK ${tag} ${actual}")
    if(compiler_only)
        file(ARCHIVE_EXTRACT INPUT "${archive}" DESTINATION "${cache}"
             PATTERNS "${native}/pipelang-objectc" "sdk/share/pipelang-model/libraries/json/*")
    else()
        file(ARCHIVE_EXTRACT INPUT "${archive}" DESTINATION "${objects}/${target}"
             PATTERNS "${native}/libpipelang_native_app_runtime.a" "sdk/share/pipelang-model/licenses/*")
    endif()
endfunction()

set(contract_root "${root}/bin/session-contract")
file(COPY "${root}/src/transport" "${root}/src/project/Song.pipe" "${root}/tests/TransportContract.pipe"
     DESTINATION "${contract_root}/src")
file(COPY "${root}/src/engine" "${root}/src/session" "${root}/tests/SessionContract.pipe"
     DESTINATION "${contract_root}/src")
function(build_target target)
    fetch_sdk("${target}" FALSE)
    set(extension .o)
    if(target MATCHES "^windows")
        set(extension .obj)
    endif()
    execute_process(COMMAND "${compiler}" --source "${root}/src/Pitch.pipe"
        --entry PipeTrack.Pitch.Classify --target "${target}" --llc "${llc}"
        --output "${objects}/${target}${extension}" COMMAND_ERROR_IS_FATAL ANY)
    set(session_llc "${llc}")
    if(target MATCHES "^linux")
        set(session_llc "${cache}/llc-pic")
    endif()
    execute_process(COMMAND "${compiler}" --runtime --project-root "${root}"
        --source-libraries "${cache}/references.json"
        --project-entry Headless.pipe --entry Headless.Application.Run
        --target "${target}" --llc "${session_llc}"
        --output "${objects}/${target}/session${extension}" COMMAND_ERROR_IS_FATAL ANY)
    execute_process(COMMAND "${compiler}" --runtime --project-root "${contract_root}"
        --project-entry SessionContract.pipe --entry SessionContract.Contract.Run
        --target "${target}" --llc "${session_llc}"
        --output "${objects}/${target}/contract${extension}" COMMAND_ERROR_IS_FATAL ANY)
    execute_process(COMMAND "${compiler}" --runtime --project-root "${contract_root}"
        --source-libraries "${cache}/references.json"
        --project-entry TransportContract.pipe --entry TransportContract.Contract.Run
        --target "${target}" --llc "${session_llc}"
        --output "${objects}/${target}/transport${extension}" COMMAND_ERROR_IS_FATAL ANY)
endfunction()

function(build_group lock_name)
    file(READ "${root}/tooling/${lock_name}" lock)
    string(JSON tag GET "${lock}" tag)
    string(JSON json_digest GET "${lock}" json_descriptor)
    set(cache "${root}/bin/${tag}")
    file(MAKE_DIRECTORY "${cache}" "${objects}")
    fetch_sdk("linux-x64" TRUE)
    set(compiler "${cache}/${native}/pipelang-objectc")
    configure_file("${root}/tooling/llc-pic.sh.in" "${cache}/llc-pic" @ONLY
        FILE_PERMISSIONS OWNER_READ OWNER_EXECUTE)
    configure_file("${root}/tooling/source-libraries.json.in" "${cache}/references.json" @ONLY)
    foreach(target IN LISTS ARGN)
        build_target("${target}")
    endforeach()
endfunction()

build_group(sdk.json linux-x64 linux-arm64 macos-arm64 macos-x64)
build_group(windows-sdk.json windows-x64 windows-arm64)
