# Plan — Free media library: music, MIDI, sound, assets, shaders  [M16]

**Status: ideas.** The media side of the public-domain library in
[`plan-content-packs.md`](plan-content-packs.md) (M14) and the course in
[`plan-learning.md`](plan-learning.md) (M15). How sounds are *looked up* (private media folder →
universe → project) is already planned in [`plan-audio.md`](plan-audio.md) (M13); this plan is
about **what fills those folders** and where it comes from.

Rules carried over (locked elsewhere, repeated here because every idea below depends on them):
- **CC0, public domain, or ours** for anything committed to this public repo. CC BY is allowed
  only with a credit line (see §7); share-alike, non-commercial and "royalty-free but no
  redistribution" licenses stay out of the repo (private media folder only).
- **No network at render.** Everything is fetched or generated ahead (`assets.json`,
  `tools/fetch_assets.py`) and cached; generated audio is seeded and byte-identical.
- One `LICENSES/<id>.md` per sourced item: source URL, author, license, credit text.

## 1. Music

### 1a. Public-domain compositions, our own renders (the main route)
The composition is PD, but every **recording and every MIDI sequencing can carry its own
copyright**. So we prefer to render the score ourselves:

- **Scores as data:** OpenScore (CC0 MusicXML: lieder, string quartets, piano), Mutopia Project
  (LilyPond/MIDI; take only the ones marked Public Domain), IMSLP scores of PD works (the scan
  is a reference; we transcribe or use a CC0 edition).
- **Render offline:** MusicXML/MIDI → FluidSynth with a permissive SoundFont (FluidR3_GM: MIT;
  MuseScore_General: MIT; GeneralUser GS: free license, check terms) → OGG in the cache. Seeded,
  so re-renders match. A `tools/music_render.py` like `piper_voice.py`.
- **Mood map:** a curated cue list per mood, e.g. tense → Grieg *In the Hall of the Mountain
  King*; calm → Satie *Gymnopédie 1*; comic → Joplin rags; formal → Bach; Gothic → Bach
  *Toccata in D minor*, Saint-Saëns *Danse macabre*; wonder → Debussy *Clair de lune*;
  chase → Rossini *William Tell* finale; sad → Chopin *Prelude in E minor*. Instrument choice
  (piano, strings, chiptune) becomes part of the style.

### 1b. Generated music (ours by construction)
- **Mood score generator:** chord progression + tempo + instrument set per mood, seeded per
  episode/scene. Simple and dull at first; good enough as a bed under dialogue.
- **Leitmotifs:** a short melody on each character (`motif:` in `CharacterData`, as ABC
  notation or a few MIDI notes). It plays on an entrance, gets a minor-key variant in `tense`.
  Classic animation technique and a lesson for the course (M15).
- **Mickey-mousing:** hits on actions the Director already knows (a `[walk:]` gets footstep
  notes, a fall gets a descending run).
- **Stingers and jingles:** 1–3 s motifs for transitions, title cards and the Vids1 logo.
- **Traditional tunes:** folk melodies are PD, but a transcription may not be; write our own
  ABC from the melody.

### 1c. Recordings
- Musopen (filter PD/CC0), Wikimedia Commons audio (PD), Free Music Archive (filter CC0).
- **Old recordings:** in the US, sound recordings become PD 100 years after publication (Music
  Modernization Act), so recordings up to 1925 are PD there as of 2026. Library of Congress
  National Jukebox and the Internet Archive 78 rpm collection. US-only; not worldwide.
  These are the right sound for the film-history stories (M15 §3).
- Incompetech (Kevin MacLeod) is CC BY: allowed with a credit line, not CC0.

## 2. Sound effects and ambience

- **CC0 libraries:** Kenney audio packs, Freesound (filter CC0), OpenGameArt (filter CC0),
  Sonniss GDC bundles are royalty-free but **not redistributable**: private media only.
  BBC Sound Effects (non-commercial) and Pixabay (own license): not in the repo.
- **US government (public domain):** National Park Service sound gallery (animals, geysers,
  wind), NOAA (whales, weather, ocean), NASA (launches, mission audio, "sounds" of space).
- **Generated sfx:** an sfxr-style generator (blips, jumps, coins, lasers, explosions) and
  simple synthesis (whoosh, thud, click, wind, rain noise). Seeded and cached. This is where the
  current procedural placeholders in `AudioLibrary` grow up.
- **Our own foley:** a starter kit we record (footsteps on wood/gravel/snow, door, knock, paper,
  cloth, cutlery, bottle), recorded with the M13 workflow and released CC0 in the repo. Also a
  course lesson (M15).
- **Ambience beds per set:** each generic set ships its loop (forest, market crowd, castle
  hall, rain on a hut, harbor, lab hum, night crickets).
- **Catalog:** `audio/catalog.json` (id, kind, tags, mood, length, loop, license, source) so
  `[sfx: door_knock]` names are discoverable, the Studio can list them, and the prep check can
  suggest the nearest match for a missing name.

## 3. Voices

