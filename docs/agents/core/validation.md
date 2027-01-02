# Reproduce a change

Use an isolated checkout. See the root README for prerequisites. Build on Linux
x64 or ARM64 or an Apple Silicon Mac. Set up the locked coordinator in a fresh
absolute directory. Supply ARCHIVE for a cached download.

```sh
set -eu
bash tooling/bootstrap-dockpipe.sh "$PWD/bin/coordinator"
export DOCKPIPE_BIN="$PWD/bin/coordinator/dockpipe"
"$DOCKPIPE_BIN" --version
for stage in build check test release rig; do
    "$DOCKPIPE_BIN" --workflow-file "workflows/$stage/config.yml"
done
export PATH="$PWD/bin/candidate/bin:$PATH"
pipetrack-pitch
"$DOCKPIPE_BIN" package test --workdir "$PWD" --only pipetrack
"$DOCKPIPE_BIN" package compile workflows --workdir "$PWD" --from "$PWD/packages/pipetrack/workflows" --force
"$DOCKPIPE_BIN" --workflow-file packages/pipetrack/workflows/pipetrack.pitch/config.yml
```

For Windows use `build-windows-x64` or `build-windows-arm64` on Linux x64 with xz.
For Intel Mac use `build-macos-x64` on Apple Silicon. Transfer the resulting
`bin/<target>.tar.gz` to the same path on the target checkout. Bootstrap the
coordinator there and run check, test, release and rig as above. Windows uses
Git Bash, PowerShell 7, jq and the built-in Windows tar. The release workflow stages `bin/candidate` and produces
`bin/pipetrack.tar.gz`. Only the app and pitch probe ship as executables.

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
