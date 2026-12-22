# Plan: Looks, silent films, genre sets and an HTML script format  [M22]

**Status: plan only** (2026-12-22; IFC sets and the guide added the same day). Nothing here is built yet. Other milestones still on
unmerged branches: M18 house, M19 places, M20 music video, M21 story.

**Goal:** characters that are neither blocks nor attempts at realism, one shared look per film, a
silent-film mode (no TTS, intertitles, mime acting), reusable genre set packs, and a richer
script format. Every step works on its own. Open Channel is the first film to use them.

**Order:**
1. Look spike
2. Deco Metropolis set pack
3. Silent mode
4. HTML front-end

Slices 3 and 4 depend on each other: inline cues are what make mime timing writable.

---

## 1. Look = three dials

A **look** is a resource (`looks/<id>/look.tres`). A film picks one (`look:` in frontmatter, or
`look=` on `<film>`), and `render.sh --look <id>` overrides it for a single render.

| Dial | Options | Notes |
|---|---|---|
| **Body** | `blocky` (built), `puppet` (new), fetched glb | `PuppetBody`: rounded parts (capsules, spheres, bevelled boxes) on the UAL bones, built like `BlockyBody`. Keeps every clip, `[anim:]`, sit, walk and look-at. Shape language: big head, chunky hands, readable silhouette (vinyl toy or clay animation) |
| **Face** | pixel (built), `drawn` (new) | 2D face on the 3D head: sprite sheet with eyes, brows and mouth shapes. Driven by mood/emote and the voice's mouth signal. Most of the expression comes from the face |
| **Render** | `flat`, `toon`, `ink`, `painterly`, `silent`, `noir` | Toon: lighting ramp in the actor material. Ink: a post-process edge pass (depth and normal Sobel) as a Godot 4 compositor effect, so sets and actors share one line. Extras: Kuwahara (painterly), halftone/engraving, actors animated "on twos" (stop-motion feel) |

The `silent` render look builds on the existing `bw` and `grade` shaders. It adds:
- grain
- flicker (exposure jitter per frame)
- gate weave (sub-pixel frame shake)
- vignette
- scratches
- iris in/out as a transition

**Slice 1, the look spike:** render the same `backlot_night` scene in `toon+ink`, `silent` and
`noir`, then compare them on a contact sheet. Then build `PuppetBody` and the `drawn` face,
render once more, and decide.

## 2. Silent mode

Turned on with `mode: silent` in frontmatter. It's language-neutral: translating a film means
swapping the intertitle text, which fits the global-first strategy.

- No TTS. A line in a silent scene still moves the mouth and body for an estimated duration
  (reading speed), and becomes an intertitle only when the line is marked `title`.
- `<intertitle>` / `> TITLE:` card: period frame and font, hold time from word count.
- Mime animation set: `double_take`, `shrug_big`, `fist_shake`, `tiptoe`, `swoon`,
  `slip`, `chase_run`, `tip_hat`, `peek`. These are added to the shared UAL library as
  `[anim:]` aliases.
- Speed: render at 24 and play actors at about 1.2x ("undercranked"). This setting belongs to
  the look, not the script.
- Score, commercial-safe only:
  - public-domain compositions in CC0 recordings
  - or MIDI through M20 (music video)
  - one theme per character (leitmotif), matched to the scene's `mood`

## 3. Genre set packs (original, not recreations)

The 1920s films that inspired this are public domain in the US. In the EU they're protected until
70 years after their authors' deaths: Metropolis and The Kid until about 2047. The Chaplin estate
enforces trademark on the Tramp. So we take the **genre** and never copy a specific film's
characters, sets, shots or title designs.

| Pack | Spaces | First use |
|---|---|---|
| `deco_city` | tower lobby, executive floor, elevated road, machine hall, shift-change gate | Open Channel: the company tower, and the facility as the machine hall |
| `expressionist_town` | crooked alley, steep stairs, rooftop, attic | Shadows painted onto the set, plus a **shadow actor**: a character's shadow that can play its own beats |
| `tenement_street` | street with lamp, attic room, corner shop, beat cop's path | Slapstick shorts |

Each pack exposes spaces, storeys and doors through the same index as an IFC building (§4), so
scripts read the same everywhere. `backlot_night`'s zones become spaces.
It ships sources and glb, and it's original work, so it can live in the public repo.

## 4. Asset pipeline: which tool for what

Installed on this machine: Blender 5.3, FreeCAD, IfcConvert (+ ifcopenshell in `~/.venvs/ifc`),
SolidCraft (MCP connected). Godot only ever loads **glb + `.tres`**. Every tool below produces
glb through a script that gets committed, so anyone can rebuild an asset with one command.