- **LibriVox:** its audiobook recordings of PD texts are themselves public domain. A real human
  narrator for Aesop, Grimm, Tolstoy, Holmes, Shakespeare. Fits M13 "recorded takes": cut the
  chapter into lines with forced alignment (Whisper/aeneas), then lip-sync as usual.
- **Piper:** only commercially safe voices in shipped samples (ljspeech, joe, norman, john,
  alba with credit). A default voice per archetype (M14 §3).
- **Historic speech audio:** PD recordings of real speeches (US government archives) for the
  "how they did it" stories, clearly labeled as archival.

## 4. Visual assets

- **3D models:** Kenney, Quaternius, Poly Haven (models, HDRIs, textures), ambientCG, Poly Pizza
  and Sketchfab (filter CC0; much is CC BY). **Smithsonian Open Access 3D** (CC0 scans: the
  Wright Flyer, Apollo 11 command module, fossils, instruments) and **NASA 3D resources**
  (PD): perfect props for "how they did it".
- **Skies and lighting:** Poly Haven HDRIs mapped to moods (dawn, noon, dusk, overcast, night).
- **2D art and illustrations:** Wikimedia Commons (PD art), Met Open Access, Rijksmuseum, Art
  Institute of Chicago, Cleveland Museum (all CC0 for PD works), NYPL Public Domain Collections,
  British Library Flickr, Library of Congress, Old Book Illustrations, Project Gutenberg book
  plates. **Biodiversity Heritage Library** (PD natural-history plates) for animal cutouts in
  the Aesop pack. The original illustrations (Tenniel, Denslow, Doré, Paget, Crane, Rackham
  pre-1931) are also the safe look reference.
- **Film footage:** early films (Méliès, Lumière, pre-1931 shorts), Prelinger Archives (many
  PD), NASA and other US government footage. Uses: a TV or cinema screen inside a set, and the
  film-history lessons.
- **Fonts:** OFL (Google Fonts) and PD typefaces; period fonts for intertitles and title cards.
- **Icons and emoji:** Kenney icons (CC0), Noto Emoji (OFL). OpenMoji (CC BY-SA): no. The
  `[prop:]` emoji idea belongs to the showcase work (M12).

## 5. Shaders and looks

Existing: `anaglyph`, `bw`, `crt` (style) and the grade. The showcase work (M12) owns `chalk`,
`retro_fps`, `toy` and the `shader_3d` slot; anything below that overlaps goes to them as a
suggestion, not built twice. We write our own: Shadertoy's default license is CC BY-NC-SA, and
godotshaders.com varies per shader (many CC0; record each in `LICENSES/`).

**Period looks** (pair with the film-history lessons):
- `silent`: bw + flicker + scratches + gate weave + vignette; iris-in/out transitions and
  intertitle cards. Plays the Méliès and Lumière stories.
- `sepia` / `daguerreotype`, `two_strip` (1920s Technicolor), `newsreel`, `vhs`.

**Storybook looks** (pair with the packs):
- `storybook`: watercolor wash + paper texture + soft edges.
- `engraving`: hatching and cross-hatching (Doré, Tenniel feel).
- `shadow_theater`: silhouettes on a backlit screen (the 1920s cut-out animation tradition).
  Great for myths and fables; actors need only a silhouette.
- `toon` / `cel` (3D material: flat bands + inverted-hull outline), `comic` (ink + halftone),
  `stained_glass`, `woodcut`, `oil` (Kuwahara).
- `stop_motion`: animate on twos + tiny per-frame jitter (seeded). Cheap, charming.
- `paper_cutout` / toy theater: flat cards on layered planes.

**Teaching looks** (the "making of" mode for M15):
- `wireframe`, `depth`, `normals`, `xray` (show the rig through the body), `marks` (show stage
  marks and paths), `safe_areas` (title and action safe), `thirds` grid overlay. Render the same
  shot clean and "x-rayed" side by side.

**Mood and lens effects** (some may belong in the grade): fog and god rays (Gothic), night
vision, thermal, chromatic aberration, anamorphic flare, letterbox for `cinema` framing,
tilt-shift (M12 `toy`).

**Transitions:** iris, wipe, page turn (storybook), clock wipe, whip-pan blur, dissolve,
dip-to-black.

## 6. Tools

- `tools/music_render.py` (MusicXML/MIDI/ABC → OGG with a SoundFont, cached).
- `tools/sfx_gen.py` (seeded sfxr-style and noise synthesis → WAV).
- `tools/librivox_cut.py` (chapter audio + text → aligned line takes).
- `tools/media_fetch` sources in `assets.json` for the sites above (checksummed, license
  recorded on fetch).
- A catalog check: every committed media file has a `LICENSES/` note and a catalog entry.

## 7. Credits, metadata and sharing

Credits are the license record made visible, and they double as the share and discovery layer:
every video says what it's made of, what it's based on, and where it came from, in a form
people, platforms and search engines can follow.

### Built (first slice, `domains/credits/`)

