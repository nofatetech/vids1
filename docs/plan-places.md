# Plan: Places, any set anywhere on Earth  [M19]

**Status: plan only** (2026-12-13). Nothing is built. This grows out of `plan-studio.md` §6
("Geo") and makes it concrete enough to start when it's time.

**Goal:** name a real place (a latitude and longitude, or a pack built from them) and get a set
that looks like it: the ground with its real hills, buildings and roads, water, trees, and the
sun where it really stands at that hour. Put the studio desk on a rooftop or a shore there,
show the place through the studio window, or fly in from the globe. Everything is built
offline from free, commercial-safe data, and the same **place pack** can be loaded by other
tools (for example a digital-twin viewer).

**Bias:** stylized, not photoreal. A low-poly grey box dressed with CC0 kits fits the Vids1 look,
is cheap to render, and needs no imagery licences. Realism only where the story needs it.

---

## 1. Decisions

- **Latitude and longitude are the truth.** Everything else is computed from them. Each pack
  has one origin (lat, lon, height) and a local east-north-up frame in metres: `x` east, `y` up,
  `z` south (Godot's forward is `-z`). Precision stays good within tens of kilometres of the
  origin. A bigger area is several packs, or a floating origin (§7).
- **Download whole regions, compute locally.** The tool fetches a country or region once (height
  tiles, an OSM extract) into a local cache, then builds any number of places from it with no
  further network calls. No per-place query goes to a provider, so a place's location never
  leaves the machine. This matters for private places (a client's site); for public places
  it is simply faster.
- **Commercial-safe sources only** (§3). Never Google Photorealistic 3D Tiles, Google, Mapbox or
  Esri imagery, and never the public OSM tile servers: their terms forbid caching, reuse or
  bulk use.
- **Attribution travels with the pack.** Each pack lists its sources and their required credit
  lines; a render that uses a pack adds them to the credits automatically.
- **The pack format is the contract, the tool is replaceable.** Scripts and other tools depend
  on the pack (§2), never on how it was built.
- **Generic in this public repo; private places stay private.** The tool, the format and demo
  packs of public places live here. A pack of a client's site is built on their machine or in
  a private repo, never committed here.

## 2. The place pack

A folder (or a `.pck` later, through `VIDS_PACKS`, see `plan-studio.md`):

```
places/atitlan_shore/
  place.json          manifest (below)
  terrain.glb         ground mesh in LOD rings, or terrain.exr (16/32-bit heightmap) for Terrain3D
  buildings.glb       extruded footprints, one node per building, OSM id in glTF extras
  roads.glb           ribbons draped on the terrain, kind in extras (motorway … path)
  water.glb           lakes, rivers, sea polygons at their level
  scatter.json        recipes, not meshes: trees from land cover, lamps along roads (generators)
  ground.png          optional: colour from land cover or satellite (§3)
  ATTRIBUTION.md      credit lines, licences, as-of dates
```

`place.json`:

```json
{
  "id": "atitlan_shore",
  "name": "Lake Atitlán shore",
  "origin": { "lat": 14.6907, "lon": -91.2025, "h": 1562.0 },
  "radius_m": 1500,
  "frame": "enu",
  "detail": "block",
  "timezone": "America/Guatemala",
  "anchors": { "rooftop_1": [120.0, 18.5, -40.0], "pier": [-300.0, 0.2, 210.0] },
  "sources": [
    { "kind": "elevation", "name": "Copernicus DEM GLO-30", "as_of": "2024", "credit": "…" },
    { "kind": "vector", "name": "OpenStreetMap", "as_of": "2026-12-01", "credit": "© OpenStreetMap contributors (ODbL)" }
  ],
  "built_by": "tools/place 0.1",
  "hash": "sha256:…"
}
```

- **Anchors** are named points where a set can be placed: a rooftop, a flat pad, a pier, a
  hilltop with a view. The tool proposes some (flat roofs, open ground facing a view); people add
  their own in the editor.
- **Detail levels**: `globe` (Natural Earth borders and coasts, for fly-ins), `region` (terrain
  and main roads, kilometres wide), `block` (buildings, a few hundred metres to a few km).

## 3. Sources (free, commercial use allowed; check each licence again when building)

| Data | Source | Licence | Use |
|---|---|---|---|
| Elevation, worldwide, 30 m | Copernicus DEM GLO-30 | Free incl. commercial, credit line required | Terrain |
| Elevation, fallback | SRTM / NASADEM | Public domain | Terrain |
| Buildings, roads, water, land use | OpenStreetMap (Geofabrik extracts) | ODbL: attribution; derived *databases* shared alike | Everything on the ground |
| Buildings with heights, extra coverage | Overture Maps | Per theme: ODbL or CDLA-Permissive | Fill gaps in OSM buildings |
| Land cover, 10 m | ESA WorldCover | CC BY 4.0 | Trees, fields, ground colour |
| Satellite colour, 10 m | Copernicus Sentinel-2 | Free, credit "contains modified Copernicus Sentinel data" | Optional ground texture (blurry up close) |
| Borders, coasts, cities | Natural Earth | Public domain | Globe and fly-ins |
| Vector tiles for maps on screens | Protomaps (from OSM) | ODbL | Map screens (`[feed:]`), 2D lenses |
| Street photos | Mapillary, Wikimedia Commons | CC BY-SA, per file | References and backdrops only, credited |
| Skies | Poly Haven HDRIs | CC0 | Sky and light (not place-specific) |

**ODbL in practice:** a rendered video is a *produced work* (credit OpenStreetMap). A place pack
holds OSM-derived data, so a pack that is published is shared under ODbL too. Packs built for
private use are not published.

## 4. The tool

```
tools/place/place.sh region  <name> <bbox|country>        # fetch DEM tiles + OSM extract to the cache
tools/place/place.sh build   <id> <lat> <lon> <radius_m>  # write places/<id>/ from the cache
tools/place/place.sh check   <id>                         # budgets, holes, attribution present
tools/place/place.sh preview <id>                         # open the pack in a tiny Godot scene
```

- Cache: `VIDS_GEO_CACHE` (default `~/.cache/vids1/geo/`). One 1°×1° DEM tile is tens of MB; a
  small country is a handful of tiles plus an OSM extract of tens to hundreds of MB.
- Likely stack (decide in Level 0): Python with GDAL/rasterio (DEM crop, reprojection to the
  local frame), pyosmium or osmium-tool (OSM filter), shapely (footprints), trimesh or pygltflib
  (glTF out). Blender (BlenderGIS, GPL; or our own add-on) stays the workshop for hand dressing
  a pack after it is built, never a required step.
- Buildings: footprint extruded to `height`, else `building:levels × 3 m`, else a default by
  kind; roof shapes from `roof:shape` when present, flat otherwise.
- Terrain under buildings and anchors is flattened to a pad, so nothing floats or sinks.
- Deterministic: the same cache, inputs and tool version give the same pack and hash.

## 5. In scripts

```yaml
---
set: studio_a
place: atitlan_shore           # load the pack (search: episode folder, packs, places/)
at: rooftop_1                  # optional: put the set at an anchor of the place
time: 2026-12-13 17:20         # local time of the place → sun position and sky
---
```

Three ways to use a place, from cheapest to richest:

1. **Through the window.** The set stays where it is; a window or wall shows the place, rendered
   by a second camera into a `[feed:]` surface. "Live from Atitlán" with no change to the set.
2. **The set in the place.** `at:` puts the studio (or only its desk) on an anchor, at the real
   scale, under the real sun. Camera setups keep working, the backdrop is the place.
3. **Backdrop panorama.** A 360 render of the place from an anchor, baked once, used as the sky
   of any set. Cheapest at render time; fine for static shots and vertical Shorts.

Cues: `[place: fly_in]` (globe → region → block, like the EcoFloat zoom-out but real), `[time:
19:00]` (move the sun), `[pin: "Panajachel" lat lon]` (a label on the map). Every geography
shown is labelled as stylized; numbers on it follow the show's usual sourcing rules.

## 6. Look

- Grey box first, then dressing: roofs and walls get palette colours per show pack, trees and
  lamps come from CC0 kits through `scatter.json` recipes, water gets the house water shader.
- The sun comes from latitude, longitude, date and time (a standard solar-position formula, no
  service); the sky and fog come from a mood preset, so the real sun and the show's look agree.
- Far terrain fades into the sky; detail sits where the camera looks (`plan-studio.md` §6:
  "build what the camera sees").

## 7. Scale and precision

- A pack is local: the origin is near the action, so Godot's single precision is enough.
- Fly-ins and big areas use LOD rings (globe → region → block) and swap packs as the camera
  moves, keeping the camera near the origin (a floating origin: the world shifts, not the
  camera).
- Budgets from the prep check apply per pack (triangles, draw calls); buildings far away become
  merged blocks, then nothing.

## 8. Shared with other tools

The place pack is a plain folder of glTF plus JSON, so other projects can load it. A digital-twin
viewer, for example, could use a pack as the ground of a "measured" world, with its own records
on top. Nothing in this repo depends on such a project; this repo owns the format, and changes
to it stay backward compatible (new fields are additive, `place.json` carries a `format` version
once it is first built).

## 9. Levels

- [ ] **Level 0 — spike** (1–2 sessions): one place, built by hand-run scripts; the `studio_a`
      desk on a rooftop under the real sun, plus the same place through the window; one Short
      ("live from …"). Decides: Python vs Blender, mesh vs Terrain3D, OSM vs Overture buildings.
- [ ] **Level 1 — the tool and the pack**: `place.sh region|build|check|preview`, `place.json`
      format v1, ATTRIBUTION into credits, `place:` and `at:` in frontmatter, `time:` → sun.
- [ ] **Level 2 — anywhere**: anchors proposed by the tool and placed in the editor, pads,
      `[place: fly_in]` from a Natural Earth globe, `[pin:]`, map screens from Protomaps tiles.
- [ ] **Level 3 — dressed places**: land cover → trees and fields, ground colour, roof shapes,
      water shader, backdrop panoramas baked from anchors.
- [ ] **Level 4 — big and live**: streamed packs with a floating origin, live and VR
      (`plan-studio.md` levels 2–3) inside a place.

## 10. Open questions

1. First place: a public place that matters to the show (Guatemala City, Lake Atitlán) or a
   neutral demo city?
2. Python + GDAL, or Blender in batch, as the main builder?
3. Terrain as a mesh in LOD rings, or Terrain3D (better ground painting, one more add-on)?
4. Buildings: OSM alone, or Overture to fill missing footprints and heights?
5. Should demo packs be committed (size, ODbL share-alike), or only built from a recipe on demand?
6. Imagery: skip it for the stylized look, or offer Sentinel-2 colour as an option?