| Tool | Use it for | How |
|---|---|---|
| **Blender (bpy, headless)** | The main asset factory: PuppetBody parts, props, geometry-nodes buildings (deco towers, skewed expressionist rooftops), face sprite sheets (Grease Pencil, rendered out), retargeting CC0 characters to the UAL rig, toon ramp bakes | `tools/blender/<job>.py`, run as `blender -b --python … -- args`. A Blender MCP only for live look-dev with Luis watching. What it finds gets written back into a script |
| **Bonsai (IFC inside Blender)** | Architecture-scale sets with semantics. Preferred over FreeCAD because it shares Blender with everything else | `.ifc` → Blender (style, skew, dressing) → glb |
| **FreeCAD BIM** | Alternative IFC author when a precise, dimensioned plan matters more than style | FreeCAD Python, headless (`freecadcmd`) |
| **IfcConvert** | Plain IFC → glb with no styling, the same path NoFateOS twins use for real buildings | Already used by NoFateOS twins |
| **SolidCraft** | Parametric machines and mechanisms: Metropolis-style machine hall, gears, the clock-dial machine, levers, XMachines robots. Driven by parameters, so variants are cheap | MCP or the `solidcraft` Python package, export, then Blender for the look and glb. **Check:** which mesh formats it exports |
| **ArtCraft apps** (getartcraft.com) | Optional, later. CADCraft is 2D only (DXF/DWG → SVG/PDF): useful for blocking plans and floor plans, not 3D. MaterialCraft/TextureCraft (headless CLI + MCP) for grime, plaster or brick maps. ArtCraft Studio's image-to-3D: no | All in early alpha, and their pages name no licence. **Check** the licence (commercial-safe rule) before depending on any of them |

### IFC is the set (no translation step)

A set can **be** an IFC file. Scripts use IFC's own words. Nothing gets renamed into Vids1
terms, and nobody maintains a `set.tres` copy of a building.

```html
<scene ifc="tower.ifc" storey="Level 10" space="1003">
  <walk who="guide" to="space:1003/Kitchen"/>
  <act who="ch02" at="door:Entrance 1003" do="knock"/>
</scene>
```

Elements are matched by `Name`, then `LongName`, then `GlobalId` (`#2O2Fr$t4X7Zf8NOew3FLOH`).
`--check` reports a name that is missing or ambiguous.

| IFC | What it means in a scene |
|---|---|
| `IfcSpace` | a room or place where a scene happens. Bounds come from its geometry, the default mark is its centre |
| `IfcZone` | a group of spaces (an apartment, a "location"). IFC's own word; the old Vids1 "zone" becomes this |
| `IfcBuildingStorey` | which floor gets loaded |
| `IfcDoor`, `IfcStair` | entrances, exits and walk targets. Doors open the way their operation type says |
| `IfcRelSpaceBoundary` | which spaces connect, and through which doors. That's a **walking graph**: `walk to="space:Kitchen"` crosses rooms on its own |
| `IfcWindow` | light positions and backlit silhouettes |
| `IfcSite` + `IfcMapConversion` | the real location: sun position for the scene's date and time (M19 places) |
| Psets, classification | dressing hints (use, finish) |

**Hand-made sets use the same words.** `backlot_night` and the genre packs expose spaces,
storeys and doors through the same index, so a script reads the same everywhere. The genre packs
are authored as IFC in Bonsai where that makes sense, which also lets each of them be a NoFateOS
twin.

#### Cache, not translation

Godot can't read IFC, and real models are heavy (often hundreds of MB, and
converting even part of one takes about a minute). When a script names an `.ifc` file, `render.sh`
builds a cache that nobody edits, keyed by the file's hash:

- the **glb**, from IfcConvert, with node names set to GlobalIds (`--use-element-guids`, Y-up,
  world coordinates). Filtered to the storeys and spaces the script uses, so a scene in one
  apartment loads one floor.
- the **index** (`index.json`, from ifcopenshell): spaces, zones, storeys, doors, stairs,
  windows, boundaries, georeference. Godot uses it to resolve names and build the walking graph.

The cache folder lives outside git. Changing the IFC file rebuilds it, and IfcDiff between two
versions lists the scenes that use elements that changed.

The index and its Godot loader are **shared with NoFateOS twins**: one addon (`ifc_index`), so
the twins web player and Vids1 read a building the same way. It's generic, open-source engine
code. A direct IFC reader inside Godot (a GDExtension on IfcOpenShell or web-ifc) is research,
not part of this plan.

#### What IFC doesn't hold: the film layer

IFC has no marks, camera setups, cinema lighting, props or actors. These go in a **layer on top**
that points at GlobalIds, and the building file itself is never edited:

- the script itself (`<mark at="space:Lobby" .../>`, `<shot>`)
- **BCF viewpoints** as camera setups. BCF is the buildingSMART format for a camera plus the
  elements in view, so an architect can make a "shot" in their own BIM tool and Vids1 renders
  it (`<shot bcf="views/balcony.bcfzip#v2"/>`)
