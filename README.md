# Vids1

Write a video as a Markdown script; Vids1 renders it. A Godot project that reads `episodes/*.md`
(cast, scenes, dialogue, blocking, camera, sound, slides, data) and exports an MP4 with offline
voices, captions and music. Two stages share one script format:

- **2D**: flat cartoon characters, moods, styles (wide, vertical, square).
- **3D**: sets with marks and props, rigged or block-figure actors, an automatic camera and editor
  (master, over-the-shoulder, close-ups, reactions), moving props, data-driven reports.

```markdown
---
title: "The Last Cookie"
stage: 3d
set: kitchen_night
cast: { leo: leo, lucas: lucas }
---
## INT. KITCHEN — NIGHT {mood: tense}
[place: leo at door, lucas at chair]
[walk: leo to counter]
leo: (annoyed) The jar is empty. [shot: insert cookie_jar]
lucas: Prove it.
```

## Setup

1. [Godot 4.x](https://godotengine.org/) and `ffmpeg` on `PATH`.
2. Voices (local, offline; either or both):
   - **Kokoro** (natural, Apache-2.0): `tools/kokoro_tts.py install` puts a venv and the model
     in `~/Apps/kokoro/` (needs `uv`; uses an NVIDIA GPU when there is one, else the CPU).
     Voices are named `kokoro:<voice>` (`tools/kokoro_tts.py --list`,
     `tools/kokoro_tts.py say am_puck "Hello"` to audition one).
   - **Piper** (small, fast): [binary](https://github.com/rhasspy/piper/releases) at
     `~/Apps/piper/piper`, voices in `~/Apps/piper/voices/` (`tools/piper_voice.py <voice>`
     installs one and prints its license).
   Without a voice, lines play as tones. All engines, voices and who uses which:
   [`docs/voices.md`](docs/voices.md).
3. Optional big set assets: `tools/fetch_assets.py sets/<set>` (checksummed; see each set's `assets.json`).

## Use

```bash
./render.sh cookie_screenplay            # → output/cookie_screenplay.mp4
./render.sh cookie_screenplay --check    # call sheet + problems, in a second
./render.sh order_journey --tier previs  # fast grey-box draft
./render.sh cow vertical                 # 1080×1920
./render.sh blocky_demo --credits        # credits + share files only, no render
```

Every render ends with a credits card (`end_credits: card | roll | off`) and writes, beside the
MP4, `.credits.json`, `.jsonld` (schema.org) and `.description.txt` (share text with chapters).
Frontmatter for them: `based_on`, `based_on_url`, `author`, `license`, `remix_of`,
`description`, `tags: [..]`, `credits: { Music: .. }`. The MP4 carries the title and scene
chapters. The prep check flags non-commercial voices or assets.

Renders need a display (not `--headless`). In the editor, the **Vids Studio** dock lists
episodes and runs check, draft and render.

## Samples

- Cast: Leo and Lucas (`universes/leo_lucas/`), Sage, Glyph and the blocky farmer, devil and
  kid (`universes/public_domain/`).
- Episodes: `cookie.md` (2D), `cookie_screenplay.md` (3D), `order_journey.md` and
  `yard_report_demo.md` (business, data-driven), `blocky_demo.md`, `camera_moves_demo.md`.

## Docs

- [`docs/README.md`](docs/README.md): how it works, milestones, progress log.
- [`docs/timeline-spec.md`](docs/timeline-spec.md): script format.
- [`docs/plan-3d.md`](docs/plan-3d.md): 3D stage, actors (incl. blocky cast), camera, sets.
- [`docs/plan-templates.md`](docs/plan-templates.md): data templates; [`docs/plan-audio.md`](docs/plan-audio.md): planned audio sources.
- [`docs/plan-content-packs.md`](docs/plan-content-packs.md): public-domain packs (ideas); [`docs/plan-learning.md`](docs/plan-learning.md): course, live DIY, "how they did it" (ideas).
- [`docs/plan-media-library.md`](docs/plan-media-library.md): music, MIDI, sound, assets, shaders from free sources (ideas).
- [`docs/plan-studio.md`](docs/plan-studio.md): studio, screens, live and VR; [`docs/plan-house.md`](docs/plan-house.md): the house, a stage for reality shows (plan).
- Agent skill: [`vids1`](https://github.com/nofatetech/skills/tree/main/skills/vids1) in nofatetech/skills.

## Licenses

Code: MIT (`LICENSE`). Bundled third-party assets are CC0 (Quaternius Universal Animation
Library in `actors/ual/`, Poly Haven textures and skies); each folder has its `LICENSE.txt`.
Kenney kits are CC0 and fetched, not committed. Kokoro voices are Apache-2.0. Piper voices carry
their own licenses; some are non-commercial (`tools/piper_voice.py` prints each one).
