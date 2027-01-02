# PipeTrack

PipeTrack is an open-source digital audio workstation project for hardware and
embedded music systems. The application will use PipeLang, PipeView and PipeKit.
It will run independently, with an optional DockPipe package.

## Current scope

Run `pipetrack` to open a headless session, play and release a simulated
middle C, then close. It prints the number of completed notes (`1`) and exits
without producing audio. Use `--cancel-after-onset` to interrupt a
held note (exit 2). Live output (`--live`) and invalid options fail with an
explanation (exit 1). See the [capability inventory](docs/architecture/standalone.md).

The separate pipetrack-pitch executable is a hardware-free pitch range check. It exercises the
PipeLang classifier across every MIDI note and two invalid inputs. The reference
profile maps MIDI 36 to 0 V and 96 to 5 V at 1 V/octave. This is a software
fixture. It does not calibrate, drive or flash hardware.

Use the [offline clip editor](docs/architecture/editor.md) to edit notes by stable ID,
preview and undo piano roll selections, and compare playback with hand-edited files.

The graphical editor, audio engine, MIDI routing and device integration are planned.
The first routing milestone is preserving simultaneous notes and note-offs
across monophonic and polyphonic destinations with deterministic offline replay.

## Build and run

DockPipe runs the [build workflow](workflows/build/config.yml). It stages checked
link inputs and runs `pipelang build` for the app and both PipeLang contracts.
See [the commands below](#dockpipe) and [platform validation](docs/agents/core/validation.md).
The standalone executable runs independently of the coordinator.

The [project manifest](pipelang.json) imports PipeLang.Json from the SDK.
There are currently no external packages in the lock. For a locked package,
use [PipeLang local development](https://github.com/Dockpipe-Industries/pipelang/blob/e25c0648d9012563111c68e0df4329826d5862bb/tooling/packages/README.md#develop-against-a-local-package)
and invoke `bash workflows/build/assets/scripts/build.sh --local`. That build
writes to `.pipelang/local/bin/pipetrack`. Keep host bindings and overrides untracked.

## Desktop integration roadmap

Follow the [TestPipe embedding model](https://github.com/Dockpipe-Industries/testpipe#optional-dockpipe-integration).
PipeTrack owns the PipeLang session, transport, device routing and PipeView
surfaces built with PipeKit. DockPipe supplies the generic native host.

- Open the complete workstation in a dedicated **PipeTrack** tab.
- Add individual PipeTrack widgets to a DockPipe dashboard. Start with
  transport, meters and device status.
- Expand a dashboard to full screen for performance and return to the same
  tab and session without restarting transport or reopening devices.

Use a versioned display manifest with application and widget entries, matching
the host's display ABI and widget contract. Keep any host-specific bridge in the
optional package. The standalone app must run without DockPipe installed.
A dashboard refresh or a second view must never start another audio engine,
duplicate MIDI events or take ownership of a hardware connection.

Acceptance requires testing all three views against one simulated session,
including tab closure and full-screen transitions during playback. The workflow
below only exercises the pitch contract. It does not register a desktop UI.

## DockPipe

Run from the repository root on Ubuntu 24.04 x64 or ARM64, or on Apple Silicon.
Install Bash, jq, curl and tar. Linux builds also need LLVM 18, binutils and g++.
macOS builds use Xcode and Homebrew llvm@20 for the scalar ABI probe. The bootstrap verifies the locked coordinator before
any workflow runs. Skip bootstrap if you already have that version installed.

```sh
set -eu
bash tooling/bootstrap-dockpipe.sh "$PWD/bin/coordinator"
export DOCKPIPE_BIN="$PWD/bin/coordinator/dockpipe"
for stage in build check test release rig; do
    "$DOCKPIPE_BIN" --workflow-file "workflows/$stage/config.yml"
done
bin/candidate/bin/pipetrack
export PATH="$PWD/bin/candidate/bin:$PATH"
"$DOCKPIPE_BIN" --workflow-file packages/pipetrack/workflows/pipetrack.pitch/config.yml
```

## Contributing

Start with [AGENTS.md](AGENTS.md) and the [task index](docs/agents/index.yaml).

Target dev. Promotion proceeds through staging to master. Use pull requests
and resolve review threads before merging. The dev queue validates the combined
candidate. Keep application behavior in PipeLang and use PipeView and PipeKit
for the UI. C++ here is a test harness for the native ABI.

[Apache-2.0](LICENSE) · [Security reporting](SECURITY.md)

## Offline projects

Copy [the example project](tests/fixtures/project.json) to a fresh directory.
From that directory run `pipetrack --project open`. It prints the current
revision index without changing the file or running scripts. Each invocation
uses the current directory as a project workspace. Keep one writer per project.

| Operation after `--project` | Behavior |
| --- | --- |
| `replay` | Simulate the selected revision at 48 kHz and print matched note releases. See [transport](docs/architecture/transport.md). |
| `save` | Atomically rewrite project.json, migrating a v1 one-based cursor to v2 zero-based. |
| `edit` | Read a complete arrangement from edit.json, truncate redo history and commit. |
| `undo`, `redo` | Move and save the cursor. Reject moves past either end. |
| `autosave` | Stage the edit in autosave.json without changing the primary. The caller triggers each snapshot. |
| `recover` | Explicitly replace a readable primary with the validated autosave of the same project ID. |
| `relink`, `resolve` | Validate relink.json and save bindings.json, or verify existing bindings. Print the number of tracks missing a port. |

A revision contains tracks, clips, tempo and meter maps and automation at
960 ticks per quarter note. Profile, script, asset and route IDs travel with
the song. Zero means unassigned. Only numeric references are portable.
[Local bindings](tests/fixtures/relink.json) map routes to port numbers and
assets to files named media-N where N is the local slot. No port opens.
This first media check accepts nonempty files up to 1 MiB. It does not decode
audio or verify content identity. Projects keep the latest 16 snapshots within
256 KiB. Copy out the primary before intentionally restoring an older autosave.
