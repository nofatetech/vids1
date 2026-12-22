# Plan: Looks, silent films, genre sets and an HTML script format  [M22]

**Status: plan only** (2026-12-22). Nothing here is built yet. Other milestones still on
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

| Pack | Zones | First use |
|---|---|---|
| `deco_city` | tower lobby, executive floor, elevated road, machine hall, shift-change gate | Open Channel: the company tower, and the facility as the machine hall |
| `expressionist_town` | crooked alley, steep stairs, rooftop, attic | Shadows painted onto the set, plus a **shadow actor**: a character's shadow that can play its own beats |
| `tenement_street` | street with lamp, attic room, corner shop, beat cop's path | Slapstick shorts |

Each pack uses the same set and zone contract as `backlot_night` (zones, marks, `zone_radius`).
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
| **IfcConvert** | Plain IFC → glb with no styling, the same path the Miró twin uses | Already used by NoFateOS twins |
| **SolidCraft** | Parametric machines and mechanisms: Metropolis-style machine hall, gears, the clock-dial machine, levers, XMachines robots. Driven by parameters, so variants are cheap | MCP or the `solidcraft` Python package, export, then Blender for the look and glb. **Check:** which mesh formats it exports |
| **ArtCraft apps** (getartcraft.com) | Optional, later. CADCraft is 2D only (DXF/DWG → SVG/PDF): useful for blocking plans and floor plans, not 3D. MaterialCraft/TextureCraft (headless CLI + MCP) for grime, plaster or brick maps. ArtCraft Studio's image-to-3D: no | All in early alpha, and their pages name no licence. **Check** the licence (commercial-safe rule) before depending on any of them |

### BIM/IFC link to NoFateOS

A set can **be** an IFC model, and IFC already carries what the Director wants:

| IFC | Vids1 |
|---|---|
| `IfcSpace` | zone (name, bounds, centre → zone mark) |
| `IfcDoor` | entrance and exit marks, walk targets |
| `IfcStair` | walk path between floors |
| `IfcWindow` | light source and backlight position (noir silhouettes) |
| `IfcBuildingStorey` | floor selector for zones |
| Pset / properties | dressing hints (material, use) |

That makes the twins pipeline and the film pipeline one pipeline:
- Our genre sets, authored as IFC, can show up as twins in NoFateOS.
- A client's real building can become a film set (a walkthrough video of an apartment with an
  actor showing the unit).

**Rule:** a client's model (for example the Miró model) never enters this public repo. That
kind of render is a NoFateOS/install job: vids1 gets a path at render time, the same way packs
from outside the repo work.

`tools/ifc/ifc_to_set.py`: reads an IFC file (ifcopenshell), writes `set.tres` with zones and
marks from the table above, and calls IfcConvert or Blender for the glb.

## 5. HTML script format

This is a strict subset of HTML: every tag closed, every attribute quoted, `<br/>` style.
Godot's `XMLParser` reads it, and any browser shows it. Both `.md` and `.html` feed **one parser
/ AST**, so nothing that exists breaks.

```html
<film title="Open Channel" look="silent" cast="ch01 ch02">
  <link rel="set" href="../sets/deco_city/set.tres"/>
  <scene set="deco_city" zone="tower_lobby" mood="tense" id="s3">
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

## Slices

1. Look spike: `silent`, `toon+ink` and `noir` on `backlot_night`, plus the contact sheet
2. `PuppetBody` + `drawn` face (Blender scripts for the parts, sprite sheet)
3. `deco_city` set pack (Blender/Bonsai sources + glb), Open Channel scenes moved onto it
4. Silent mode: intertitles, mime clips, undercrank, score hookup
5. Inline HTML cues in `.md`
6. `tools/ifc/ifc_to_set.py` (zones from `IfcSpace`)
7. Full `.html` front-end + CSS preview
8. `expressionist_town` (+ shadow actor), `tenement_street`

## Open questions

- PuppetBody parts: built procedurally in Godot (like BlockyBody), or modelled in Blender as glb?
  Procedural is faster to start, glb looks better. Proposed: procedural first, with glb parts
  allowed per role.
- Does the ink pass also run in the live/OBS path (M17), or only offline?
- SolidCraft export formats, and the ArtCraft licences: check before slice 3.
