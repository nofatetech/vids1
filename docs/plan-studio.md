# Plan: Studio, screens, live and VR  [M17]

**Status: slices 1–3 built** (2026-12-12): `studio_a`, `[feed:]`, broadcast graphics, `User 1`
(see Built below). The rest is plan. It builds on the 3D stage
([`plan-3d.md`](plan-3d.md), M11): marks, setups, `cue()`, fetched assets, previs. The
interview, debate and "presenter with a screen" showcases in `plan-3d.md` §10 become sets of the
one studio described here.

**Goal:** a virtual TV studio that a small team can use every week. One stage, rebuilt for each
show like a real studio. Screens on the set show images, slides, video and data. Real people are
keyed in from ordinary footage, animated and scripted characters fill the other roles. The same
studio renders offline, runs live into OBS, and opens as a venue in VR or a browser.

**Bias:** what can ship next week comes first. Each level below is usable on its own.

**Priority (2026-12-12): scripts and videos first.** Slices 1–3 (the desk set, screens,
graphics) are the work now: write a script, render it wide, vertical and square. Packs from
outside the repo (slice 4) follow because a real show needs its own look. Keying, live, VR,
generators and the tools in §7 come after that, in that order, and stay in this plan so the
early slices don't block them.

---

## 1. Model: built like a real studio

| Layer | What it is | Where it lives |
|---|---|---|
| **Stage** | The empty building: floor, cyc wall, lighting grid, doors. Real dimensions in metres | `sets/<stage>/` (e.g. `studio_a`) |
| **Set** | Furniture and structures on a stage: desk, couch, podiums, risers, LED walls | a child scene the stage loads (`sets/studio_a/sets/desk.tscn`) |
| **Dressing** | The look: colours, logo textures, sign text, plants, day/night | a resource the set applies; packs bring their own |
| **Rig** | Lights as real fixture types (key, fill, back, LED panel, fresnel) and cameras with real lenses | `Rigs/` and `Setups/` children |
| **Surface** | A named screen, LED wall, sign or green panel on the set | `Surfaces/` children (`wall_main`, `side_l`, `desk_front`) |
| **Feed** | What a surface shows: image, video, slide, text, data, another camera | a directive at render time |

Episode frontmatter picks them: `set: studio_a`, `layout: desk`, `dressing: <id>`, `rig: soft_3pt`.
Real units matter: the same scene can then be used to plan a physical studio, and lenses and
fixtures behave the way crews expect.

## 2. The first format: the desk show

One set covers talk, panel and news. A rundown of segments:

| Segment | On screen |
|---|---|
| **Open / headlines** | The anchor at the desk; the main wall shows a headline image or clip |
| **The story** | The wall shows slides, photos, data or a screen recording; inserts cut to it full frame |
| **Guest / panel** | Remote guests on the screens, one or two per screen, like a newsroom video link; or keyed in at the desk |
| **Close** | Wide shot, logo on the wall, outro music |

Guests on screens need **no keying**: a recorded call or a phone clip goes straight onto a
surface. That's why it comes first.

The demo episode is `episodes/desk_demo.md`, an anchor on a made-up channel explaining how Vids1
turns Markdown into a video, using the repo's own renders as wall feeds.

## 3. Levels: usable at every step

| Level | What works | Needs |
|---|---|---|
| **0. Screens** | Animated anchor at the desk; media and guests on the surfaces | slices 1–3 |
| **1. Real people keyed in** | A real host or guest at a mark, from any phone or webcam clip | slice 5 |
| **2. Live** | The studio runs live in OBS; guests join on the screens; cues switch segments | slice 6 |
| **3. Audience and VR** | Browser and headset guests sit in the studio or at a drive-in | slices 7–8 |

## 4. Slices

Each slice ends with something that renders.

1. **`studio_a` stage + `desk` set.** Desk, chairs, main LED wall and two side screens. Setups:
   `wide`, `anchor` (medium), `two`, `wall` (insert), and the same four framed for 9:16
   (`v_wide`, `v_anchor`…). The auto-editor picks the vertical setups when the style is vertical.
   CC0 pieces only (Kenney, Quaternius, Poly Haven). Done: `desk_demo.md` renders wide and
   vertical with the anchor framed in both.