- later, **IFC5/IFCX** layers (JSON, built to sit on top of a model). Still alpha

#### Film-ready check

Real models are messy: default georeference, spaces with no areas or names, odd storeys,
almost no furniture. An **IDS** file (buildingSMART's standard for "what a model must contain")
defines what "film-ready" means: spaces named, storeys ordered, doors in walls, site
georeferenced. `--check` runs it through IfcTester and lists what's missing, before a render.

#### Real buildings

A client's real building can be a set: a walkthrough of a unit, with a guide (§6) showing it,
made per unit straight from the model. **Rule:** client models and anything derived from them
(glb, index, renders) never enter this public repo. Vids1 gets a path at render time, and the
render runs in the client's NoFateOS install or another private place, the same way packs from
outside the repo work.

#### Tools to lean on

| Tool | For |
|---|---|
| IfcOpenShell | IfcConvert (glb), `ifcopenshell.util.selector` (queries), IfcPatch (fixes), IfcDiff (versions), IfcTester (IDS) |
| Bonsai | authoring IFC in Blender: genre sets, fixing client models in a copy |
| BCF | camera setups and review notes that point at elements |
| IDS | the film-ready check |
| IFC5 / IFCX | overlays on top of a model, later |
| USD | ideas only (layers, overrides). Godot doesn't read it |
| That Open Engine / web-ifc | if the NoFateOS web player ever reads IFC directly |

## 5. HTML script format

This is a strict subset of HTML: every tag closed, every attribute quoted, `<br/>` style.
Godot's `XMLParser` reads it, and any browser shows it. Both `.md` and `.html` feed **one parser
/ AST**, so nothing that exists breaks.

```html
<film title="Open Channel" look="silent" cast="ch01 ch02">
  <link rel="set" href="../sets/deco_city/set.tres"/>
  <scene set="deco_city" space="Tower lobby" mood="tense" id="s3">
    <direction>CH-01 enters, checks the clock.</direction>
    <line who="ch01" mood="whisper">They <look at="ch02"/>knew <em>before</em> we did.</line>
    <intertitle>Midnight. The channel opens.</intertitle>
    <shot cam="close" on="ch02"><act do="double_take"/></shot>
    <details><summary>note</summary>Hold on the clock longer here.</details>
  </scene>
</film>
```

- **Inline cues** (`<look/>`, `<act/>`, `<sfx/>`, `<cam/>`) fire at the word where they appear.
  Word timing comes from the voice audio length split by characters at first, and from aligned
  timing later.
- **Real `href` links** to sets, characters and references. `--check` reports broken ones.
- **`id` anchors** let story cards (M21) and notes link to a moment (`#s3`).
- **One CSS file** shows it as a screenplay in a browser. A second CSS file shows it as a shot
  list.
- **Media and reuse:** `<img>`, `<audio>`, `<video>` for storyboards, temp music and inserts.
  `<include href>` for repeated gags and title cards. `<!-- -->` for comments.
- **Steps:**
  1. Inline tags inside today's `.md` lines (Markdown already allows inline HTML).
  2. A full `.html` front-end.
  3. A `tools/md_to_html.py` converter.

## 6. Backlog: the guide (a companion character)

**Status: backlog.** An original helper character that can stand next to the viewer and point
things out: a small robot, a floating assistant, a mascot. It works as a tour guide in an
apartment, as a host for explainers, and as an on-screen agent in NoFateOS. The *idea* of the old
desktop assistants is the inspiration; the character is our own. No existing mascot's look, name
or catchphrases.

**One rig, many skins.** The guide is a role with a behaviour set. A skin picks the body, the
voice and the manner, so the same tour can be made for different audiences:

| Skin | Body | Manner | For |
|---|---|---|---|
| `bot` | small round robot, screen face, hovers | friendly, brief | default |
| `concierge` | PuppetBody in a uniform | formal, precise | premium buyers |
| `pal` | big-eyed creature or animal | playful, simple words | families, kids |
| `tech` | wireframe or hologram | data first (m², orientation, finishes) | investors, architects |
| `silent` | any skin, no voice | mime and intertitles | silent look, any language |

A skin is a `CharacterData` (body, colors, accessories, voice) plus a **manner**: tone words for
generated lines, gesture set, walking speed, how close it stays to the camera. Brands bring their
own skin through a pack.

**Behaviours** (new Director verbs, usable by any actor but built for the guide):
- `follow` the camera at a set distance, always facing it, never blocking the shot
- `lead` the camera along the walking graph from one space to the next (§4)
- `present at="space:Kitchen"` / `point at="window:..."`: step aside, gesture, look back at
  the camera
- `pop` in and out (appear and disappear, for 2D-style guides)
- hover and bob for floating bodies (no walk cycle needed)

**Tour mode** (built on §4): give it an IFC building, a zone (an apartment) and a skin, and it
writes the script itself. Walk the spaces in the order of the walking graph, one stop per space,
lines drawn from the space's name and properties (area, orientation, view). Runs per unit and
per skin, so one building gives one video per apartment and audience. Lines can be written by
hand or generated, then checked like any script.

**Same character, live.** The guide's skin and manner are data, so the NoFateOS twins web player
can use the same guide as an interactive companion: it answers questions about the building and
walks the visitor to a space. That fits the project assistants planned for NoFateOS installs. The rendered
video and the live guide stay the same character.

Slices (after the main plan): `bot` skin (a BlockyBody variant with a screen head, hovering) →
`follow`/`lead`/`present` → tour mode on one apartment → more skins → live guide in the twins
player.

## 7. Ideas: real-world uses (brainstorm)

**Status: ideas only.** These are uses for the IFC sets (§4), the guide (§6) and silent mode
(§2) that came up while planning. No order, no commitment. Each one is mostly a script template
plus data the model already holds.

**Construction and real estate**
- **Guided pre-sale tours:** one video per unit and per audience (family, investor, first buyer),
  generated from the model, in several languages. The same guide runs live on a kiosk in the
  sales room.
- **Construction progress:** the model plus a date shows what's built so far. A monthly update
  for buyers ("your floor this month") becomes a render, not a film shoot.
- **Finish options:** the same tour rendered with each finish package (floors, kitchen,
  colours), so buyers compare variants side by side.
- **Handover / move-in guide:** where the breaker panel, the water shut-off and the gas valve
  are, and how the appliances work. Each stop is an element in the model.
- **Site safety induction:** hazards by space and storey, PPE, assembly points. The silent
  version works for crews who speak different languages.
- **Design review:** BCF issues become a short video that walks to each one in turn, for
  people who don't open BIM tools.
- **Neighbourhood consultation:** the new building in its real location, with sun and shadow on
  a chosen date (georeference).

**Buildings in operation**
- **Evacuation routes:** generated from the walking graph to the fire exits, per floor and per
  language. The model changes, the video is rendered again.
- **Accessible routes:** step-free paths (ramps, lifts) shown by the guide.
- **Onboarding and wayfinding:** a new tenant, employee, patient or student is taken from the
  entrance to the places they'll use. Hospitals, campuses, offices, hotels, airports.
- **Maintenance how-tos:** a video tied to each piece of equipment in the model ("how to reset
  this pump"), opened from a QR code on the equipment.

**Retail, logistics and industry**
- **Warehouse and store training:** picking routes, zones, where things go, safety rules, per
  role (a skin per role).
- **Factory and machine walkthroughs:** a line explained station by station. Parametric
  machines (SolidCraft) explain how they work.
- **Inspections and claims:** the defects from an inspection, walked through in order, as a
  video report.

**Hospitality, venues and culture**
- **Hotel room and venue tours:** event layouts (banquet, theatre, classroom) rendered from one
  model.
- **Museum and heritage tours:** the guide as a docent, in the silent look for historic places.

**Media and marketing**
- **Vertical shorts per unit or space** for social, from the same render.
- **The guide as a brand mascot:** the same character across tours, explainers and a live
  assistant, with a brand's own skin.

**What these share:** a model, a route (from the walking graph), a guide skin per audience, and
a script template. Every new template makes the next use cheaper.

## Slices

1. Look spike: `silent`, `toon+ink` and `noir` on `backlot_night`, plus the contact sheet
2. `PuppetBody` + `drawn` face (Blender scripts for the parts, sprite sheet)
3. `deco_city` set pack (Blender/Bonsai sources + glb), Open Channel scenes moved onto it
4. Silent mode: intertitles, mime clips, undercrank, score hookup
5. Inline HTML cues in `.md`
6. IFC sets: cache (glb by GlobalId + `index.json`), IFC names in scripts, walking graph, IDS check
7. Full `.html` front-end + CSS preview
8. `expressionist_town` (+ shadow actor), `tenement_street`
9. Backlog: the guide and tour mode (§6)

## Open questions

- PuppetBody parts: built procedurally in Godot (like BlockyBody), or modelled in Blender as glb?
  Procedural is faster to start, glb looks better. Proposed: procedural first, with glb parts
  allowed per role.
- Does the ink pass also run in the live/OBS path (M17), or only offline?
- Where does the shared `ifc_index` addon live: NoFateOS (engine) with Vids1 pulling it, or a
  small repo of its own?
- BCF viewpoints for camera setups: worth it from the start, or only once an architect asks?
- SolidCraft export formats, and the ArtCraft licences: check before slice 3.
