# Decide where a change belongs

Start with the musician's observable outcome. Check the installed package
catalog and public contracts before designing an API. Ask whether a second
application could use the proposed behavior without knowing about PipeTrack.

| Responsibility | Owner |
| --- | --- |
| Track edits, voice allocation policy, tempo map, device profiles and patch recall | PipeTrack |
| General MIDI parsing, audio device access, sample processing, GPIO or timing APIs | [pipelang-packages](https://github.com/Dockpipe-Industries/pipelang-packages) by default |
| Missing language semantics, compiler support, native interop or runtime primitives | [PipeLang](https://github.com/Dockpipe-Industries/pipelang) |
| Reusable view contracts and controls | PipeView and [PipeKit](https://github.com/Dockpipe-Industries/pipekit) |
| Generic application hosting, permissions and device management | [DockPipe](https://github.com/Dockpipe-Industries/dockpipe) |
| Manifest, optional host entry points and workflow wrappers for this application | PipeTrack's DockPipe package |

For example, parsing a pitch-wheel event is a library operation. Choosing
which free oscillator should play that bent note belongs to the DAW.

For a missing shared feature, record a minimal independent example, expected
behavior and targets in the owning backlog. Link the dependency to the
PipeTrack story. Qualify the upstream feature independently, then consume
a published version with verified integrity and demonstrate a clean build.
Keep local overrides, sibling paths and vendored implementations out of
committed builds. Continue unrelated work while a dependency is pending.

Keep the session and engine internal. The optional package delegates to the
same application. It must never become a parallel engine or a runtime dependency
of the standalone executable.