2. **Surfaces + `[feed:]`.** `[feed: wall_main image cow_loop.png]`, `[feed: wall_main video
   promo.mp4]`, `[feed: side_l text "Live from the desk"]`, `[feed: wall_main slide 3]`,
   `[feed: wall_main data kpi.sales | money]`, `[feed: wall_main off]`. `[shot: insert wall_main]`
   cuts to a surface full frame. Godot plays only Ogg Theora video natively, so the prep step
   transcodes feeds to `.ogv` once (cached by checksum). In 2D, `[feed:]` falls back to the
   existing `[slide:]`/`[media:]` path. The prep check lists missing feed files and unknown
   surfaces. Done: the demo shows an image, a video and data on three surfaces.
3. **Broadcast graphics layer.** A 2D layer above the 3D view: lower thirds
   (`[lower_third: "Ada Lovelace" "Guest, mathematician"]`), a corner logo (channel bug), a
   ticker, a clock, full-screen titles. Styles come from the dressing. It also works on the 2D
   stage.
4. **Packs from outside the repo.** Private sets, dressings, characters and media live in the
   producer's own folder, not here. `VIDS_PACKS=/path/a:/path/b` (or `packs:` in frontmatter)
   adds search roots for `sets/`, `universes/`, `media/`. Folders work during authoring. For
   shipping, a pack can be exported as a `.pck` and mounted with
   `ProjectSettings.load_resource_pack()`. A pack carries its own `LICENSES/`, and credits read
   them. Done: an episode outside the repo renders with a dressing from an outside pack.
5. **Real people: video-plane actor.** A character whose body is a video: `body = "video"`
   with a clip per take, stood or seated at a mark like any actor. Keying in a shader
   (chroma key with spill suppression and edge softness), so green-screen footage works directly.
   For footage without a green screen, `tools/matte.py` makes a green-background copy with
   MediaPipe selfie segmentation (Apache-2.0) before render. Lines from that person are the
   clip's own audio (`voice: clip`). Rules: keyed shots favour the setups the clip was filmed
   for (fixed camera, roughly matched height and lens); `rig:` can be matched to the clip's
   light. Done: a phone clip of a person speaks from the desk.
6. **Live mode + OBS.** `./live.sh <episode|set>` runs the set in real time at previs-level
   cost, in a window OBS captures (later: NDI or a virtual camera). OBS does the live keying of
   webcams and the streaming. A small bridge talks to **obs-websocket** (built into OBS 28+):
   rundown segments and `[cue:]` lines switch OBS scenes, show lower thirds, start and stop the
   stream. Live feeds (a call window, a webcam) go onto surfaces through OBS or Godot's camera
   feed where the platform supports it. Done: a 10-minute live test stream with three segments.
7. **Drive-in / VR slice.** A `drive_in` set: an open lot at night, a big screen, places to
   watch from (cars, benches, blankets, a rooftop), spatial audio from the screen. The screen
   plays a render or a stream through `[feed:]`. Two builds of one scene:
   - **Web** export (Compatibility renderer) with WebXR: opens from a link on a phone, a laptop
     or a standalone headset's browser; VR is optional, flat mode is the default.
   - **Native** OpenXR (Forward+), streamed to a standalone headset on Linux with WiVRn or ALVR.
   Then **2–10 people**: simple avatars, spatial voice, emoji reactions, with Godot's multiplayer
   (WebRTC for web, ENet for native). Godot XR Tools for movement and pointers. The same works
   for the studio as a venue: remote guests sit in the audience seats. Done: two people watch a
   render together, one in a headset, one in a browser.
8. **Audience.** Seats generated from a count and a riser shape; crowd figures as MultiMesh with
   a few idle loops; reactions as cues (`[audience: applause]`, `laugh`, `cheer`, `quiet`) that
   drive both animation and sound. A seat can hold a real attendee in a live or VR event.

### Built (2026-12-12)

- **Slice 1:** `sets/studio_a/` (built from code in metres). Instead of separate `v_` setups, the
  set frames its setups for the render's aspect ratio when it loads (`StudioSet.fit_camera`), so
  one set serves wide, vertical and square.