Gathered from what the episode actually uses, so they can't drift:
- **Groups:** story (`based_on`, `based_on_url`, `author`, `license`, `remix_of`,
  `description`, `tags`, extra `credits: { Label: text }`), cast (character, universe, each
  voice model and its license), sets/models/art (set `LICENSE.txt` notes, `assets.json`
  entries, the 3D rig, `universes/<u>/LICENSES/<id>.md`, `media/LICENSES/<name>.md`), sound
  (names used; procedural for now).
- **Rendered:** after the last line, a 4 s **card** (default), a **roll**, or **off**
  (`end_credits:` in the frontmatter, `--end-credits` on render.sh). Sources are grouped by
  author and license ("Poly Haven (CC0) · Quaternius (CC0)"); type shrinks to fit any aspect.
- **Sidecars** beside the MP4: `.credits.json` (cast, voices, sources, licenses, lineage,
  chapters, `commercial_use`, `script_sha256`), `.jsonld` (schema.org `VideoObject`:
  `isBasedOn`, `citation`, `character`, `hasPart` clips, `license`, `keywords`),
  `.description.txt` (logline, based-on link, YouTube chapters when valid, credits, tool link,
  hashtags incl. `#MadeWithVids1`).
- **In the MP4:** title, artist, description, synopsis, copyright, comment, and **scene
  chapters** (each `## Scene` is a chapter; the credits are the last one).
- **Prep check:** a `Credits:` line (sources, end-credits mode, commercial use) and a warning
  for every non-commercial or unknown-license part (e.g. the ryan voice, CC BY-NC-SA).
- `./render.sh <ep> --credits` writes the sidecars and prints the description without rendering.
  `tools/piper_voice.py` now saves each voice's MODEL_CARD so credits can read its license.

### Possibilities (network effects, connections, sharing)

**Connections:**
- **Credits index:** scan every `output/*.credits.json` into a graph: videos per character,
  per source work, per set, per asset author. "Everything based on Tolstoy", "every Fox video".
- **Obsidian notes** per source work, character and asset author, with backlinks to the
  episodes that use them (the vault already works this way).
- **Wikidata IDs** (`based_on_wikidata: Q…`) so the source work joins the world's knowledge
  graph and its pages; same for real people in "how they did it" stories.
- **People registry** (`people/<id>.md`: name, role, handles per platform) and a `crew:`
  frontmatter (writer, director, voice actors from M13 takes, translators). People share
  videos they're credited in; credit with their handles.

**Lineage and remix:**
- `remix_of` chains into a **remix tree**; a Studio "Remix" button copies an episode and fills
  `remix_of` and the upstream credits automatically.
- **Open source video:** publish the episode `.md` + credits next to the video so anyone can
  re-render or remix it; a "Remix this" link and **QR code** on the end card.
- **License compatibility check:** if any source is BY-SA, suggest the video be BY-SA; if any
  is NC, the video can't be commercial (already flagged); CC BY sources must be listed with a
  license link (the card and description do).

**Sharing:**
- **Per-platform share text:** `--share youtube|shorts|tiktok|reels|x|bluesky|mastodon|linkedin`
  (length limits, hashtag counts, chapters only where supported, UTM-tagged links).
- **Subtitles:** SRT/VTT from the lines (accessibility, SEO, and M6 translations).
- **Thumbnails / poster:** a picked frame + title; a contact sheet for review.
- **Web page per video:** a static page (player, JSON-LD, script, credits, Remix link), e.g. on
  GitHub Pages; series pages with `CreativeWorkSeries` JSON-LD from the show/season.
- **Feeds:** RSS for a show; an audio-only podcast render with the same credits.

**Trust and provenance:**
- **AI disclosure:** platforms ask whether voices/visuals are synthetic; a `synthetic:` field
  in the metadata and an optional "Synthetic voices" line on the card.
- **C2PA content credentials:** a signed manifest (tool, sources, script hash) embedded in the
  MP4, so the credits travel with the file.
- **Script hash** (built) lets a page prove which script a video came from.

**Studio:** a Credits tab (preview the card, copy the description, warnings), and credits
localized with M6.

## 8. Slices

1. ~~**Credits:** end card/roll, sidecars, MP4 tags + chapters, commercial-use check.~~ Done.
   **Catalog:** `audio/catalog.json`, license-note check for every committed media file.
2. **Music render pipeline:** FluidSynth + SoundFont, 8 PD cues mapped to moods.
3. **CC0 sfx/ambience starter kit:** Kenney + NPS + generated, 30 sounds, one bed per set.
4. **`silent` look + iris transition + intertitles** (unblocks the film-history pilot in M15).
5. **Leitmotifs** on characters.
6. **LibriVox narrator** pilot on one Aesop fable (needs M13 takes).
7. **Storybook and shadow-theater looks**; teaching looks with the course.

## Open questions

- SoundFont choice: one General MIDI set for everything, or a small curated set per style?
- Allow CC BY in the repo (with the credits card), or keep the repo strictly CC0/PD and CC BY in
  the private media folder?
- Which looks go to the showcase work (M12) versus core?
