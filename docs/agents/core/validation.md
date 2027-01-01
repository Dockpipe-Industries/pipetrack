# Reproduce a change

Use an isolated checkout. Check the root README for prerequisites. The object
workflow consumes the pinned PipeLang Linux x64 SDK and LLVM 18 on Ubuntu
24.04 x64. Other targets receive these objects for native linking and tests.
Use a fresh absolute output directory for the locked DockPipe bootstrap.

```sh
set -eu
cmake -DOUTPUT_DIRECTORY="$PWD/bin/coordinator" -P tooling/bootstrap-dockpipe.cmake
export DOCKPIPE_BIN="$PWD/bin/coordinator/dockpipe"
"$DOCKPIPE_BIN" --version
for stage in native objects build check test release rig; do
    "$DOCKPIPE_BIN" --workflow-file "workflows/$stage/config.yml"
done
export PATH="$PWD/bin/candidate/bin:$PATH"
pipetrack-pitch
"$DOCKPIPE_BIN" package test --workdir "$PWD" --only pipetrack
"$DOCKPIPE_BIN" package compile workflows --workdir "$PWD" --from "$PWD/packages/pipetrack/workflows" --force
"$DOCKPIPE_BIN" --workflow-file packages/pipetrack/workflows/pipetrack.pitch/config.yml
```

For guide-only changes run the check stage directly. Keep the index in its
existing three-line route format. Give each PT code one primary route and
include shared guides in each relevant read list. Update the coverage range
when extending the epic. Check that each referenced file exists in Git.

Inspect actual test counts and archive contents. A no-op package test does
not qualify an installation. Exercise error and cancellation paths. Keep the
standalone test independent of the optional package. Never publish from a
candidate build.

Preserve required checks test, test-windows, CodeQL (C/C++) and CodeQL (Actions)
on pull requests and merge groups. Verify the synthetic queue commit. Report
Linux, Windows and macOS x64 and ARM64 separately. The dev matrix omits Intel
Mac, so use the full matrix to establish six-target coverage. Report device,
rendering and hardware evidence separately from compilation and automated tests.