- **Slice 2:** `[feed:]` on `wall_main`, `side_l`, `side_r`, `desk_front`: images, any common
  video (ffmpeg → Ogg Theora once, cached in `user://feed_cache`), text slates, `off`. Files are
  found next to the episode, in its `media/`, or in `res://media`. Not yet: `slide` and `data`
  kinds, the 2D fallback, prep-check of feed files.
- **Slice 3:** `[lower_third:]`, `[bug:]`, `[ticker:]`, `[card:]`, and `[cue: dress name=… accent=…]`.
- **Cast:** `user_1` (blocky, detective look: new accessories `deerstalker`, `cape`, `coat`,
  plus `mask` and `magnifier`), voice recipe `@detective`.
- `render.sh` now renders episodes kept outside the repo by absolute path.
- **Slice 4: show packs** (`domains/script/show_pack.gd`). An episode says `show: <folder>`
  (relative to the episode, absolute, or under `$VIDS_PACKS`). The folder's `pack.md` frontmatter
  holds the look (`name`, `logo`, `bug: logo|"TEXT"`, `accent`, `deep`, `highlight`, `panel`), the
  segments (`intro`, `outro`, `intro_portrait: false` to skip the intro in vertical; `{{title}}`
  becomes the episode title) and defaults for any episode key (`stage`, `set`, `cast`, `language`…;
  the episode wins). `media/` holds feed files, the logo and sounds; `characters/` holds
  CharacterData `.tres` files (indexed alongside the universes). An episode can say `intro: off` /
  `outro: off`. Composition is text, before parsing; `render.sh` reads `stage`/`style` from the
  pack too. Studio additions for packs: `[cue: play sting.ogg]`, `[bug: logo.png]`, dress keys
  `deep`, `highlight`, `panel`, `logo` (shown on idle screens and title cards), and a beacon light
  in `studio_a` (`[cue: beacon on|off|dim|now off]`). New accessories: `pin`, `scarf`.
  Not yet: `.pck` packs, licences per pack file in credits.
- Demos: `episodes/desk_demo.md` (anchor + guest), `episodes/short_demo.md` (fast Short format).

## 5. Characters: real, animated, driven from outside

- **Real people first** (slice 5), animated hosts where nobody is filming, scripted characters
  (NPCs) for extras, audience and co-hosts.
- **Driven from outside.** A character can take its lines and moves from another program at
  run time (a socket or HTTP bridge in live mode), so an assistant or game AI can play a
  co-host, an usher or an audience member. In offline renders the same character reads from the
  script. One character id works across renders, live and events.
- **Public-domain skins** are costumes over the shared archetype rigs (M14,
  [`plan-content-packs.md`](plan-content-packs.md)). Public-domain films play on the drive-in
  screen and on studio walls as feeds.
- **Consent and labels.** No double of a real person (face, body or voice) without their written
  consent, and a way to withdraw it. Synthetic people get a visible label in credits.

## 6. Later: bigger worlds and a set builder

- **Build what the camera sees.** Each set has a budget (triangles, lights, draw calls), checked
  by the prep check. Detail goes near marks and setups; the rest is LOD, impostors and MultiMesh.
  Large worlds load as tiles.
- **Generators**: scripts that write a `set.tscn` from a list, a seed or data: rooms from a floor
  plan, audience risers, streets and blocks, a warehouse from a CSV. Free classic algorithms:
  noise, L-systems (trees), wave function collapse (layouts), boids (crowds, birds).
- **Geo**: buildings and roads from OpenStreetMap (ODbL: attribution, share-alike for derived
  databases) and terrain from free elevation data (Copernicus DEM, SRTM) as a grey-box to dress.
- **OpenUSD**: interchange only, glTF at run time. Blender converts USD ↔ glTF (§7).
- **Set builder in `addons/vids_studio`**: a palette of kit pieces with grid snapping, gizmos for
  marks, setups and surfaces, look through a setup, pack browser, rundown editor, a Go Live
  button. Grows from [`plan-studio-panel.md`](plan-studio-panel.md).
- **Add-ons to adopt** (pinned, vendored or fetched, licence checked; MIT/CC0 preferred):
  Phantom Camera (camera behaviours), ProtonScatter or Spatial Gardener (scattering), Terrain3D
  (ground), Godot XR Tools (VR), LimboAI or Beehave (NPC behaviour), a CSG/block-out tool. Add-ons
  edit and behave; the script grammar and the set format stay ours.

