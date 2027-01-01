cmake_minimum_required(VERSION 3.21.1)
# Run a copy in an empty directory with no SDK, host package or coordinator on PATH.
file(REAL_PATH "${APP}" executable)
string(RANDOM LENGTH 12 nonce)
set(sandbox "${CMAKE_CURRENT_BINARY_DIR}/offline-${nonce}")
file(MAKE_DIRECTORY "${sandbox}")
get_filename_component(name "${executable}" NAME)
file(COPY "${executable}" DESTINATION "${sandbox}")
set(ENV{PATH} "")
unset(ENV{DOCKPIPE_BIN})

function(expect code output error)
    execute_process(COMMAND "${sandbox}/${name}" ${ARGN}
        WORKING_DIRECTORY "${sandbox}" TIMEOUT 5
        RESULT_VARIABLE status OUTPUT_VARIABLE stdout ERROR_VARIABLE stderr
        OUTPUT_STRIP_TRAILING_WHITESPACE ERROR_STRIP_TRAILING_WHITESPACE)
    if(NOT status STREQUAL "${code}" OR NOT stdout STREQUAL "${output}" OR NOT stderr STREQUAL "${error}")
        message(FATAL_ERROR "Arguments [${ARGN}] returned ${status}, stdout [${stdout}], stderr [${stderr}]")
    endif()
endfunction()

expect(0 "1" "")
expect(2 "" "" --cancel-after-onset)
expect(1 "" "Live output is unsupported" --live)
expect(1 "" "Expected --offline, --live or --cancel-after-onset" --invalid)
expect(1 "" "Expected --offline, --live or --cancel-after-onset" --offline --live)
expect(0 "1" "" --offline)
file(REMOVE_RECURSE "${sandbox}")
