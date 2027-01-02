# Standalone session and capability inventory

[PT-001](https://github.com/Dockpipe-Industries/pipetrack/issues/3) starts with
one bounded, offline note. The executable imports application modules and the pinned PipeLang.Json source library.
No package install, network access, device discovery or audio thread is part
of starting a session.

## Who owns the note?

`Headless.Application` validates the requested mode and owns the lifetime of
one `Session`. The session owns one simulated voice and counts matched releases.
A second open or onset fails without replacing the existing owner or note.
MIDI notes 0–127 are legal here. Physical voltage limits belong to the destination
profile and are tested separately by the pitch contract.

The session reports `Success`, `Cancelled`, `Unsupported` or `Failure`. The
launcher closes each opened session before translating its outcome to the
SDK result. Cancellation after onset clears the voice without crediting a
completed note. Closing twice is safe. Reopening resets the count. An unsupported
live request leaves the session closed. A device adapter must eventually own
its handle, silence pending outputs and release the handle on every exit path.
Views observe the same session and never own the devices. The optional package
currently invokes only the pitch check.

## Evidence and dependencies

The [SDK release](https://github.com/Dockpipe-Industries/pipelang/releases/tag/sdk-dev-d84947c3e500781827c352eceb6e58e07102c58c)
is pinned for Linux and macOS in [sdk.json](../../tooling/sdk.json). Windows uses
[the matching compiler and runtimes](../../tooling/windows-sdk.json) from
[the package SDK](https://github.com/Dockpipe-Industries/pipelang/releases/tag/sdk-dev-8fcbea2123c8e4a95fd9980051dfc0c9b06dc0f8)
for native file reads and atomic writes. That release omits Intel Mac. The Linux
object workflow verifies each archive before extracting its runtime. The
bundled source libraries at this revision are Documentation, Json, Native,
Networking, Processes, Testing and Tls, each at 0.1.0. The independent
[package catalog](https://github.com/Dockpipe-Industries/pipelang-packages/tree/51bae1c7e256b059268d17a113a1c03c78bcc8ea/packages)
has a storage project. No published music or board package was identified
there. The following gaps are acceptance tests for upstream work, not APIs
that an application can already import.

| Area | PipeTrack responsibility | Provider and qualification still needed |
| --- | --- | --- |
| Audio | Tracks, monitoring, latency compensation | [PT-011](https://github.com/Dockpipe-Industries/pipetrack/issues/13) needs a shared device package in pipelang-packages. Stream a known block through loopback, measure latency and close on disconnect. |
| MIDI | Routing, voice assignment and profiles | [PT-006](https://github.com/Dockpipe-Industries/pipetrack/issues/8) and [PT-007](https://github.com/Dockpipe-Industries/pipetrack/issues/9) need file codecs and port I/O in pipelang-packages. Round-trip overlapping notes and recover from a missing device. The offline voice accepts integers only. |
| Timing and threading | Tempo map, transport and dispatch | [SDK synchronization](https://github.com/Dockpipe-Industries/pipelang/blob/d84947c3e500781827c352eceb6e58e07102c58c/docs/concepts/pipelang-synchronization.md) covers coordination. [PT-003](https://github.com/Dockpipe-Industries/pipetrack/issues/5) needs monotonic deadline and jitter evidence on each host. Start with a virtual clock. |
| Native interop | Select and isolate adapters | PipeLang.Native 0.1.0 supplies packet and error types. The SDK runtime supplies the executable entry. The pitch fixture exercises a scalar ABI. Verify handle ownership and callback cancellation before using any device bridge. |
| GPIO | Pin assignments, arming and calibration | [PT-014](https://github.com/Dockpipe-Industries/pipetrack/issues/16) and [PT-015](https://github.com/Dockpipe-Industries/pipetrack/issues/17) need a board provider in pipelang-packages and a qualified firmware target in PipeLang. Prove safe reset and pin conflicts with a simulated board before measuring physical signals. |
| Display | One session shared by standalone and embedded views | The SDK contains pipelang-model-viewc. [PipeKit's catalog](https://github.com/Dockpipe-Industries/pipekit/tree/a3b068970e0856129a937ef6698515cdc1837166) reports no shipped controls. Track [native hosts](https://github.com/Dockpipe-Industries/pipekit/issues/23) and [canvas](https://github.com/Dockpipe-Industries/pipekit/issues/17). Qualify the same PipeView surface against published controls before claiming UI coverage. |

Keep new reusable primitives upstream. Record an independent reproducer and a
published version before adding an import. The only current fallback is offline
simulation. Live output must fail explicitly.

## Qualification boundary

The object stage cross-compiles for Linux, Windows and macOS on x64 and ARM64.
Each native job links the matching static runtime and runs the pitch, lifecycle
and command-line tests. Check each job independently. The dev PR matrix omits
Intel Mac. Use the full candidate workflow for that target. None of these jobs
certifies hardware timing, UI rendering or actual MIDI/audio I/O.

DockPipe coordinates development only. CMake, LLVM 18 and the compiler are
build inputs. Windows links the SDK runtime with checksum-pinned LLVM-MinGW
UCRT 20260616. Linux x64 uses the system loader, libc, libstdc++, libgcc_s and
libm. Inspect the staged binary with `ldd bin/candidate/bin/pipetrack`. To
repeat the isolation check, copy only that executable to an empty directory
in a network-disabled Ubuntu 24.04 environment with libstdc++ installed.
Run `env -i PATH= ./pipetrack` and expect 1 on stdout and exit status 0.
