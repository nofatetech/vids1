# Plan: Music videos, characters play the notes  [M20]

**Status: plan only** (2026-12-21). Nothing is built. It builds on the music rendering planned in
[`plan-media-library.md`](plan-media-library.md) (M16, `tools/music_render.py`), the 3D stage and
clip library ([`plan-3d.md`](plan-3d.md), M11) and the studio ([`plan-studio.md`](plan-studio.md),
M17).

**Goal:** give Vids1 a MIDI file (or a score) and a cast, and get a music video in which a
character plays every note. Each MIDI track goes to one performer. Four tracks can be four copies
of the same character, the one-man-band grid. Every note-on triggers a short "play this note"
motion that lands exactly on the note. The same pipeline plays covers, our own songs and
pre-sequenced parts.

**Bias:** a short, clean, in-sync piece beats a long, busy one. One instrument rig done well, then
the next.

---

## 1. Decisions

- **The song is the clock.** Dialogue stays the clock for episodes
  ([`timeline-spec.md`](timeline-spec.md)). A music video scene switches to a **song clock**: the
  MIDI tempo map converts ticks to seconds (tempo changes included), and everything (notes,
  cuts, lights, captions) hangs off bars, beats and notes. Dialogue lines inside a song scene are
  Points on that clock.
- **The MIDI is the truth for timing.** The audio is rendered from it (default) or aligned to it
  (a real recording, §5). Never the other way round in v1.
- **Motion is procedural first.** Our characters are rigs, so each note is built from a pose, not
  cut from footage. A clip-per-note library (§3b) is the second route, for real footage and for
  looks a rig can't do.
- **Notes are events with a lead.** A strike that starts at note-on reads as late. Each rig
  declares an anticipation time; the scheduler starts the motion that much earlier. Offline
  render makes this free.
- **Commercial-safe by default.** PD compositions we sequence or transcribe ourselves, our own
  songs, CC0. Covers of protected songs are a licensing question (§7), not a technical one.

## 2. Song clock

```
MIDI (SMF 0/1)  ──►  tempo map + time signature + markers + lyrics
                ──►  note events: track, channel, pitch, velocity, t_on, t_off (seconds)
                ──►  controller events: CC64 sustain, CC1/CC11 expression, pitch bend
```

- `domains/music/` (new): `midi_reader.gd` (or a Python pre-pass that writes `song.json`, easier
  to test), `song_clock.gd` (bar/beat/tick ↔ seconds), `note_scheduler.gd`.
- **Pre-pass in Python** (`tools/song_prep.py`, using `mido`, MIT): MIDI or MusicXML in, a cached
  `song.json` out (notes, tempo map, markers, lyrics, per-track stats such as range, density,
  polyphony). Godot reads JSON only. MusicXML goes through music21 (BSD) or MuseScore CLI.
- **Markers** (`verse`, `chorus`, `solo`) become sections the script and camera can name.
- **Lyric events** become karaoke captions (word timing for free) and visemes for a singer.
- Frame rate: songs render at 60 fps by default (`movie_writer/fps` per render); see §4.

## 3. Performers

### 3a. Instrument rigs (procedural)

A rig maps the musical event to the body. One rig per instrument family, any character can wear it.

| Rig | Pitch maps to | Velocity | Duration | Notes |
|---|---|---|---|---|
| **keys** (piano, synth, organ) | hand position along the keyboard, finger per key | strike height and speed | key held down | two hands split at a point that follows the part; CC64 → foot |
| **drums** (GM channel 10) | GM drum note → pad (kick, snare, hats, toms, cymbals) | stick height | n/a (one-shot) | four limbs assigned by a sticking rule; hat pedal from note 44 |
| **bass / guitar** | string + fret (lowest-fret rule, hand position smoothed) | strum/pluck size | fret held | strum vs pick from note density; bend from pitch bend |
| **mallets** (xylophone, marimba, bells) | bar position | mallet height | n/a | two or four mallets |
| **wind / brass** | fingering (simple per-octave poses) | cheeks / body lean | breath held | breath before phrases (gap detection) |
| **voice** | mouth shapes from lyrics (visemes) | mouth size | vowel held | reuses the `Mouth` / rigged mouth path |

Each rig declares: `anticipation` (seconds before note-on, about 0.08–0.15), `release`, the range
it can play, `max_simultaneous` (fingers, limbs), and its `idle` (what the body does between
notes).

- **Chords and impossible parts.** When a part needs more notes at once than the rig has, the
  scheduler drops the least important ones (inner voices first) *visually* only, or the script
  splits the track onto an extra copy (on-concept and funny).
- **Fast passages.** Below a threshold (about two frames between notes) the rig switches to a
  fast mode: tremolo, a strum, a blur trail, instead of drawing every hit.
- **Between notes the body lives.** Breathing, head bob on the beat, a glance at the other copies,
  a reaction to a big fill on another track. Silence never freezes a performer.

2D stage: the same rigs as flat cut-outs (a keyboard strip, a drum kit sprite set) with hands
moved by the scheduler. 3D stage: the rigs drive IK targets on the rigged/blocky bodies.

### 3b. Clip-per-note library (the sampler route)

