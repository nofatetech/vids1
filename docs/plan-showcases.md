# Plan — First three showcases  [M12]

Status: **PLAN** (scripts drafted, nothing built). Bias: 80% useful, 20% beautiful; start
simple, build pieces that multiply.

| # | Showcase | Script | Look | Builds (reused by the others) |
|---|---|---|---|---|
| 1 | **The Story Clock** (Story Circle on a chalk watch dial) | `episodes/showcase_story_clock.md` | `chalk` | chalk style, props-as-emoji, formula data + dial, `[step:]` (uses core's rigged actor + `[anim:]`) |
| 2 | **Bedtime: Nightmare Difficulty** (family sitcom as a retro first-person shooter) | `episodes/showcase_bedtime_nightmare.md` | `retro_fps` | retro style, room generator, HUD, `(emote)` portrait (needs core hook `[camera: pov]`) |
| 3 | **Package journey** (a box is the hero; objects act, no bodies) | private (not in this public repo) | `toy` | toy style, generated warehouse from the room generator (needs core hook: props/vehicles on `[walk:]`-style moves) |

**Ownership (agreed with the M11 3D core session):** core 3D lives on `main`, in
`docs/plan-3d.md`: rigged actors (Quaternius animation library on one skeleton, replacing the
procedural mannequin), `[anim: <who> <clip>]`, track/pan moves, previs, prep check. This plan
owns the showcase scripts, templates, look presets, the formula stage, the HUD, `[prop:]` and
the room generator, and asks core for hooks instead of building them. Movement uses the
shipped blocking verbs (`[walk:]`/`[run:]` to marks, `[sit:]`, `[wait: arrive X]`) and camera
verbs (`[shot:]`, `[camera: push-in N]`, …), not new path verbs.

Each script renders today in 2D (slides stand in for props and maps). `# FUTURE` lines in
each script are the target verbs, so they're also this plan's wishlist.

## Visual rule

- **The look follows the intention.** Blueprint and chalk for templates, formulas and
  technical "how it works"; stylized 3D (toy, blocky, pixel) for real places and objects;
  semi-realistic for hero shots and ads.
- **Stick figures are for the default cast and blueprint pieces**, where everything on screen
  is lines. New characters use rigged models, or don't move their bodies yet.
- **Pick stories whose hero isn't a body** while rigged humans are early: a box, a gear, the
  camera itself (first person).
- **A style shader makes mixed assets coherent.** Assets from different packs never match;
  one post-process look over all of them does.

## Multipliers (build once, use everywhere)

1. **Style presets** (`Style` already exists; add 3D post shaders):
   - `chalk`: blueprint paper, outline + hatching. Any rigged model reads as a drawn figure.
   - `retro_fps`: render at 320×200, upscale without smoothing, palette quantize + dither.
     Any 3D scene becomes a pixel-art first-person game.
   - `toy`: flat colors, soft shadow, tilt-shift. Low-poly packs read as a miniature world.
2. **One animation library, every humanoid** (core, on main). Rigged actors on the Quaternius
   library, played with `[anim: hero cheer]`. Showcases only use it; Kenney Blocky Characters
   for a blocky cast would be a request to core (a second skeleton or a retarget).
3. **Props as emojis.** A tagged CC0 prop library (Kenney 3D props and icons) and
   `[prop: key]`: a prop pops in, bounces, and leaves at the next step. Communicates like an emoji.
4. **Room / floor-plan generator.** Rooms, doors and marks from a small spec (or an SVG plan).
   One tool for the house level, the warehouse, a sitcom apartment, an office.
5. **Formula as data.** `formulas/<id>.tres`: steps (name, prop, mood), layout (dial, line,
   mountain, two lanes). The formula stage draws the layout and `[step: n]` advances it.
   Story Circle (8, dial), Hero's Journey (12, dial), Save the Cat (15, line), three-act
   (mountain), sitcom A/B (two lanes), meme structures (expectation vs reality, two-panel choice).
6. **HUD layer.** Counters, item slot, portrait, level cards: `[hud: patience -15]`. Also
   serves KPIs, ETAs and ad price tags.

## Build sequence

1. **Story Clock first** (highest reuse): canvas `chalk` approximation → `[prop:]` → formula data + dial set
   with `marker_1..8` marks + `[step:]`. Uses core's rigged actor and `[anim:]` when they land;
   real chalk outlines when the `shader_3d` slot lands.
2. **Bedtime**: room generator (rooms + marks + navmesh) → HUD → `retro_fps` style → emote
   portrait. Walks are `[walk:]`/`[run:]` to marks; the first-person view is a core hook.
3. **Package journey**: warehouse from the room generator → `toy` style. Moving boxes and
   trucks is a core hook.

## Core hooks to request (from the M11 session, on main)

- `[camera: pov <actor>]`: the camera rides an actor's head (first person), with head-bob on
  walks; the actor's body is hidden.
- Non-humanoid movers: a prop or vehicle that takes `[walk:]`/`[run:]` to marks (or a
  `[move: box to dock_2]`), and `[shot:]` / `[camera: track]` on it.
- **Answered:** canvas post shaders already cover 3D (`Director._add_post_shader`, a ColorRect on
  CanvasLayer 100 reading `hint_screen_texture`). `retro_fps` and `toy` are built on this
  side with no core change. Captions stay crisp with `below_captions = true` on the style's `.tres` (on main,
  2bffcb9): subtitles draw above the shader and the grade. Set it on `toy` and `retro_fps`.
- `chalk` outlines and hatching need depth/normals, which means a 3D spatial post pass. Core adds a
  `shader_3d:` slot on `Style` (spatial shader in `domains/style/shaders/`); this side writes
  the `chalk_edges` shader body. Until it lands, `chalk` is a canvas approximation
  (blueprint colourize + grid + paper grain, no outlines).
- (later) a second skeleton or a retarget for Kenney Blocky Characters.
4. After each: a second formula, level or route from data, to prove it scales with no new code.

## Assets

Committed: CC0 / CC-BY only (this repo is public), copied with its license into `LICENSES/`.
Kenney (props, icons, Blocky Characters, retro textures), Quaternius (mannequin + animation
library, modular packs), KayKit, Poly Haven, ambientCG. Paid or no-redistribution assets
(Synty, Mixamo, store packs) stay in the git-ignored `assets_local/` and are never required.
Procedural first where it's cheap: gears, rooms, chalk dial, HUD, pixel palettes.

## Open questions

- Formula stage: a dedicated stage type, or a set (`story_clock`) plus a layer on the 3D stage?
- Where the `(emote)` portrait comes from: sprite sheets per character, or a rendered 3D head?
- Room generator input: our own small YAML, or SVG floor plans from day one?
