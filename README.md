# PipeTrack

PipeTrack is an open-source digital audio workstation project for hardware and
embedded music systems. The application will use PipeLang, PipeView and PipeKit.
It will run independently, with an optional DockPipe package.

## Current scope

The first executable is a hardware-free pitch range check. It exercises the
PipeLang classifier across every MIDI note and two invalid inputs. The reference
profile maps MIDI 36 to 0 V and 96 to 5 V at 1 V/octave. This is a software
fixture. It does not calibrate, drive or flash hardware.

The editor, audio engine, MIDI routing and device integration are planned.
The first routing milestone is preserving simultaneous notes and note-offs
across monophonic and polyphonic destinations with deterministic offline replay.

## Build and run

On Ubuntu 24.04 x64 install CMake, LLVM 18 and a C++ compiler. From the checkout
root, generate native objects with the locked PipeLang SDK and run the contract.

```sh
cmake -P tooling/objects.cmake
cmake -S . -B bin/build -DCMAKE_BUILD_TYPE=Release
cmake --build bin/build --config Release
ctest --test-dir bin/build -C Release --output-on-failure
cmake --install bin/build --config Release --prefix bin/candidate
bin/candidate/bin/pipetrack-pitch
```

The generator downloads and verifies the Linux x64 SDK. CI links the resulting
objects and runs the C++ contract harness on each target OS and architecture.
The standalone executable has no DockPipe runtime dependency.

## DockPipe

Install the locked coordinator into a fresh directory, then run the same stages.

```sh
cmake -DOUTPUT_DIRECTORY="$PWD/bin/dockpipe" -P tooling/bootstrap-dockpipe.cmake
export DOCKPIPE_BIN="$PWD/bin/dockpipe/dockpipe"
for stage in objects build check test release; do
    "$DOCKPIPE_BIN" --workflow-file "workflows/$stage/config.yml" || exit 1
done
export PATH="$PWD/bin/candidate/bin:$PATH"
"$DOCKPIPE_BIN" --workflow-file packages/pipetrack/workflows/pipetrack.pitch/config.yml
```

## Contributing

Target dev. Promotion proceeds through staging to master. Use pull requests
and resolve review threads before merging. The dev queue validates the combined
candidate. Keep application behavior in PipeLang and use PipeView and PipeKit
for the UI. C++ here is a test harness for the native ABI.

[Apache-2.0](LICENSE) · [Security reporting](SECURITY.md)