A folder of short clips, one per pitch (or per drum pad, per velocity layer), each with a known
hit frame. The scheduler places each clip so its hit frame lands on note-on and trims or holds it
for the note's length.

- Sources: pre-rendered from a rig (cheap to re-use across many songs), or **real footage** of a
  person playing each note (keyed with the M17 level 1 path). This is the classic "one person
  plays every part" video, done from a MIDI file.
- `tools/clip_slice.py`: one long take of a person playing a scale → onset detection → one clip
  per note with its hit frame. Notes the take misses fall back to the nearest pitch, shifted.

## 4. Picture: layout, camera, light

- **Layouts:** `grid` (2×2, 3×3, auto for N tracks, per aspect: wide 2×2, vertical 1×4 or 2×2),
  `stage` (3D band on `studio_a` or a place), `solo` (one performer at a time, cut by activity).
- **Auto camera:** cut to or push in on the track carrying the melody (highest note density
  in the upper range, or a `lead:` marker). No cut faster than a bar unless the script asks.
- **Beat-reactive look:** light pulses, background, grade and camera moves on beats and
  accents from the same clock. This turns a performance into a music video.
- **Panning follows the frame:** each track is panned to where its performer sits on screen.
- **Frame rate:** 60 fps for songs. A 16th note at 180 BPM is 83 ms, about 2.5 frames at 30 fps.

## 5. Sound

- **Default: render from the MIDI.** `tools/music_render.py` (M16) with FluidSynth and a
  permissive SoundFont (FluidR3_GM or MuseScore_General, MIT), per-track stems so each performer
  can be mixed, muted or soloed. Seeded, cached, loudness to the existing `--lufs` target.
- **A real recording:** the MIDI must follow it. Options, simplest first: a tempo map plus an
  offset typed in the script; beat tracking to build the tempo map (librosa, ISC);
  transcribe the stems to MIDI (Spotify basic-pitch, Apache 2.0) and clean by hand.
- **Vocals:** TTS can't sing. Options: instrumental only, a recorded vocal, or a singing synth
  (DiffSinger / OpenUtau voicebanks, each licence checked for commercial use, as with voices).
- **Swing and feel:** humanize stays in the MIDI; the picture follows the notes as written.

## 6. Script grammar (sketch)

```markdown
---
title: Maple Leaf, by four Leos
stage: 3d
song: maple_leaf.mid          # or .musicxml; audio rendered unless `audio:` is set
---

## The band  {layout: grid}
[band: piano→leo keys, bass→leo bass, drums→leo drums, melody→leo mallets]

[section: A] [camera: auto]
[section: B] [camera: solo melody] [light: pulse beat]
leo@drums: (grin) Take it, me!
[section: trio] [layout: stage]
```

- `[band:]` assigns tracks (by name or number) to `character rig` pairs; one character can appear
  many times.
- `[section: x]` jumps to a MIDI marker; directives on it fire at the marker's time.
- `alias@track:` lets one copy speak.

## 7. Rights (read before choosing a song)

- A cover we sequence ourselves is still the composer's song. A video needs a **sync licence**
  (harder to get than the mechanical licence for audio-only covers). Platforms' music deals don't
  cover commercial use or other channels.
- MIDI files found online carry the sequencer's own copyright. Use them only with a clear licence.
- Safe sources: PD compositions transcribed or taken from a CC0 edition (OpenScore, US works
  published 1930 or earlier as of 2026; check other countries), our own songs, CC0 music.
- The credits card (M16) lists composer, arranger, sequence source and SoundFont. The prep check
  warns when a song has no licence note, the same as other media.

## 8. Checks

- **Sync check:** onset detection on the rendered audio (per stem) vs the strike frame of each
  note in the render log. Warn above one frame of drift; fail above two.
- **Playability check:** per track, notes outside the rig's range, chords above
  `max_simultaneous`, passages that need fast mode. Reported in the call sheet.
- **Licence check:** song, sequence and SoundFont each have a licence note.

## 9. Levels

- **Level 0 (spike):** one PD rag from MusicXML → `song.json` → FluidSynth stems. 2D grid of four
  copies, `keys` and `drums` rigs only. Sync check passes. Wide, vertical and square.
- **Level 1:** `[band:]`, `[section:]`, auto camera, beat-reactive light, 60 fps renders, panning.
  `bass/guitar` and `mallets` rigs. 3D stage version.
- **Level 2:** lyrics → karaoke captions and a singing mouth; clip-per-note library and
  `tools/clip_slice.py`; Shorts cut (30–60 s chorus, vertical).
- **Level 3:** real recordings (tempo map, beat tracking, basic-pitch); real-footage performers.
- **Level 4: live.** A MIDI keyboard in, the character plays in real time, out to OBS (M17 level
  2). Hooks into `omarchy-studio-control`, which already handles MIDI on the studio desk.

## 10. Open questions

- MIDI parsing in Godot (GDScript reader) or only the Python pre-pass? (Leaning pre-pass.)
- One SoundFont for everything, or per-style sets? (Shared with M16.)
- Singing: worth a singing synth in v1, or instrumental until a real vocal is needed?
- Does the song clock replace the Director's playhead for a scene, or run beside it with
  dialogue as Points? (Leaning: replaces it for `song:` scenes.)
