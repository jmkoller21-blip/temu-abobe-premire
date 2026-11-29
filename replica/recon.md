# Recon map: Premiere-lite (web / desktop)

Scope: A lightweight browser-based video editor for cutting basketball highlight reels — import clips, trim & cut, arrange on a timeline, add text/score overlays and music, export. Runs on an ancient HP Stream (2–4 GB RAM, eMMC, integrated graphics), so no server transcoding and no GPU-dependent effects.
For: The user, high school basketball highlight reels.
Date: 2026-11-29

## Size note

Full Adobe Premiere Pro is an XL desktop app (8 GB+ RAM, dedicated GPU, SSD, GPU-accelerated playback, multicam, color grading, After Effects integration, team projects). It will not run on an HP Stream and is not the slice we build. This recon scopes the **core editing loop only**, sized M (a few weeks). Everything Premiere-specific that can't run on this hardware is listed under "Out of scope."

## Sources

| # | source | URL | notes |
|---|---|---|---|
| 1 | Premiere Pro help center (editing basics) | https://helpx.adobe.com/premiere-pro/ | import, trim, timeline, export workflow |
| 2 | Premiere Pro pricing page | https://www.adobe.com/products/premiere.html | which features are gated (we ignore gated ones) |
| 3 | App Store / web walkthroughs | — | timeline + program monitor layout reference |
| 4 | User's own account | — | the user has used Premiere; their workflow is the core loop |

## Core loop

Import footage → trim and cut clips on a timeline → add text/score overlays and music → export a shareable highlight reel.

## Screens

| ID | screen | route / how to reach | purpose | key components | states seen |
|---|---|---|---|---|---|
| S01 | Home / project list | `/` | list past projects, start a new one | ProjectCard, NewProjectButton, empty state | empty, filled, error |
| S02 | New project | `/new` | name project, set resolution/fps | Input, Select (resolution, frame rate) | default, error |
| S03 | Import media | `/import` | drag/drop or pick video files | DropZone, file list, thumbnail strip | empty, loading, filled, error |
| S04 | Editor (main) | `/edit/:id` | timeline + preview + toolbar | Timeline, ProgramMonitor, Toolbar, Playhead | loading, filled, error |
| S05 | Clip trimmer | `/edit/:id/trim` (modal) | trim in/out points of a clip | TrimHandle, preview scrubber, time display | default, loading |
| S06 | Text overlay | `/edit/:id/text` (modal) | add score/player name text | TextInput, font/color pickers, position controls | default, filled |
| S07 | Music / audio | `/edit/:id/audio` (modal) | add background track | file picker, volume slider, fade controls | empty, filled |
| S08 | Export | `/edit/:id/export` | choose preset, render, download | preset Select, progress bar, download button | idle, rendering, done, error |

## Flows

```
F01 Create a highlight reel
    S01 home -> S02 new project -> S03 import media -> S04 editor
    happy path clicks: ~6
    edge: no files selected, file too large, unsupported format

F02 Trim a clip
    S04 editor -> S05 trimmer -> S04
    happy path clicks: ~4
    edge: clip shorter than requested trim, in-point after out-point

F03 Add score overlay
    S04 editor -> S06 text overlay -> S04
    happy path clicks: ~5
    edge: long text overflows safe zone

F04 Export and download
    S04 editor -> S08 export -> done
    happy path clicks: ~4
    edge: export fails on low memory, storage full
```

## Components

| component | variants | states | used on |
|---|---|---|---|
| Button | primary, secondary, ghost, danger | default, hover, focus, disabled, loading | all |
| ProjectCard | — | default, hover | S01 |
| DropZone | — | default, drag-over, error | S03 |
| Timeline | — | idle, playing, scrubbing | S04 |
| ProgramMonitor | — | idle, playing, error | S04 |
| Playhead | — | default, scrubbing | S04 |
| TrimHandle | left, right | default, dragging | S05 |
| TextInput | — | default, focused, error | S06 |
| PresetSelect | H.264 720p, H.264 1080p | default, open | S08 |
| ProgressBar | — | indeterminate, determinate | S08 |

## Inferred data model

```
Project  id, name, resolution, fps, created_at, updated_at
         evidence: S02 form, S01 project list
         confidence: high

Clip  id, project_id, file_name, file_url, duration_ms, width, height, codec
      evidence: S03 import, S04 timeline
      confidence: high

TimelineClip  id, project_id, clip_id, start_at, end_at, track, offset_ms, z_index
              evidence: S04 timeline arrangement
              confidence: high

Overlay  id, timeline_clip_id, kind (text|score), content, font, color, x, y, start_ms, end_ms
         evidence: S06 text overlay
         confidence: medium

AudioTrack  id, project_id, file_name, file_url, volume, fade_in_ms, fade_out_ms
            evidence: S07 music/audio
            confidence: medium

Export  id, project_id, preset, status (queued|rendering|done|error), output_url, created_at
        evidence: S08 export
        confidence: medium
```

Relationships: Project 1-n Clip, Project 1-n TimelineClip, Project 1-n AudioTrack, Project 1-n Export, TimelineClip 1-n Overlay, Clip 1-n TimelineClip.

## Feature matrix

See `features.csv`. Must: 8, should: 4, could: 3, skip: 4.

## Out of scope (cannot or should not be cloned)

- Premiere's source code, logos, branding, copy, and proprietary assets (never copied — clean-room only)
- Licensed content: stock music library, stock footage, Adobe Fonts (we use open/free alternatives or the user's own files)
- GPU-accelerated playback, multicam editing, Lumetri color grading, After Effects dynamic link, team projects — require hardware the HP Stream doesn't have
- Server-side transcoding and cloud storage — the HP Stream has limited upstream bandwidth and disk; everything renders client-side in the browser
- The Creative Cloud network and Adobe account system — not part of what we can rebuild

## Size

Screens 8, flows 4, entities 7. Hard parts: client-side rendering/export on low RAM, timeline performance with many cuts, large file handling on eMMC storage. Size: M (a few weeks) for the core loop; full Premiere feature set would be XL (rescope).

## Next step

`/replica-architect` — picks the stack, database schema and API for this clone.