## 7. Tools around Godot: Blender, BIM, CAD

**Formats: one for each job, not one for everything.**

| Format | Role here | Why |
|---|---|---|
| **Godot scenes + glTF 2.0** | **The working format.** Every set, prop and actor Vids1 loads | Godot reads it natively; every tool exports it; open (Khronos) |
| **IFC 4.3** (BIM) | **Source for real places**: a studio, venue or building that exists or will be built | Real-life meaning (walls, spaces, storeys, properties, permanent ids), an ISO standard; buildings stay true to the real place |
| **STEP** | Source for real objects made to measure (products, machines) | The CAD standard for parts |
| **DXF** | Source for 2D floor plans | Every CAD tool reads and writes it |
| **OpenUSD** | Interchange only, when a film or 3D pipeline outside asks for it | Strong for film layers, but Godot doesn't read it and nothing here needs it yet |

If one source standard must lead, it's **IFC for anything real**. Made-up sets, characters,
cameras, lights and animation aren't BIM: they stay Godot scenes and glTF. A set made from IFC
keeps each element's IFC `GlobalId` in its glTF extras, so the set can be re-imported when the
building changes.

Godot renders, runs live and hosts events. Modelling, dressing, buildings and parts are made in
the tool that is best at them, and reach Godot as files in open formats. Every tool must run
headless or from a CLI or MCP server so an agent can drive it, and must be swappable.

| Tool | Job here | In / out |
|---|---|---|
| **Blender** | The workshop: model and dress sets, UVs, baked lighting, LODs, retarget animation clips, geo import (OSM add-ons), USD conversion. Batch jobs with `blender --background --python` | `.blend`, glTF, USD, FBX → glTF |
| **Bonsai** (formerly BlenderBIM) and **IfcOpenShell** | Real buildings and venues as IFC: a real studio, hall or warehouse becomes a set and stays a model of the real place | IFC 4.3 → glTF |
| **FreeCAD** | Parametric real objects: products, machines, robots, furniture made to measure. Headless with `FreeCADCmd` and Python; also an IFC/BIM workbench | STEP, FCStd → glTF |
| **2D CAD** (e.g. ArtCraft's CADCraft, early development: DXF/DWG, a CLI and an MCP server) | Floor plans; a generator extrudes walls and doors from a DXF into a grey-box set | DXF → generator → `set.tscn` |

**One convention for set data: glTF extras.** A Blender add-on (`tools/blender/vids1_set/`)
tags objects as a mark, seat, setup (camera), surface, prop, light rig or path through custom
properties that export as glTF `extras` under a `vids1` key
(`{"vids1": {"kind": "surface", "name": "wall_main"}}`). An import step in Godot turns them into
the set's `Marks/`, `Setups/`, `Surfaces/`, `Props/` and `Paths/`. The same works for any tool
that writes glTF extras, so a set can be laid out in Blender, Godot's set builder or a generator,
and opened in the other. It follows the extras pattern other glTF pipelines use for record ids,
so twins-style data can sit beside it under its own key.

**Licences:** Blender add-ons that use `bpy` are GPL, so the add-on carries its own GPL `LICENSE`
in its folder (the rest of Vids1 stays MIT). FreeCAD is LGPL, IfcOpenShell LGPL. Files made with
these tools are not bound by the tools' licences.

## 8. Rules

- This repo is public: CC0/CC-BY assets only, made-up channels and people in samples. Brands,
  shows and real people's footage live in packs outside the repo (slice 4).
- Commercial-safe voices, music and assets by default; non-commercial ones stay labelled.
- Feeds are checked like assets: a missing file or an unknown licence is a prep-check error.

## Open questions

1. Rundown file: a `rundown.md` that includes segment scripts, or segments as `## Segment:`
   headings in one episode?
2. Surfaces as `Surfaces/` children with a `Surface` script, or any `MeshInstance3D` with
   `metadata/surface = true` (like seats)?
3. Live keying: in OBS only, or also in Godot so live and offline look the same?
4. Web build: one scene exported twice (web + native), or a lighter `_web` variant per set?
