# Plan — Story: from an idea to a film that works  [M21]

**Status: plan, first slices next.** Vids1 makes a script look and sound like a film. It doesn't
help with whether the story works, and that's where most videos fail: plans that go exactly as
described, characters who agree, stakes explained instead of shown, twists with no clues. This plan
adds the missing layer *before* the script (a writers' room) and *after* the render (story
feedback), and the film language a story needs beyond dialogue.

## 1. Who does what

One format joins everything: plain Markdown files in a story folder, the source of truth.

| Layer | Job | Where |
|---|---|---|
| **Story** (what to tell) | idea → logline, characters, beats, scene cards; story checks; notes in roles; craft library | the [`story-room`](https://github.com/nofatetech/skills/tree/main/skills/story-room) skill (format, `story_check.py`, templates), usable with any script, not only Vids1 |
| **Production** (how it looks and sounds) | script → film: sets, actors, cameras, performance, film language | **Vids1** (this repo), from the command line |
| **Visual work** (what text is bad at) | blocking, framing, marks, set dressing, timeline, story view beside the script | **Vids Studio** (the Godot dock, `addons/vids_studio/`) |
| **Management** (who, when, where it goes) | shows, seasons, pipeline status, people and approvals, agent crews, render queue, rights, publishing, analytics | outside this repo, in a business platform (our own: NoFateOS media modules); it indexes the story folders, never owns them |

## 2. The story format (built: story-room skill)

`story.md` (logline, theme, length, structure, protagonist, clock, references), `characters.md`
(want, need, flaw, wound, stakes, arc, opposes), `beats.md` (beat, place in the running time,
scenes), `scenes.md` (scene cards: goal, obstacle, outcome yes / yes-but / no / no-and, value
change, what we see, choice, setups, payoffs, target seconds), `notes.md` (rounds of notes by role,
decisions). Spec: `skills/story-room/references/format.md`.

A Vids1 scene links its card in the heading braces, beside the mood:
`## INT. SERVER ROOM — NIGHT {mood: spooky, card: S07}`. The parser already ignores keys it
doesn't know, so this works today.

`story_check.py <folder> --script <episode.md>` flags: no logline or protagonist; main characters
without want or need; nobody opposing anybody; too many beats for the length; scenes without goal,
obstacle, outcome or a value that turns (flat scenes); nothing ever going wrong; a hero who never
chooses; setups never paid off and payoffs never set up; the same ending four scenes in a row;
talking-head scenes, a script carried by talk, explaining lines, on-the-nose feelings; every scene
the same length; script seconds per card against the card's target.

## 3. Vids1 slices

| # | Slice | Done when |
|---|---|---|
| 1 | **Story in the prep check.** `render.sh --check` runs `story_check.py` when the episode sits in (or names, `story: ../story`) a story folder, and prints its result under the call sheet. | A flat card shows up in the same place as a missing mark |
| 2 | **Timing report per card.** After a render, `output/<name>.timing.json` lists real seconds per scene (from the Director's clock) and per card and beat; the story check reads it instead of estimating. | The report for a rendered episode matches the video to the frame |
| 3 | **Silent action beats.** Action is first-class, not only something that runs beside dialogue: `[beat: 3 ch02 stops his hand above the port]` holds the picture for its time (optional insert or shot), so a scene can turn with no line at all. `>` action lines can become beats with `--action-beats`. | A scene with no dialogue renders, and its timing shows in the report |
| 4 | **Faces that act.** Emotes drive the face (blocky pixel face and rigged faces): eyes, brows, mouth shape, a held look. Reactions read without a line. | `(scared)` and `(laughing)` look different in a close-up |
| 5 | **Montage and intercut.** `## MONTAGE {card: S10}`: short shots over music, no lines needed. `[intercut: room car]` alternates two places for a stretch, so a call or a race cuts by intent, not only by speaker. | The pager montage plays as a montage |
| 6 | **Overlaps and pauses.** Interruptions (`ch01: Wait— / ch02: (over) Go!`), held silences, a line said under breath while another speaks. | A fight scene with interruptions renders cleanly |
| 7 | **Music by emotion.** `[music: dread]`, `[music: release]` cue a mood from the pack's library, with stings on turns (a card's value change can cue one). | Turns are heard, not only seen |
| 8 | **Variations.** `--variant b` renders a scene's alternate block (`## … {card: S07, variant: b}`) so two versions can be compared side by side. | Two cuts of one scene render in one command |
| 9 | **Audience loop.** `tools/retention_map.py <youtube-retention.csv> <episode>` maps the audience curve onto scenes, cards and beats ("40% leave during S02"). | A real video's drop-offs land on named cards |
| 10 | **Cut-downs.** Trailer and Short from the cards: pick the hook, the turn and the best image; end before the twist. | `render.sh <ep> --cut trailer` gives a 30 s trailer |

Slices 1–2 are small and make every story measurable; 3–6 are what our first film's rewrite needs.

## 4. Vids Studio (the Godot dock) becomes the director's desk

- **Story view:** the cards beside the script scenes, check results inline, a timeline coloured by
  value change (the shape of the story at a glance).
- **Look through setups,** frame a shot, save it as a setup; drag marks on the set; the change is
  written back into the script or the set.
- **Scrub the episode** on the frame clock (previs speed) and jump to a card.
- **Notes:** click a moment, leave a note; it lands in `notes.md` with the time and the card.

## 5. Learning from the best

- The craft reference in the skill (principles, structures, public-domain library) feeds the
  writers' room's notes.
- **Breakdowns** of films we admire as beat sheets and scene cards in a `breakdowns/` pack (our
  analysis; public-domain films can be remixed outright via [M14 content packs](plan-content-packs.md)).
- The [M15 Film School](plan-learning.md) gets story lessons the same way: wrong then right, with the
  story check showing why.

## 6. Proving it

Our first short film (kept private) is the first story through the whole loop: the
story folder passes the check; the 3D script is rewritten from the cards; the render's timing
report is compared with the cards; a few viewers' notes go into notes.md. Each slice above is built
only when this film, or the next, needs it.

## 7. Seeing the story: the story graph

**Status: plan** (added 2026-12-23). A story is a graph with several axes, not one tree. One
export feeds every view; the text files stay the source of truth.

| Axis | What it holds |
|---|---|
| Time | beats → scenes → shots → lines |
| Characters | who is in each scene, and what each one knows when |
| Threads | setups → payoffs, clues, arcs |
| Places | storey → space (IFC sets, [M22](plan-looks-silent.md)): scenes pinned on the plan |
| Variants | versions, languages, looks, guide skins, branches |

**The export:** `render.sh --graph <script>` writes `graph.json`: nodes (card, scene, shot, line,
character, space, thread) and edges (in, says, sets_up, pays_off, at, variant_of). It's built
from the story cards and the script's syntax tree. The story check reads the same graph, so
checks and views never disagree.

**Stable IDs:** every card, scene and line gets an `id` (written once, never renumbered), so
links, notes and views survive edits.

**Views**, simplest first:
1. **Obsidian board:** export to JSON Canvas (`.canvas`), cards placed by act and thread. Free
   board view in the vault.
2. **HTML viewer:** a static page generated from `graph.json` (Cytoscape.js; D2 or Mermaid for
   small diagrams). It has four views:
   - narrative chart: characters as lines through time
   - setup/payoff arcs over the timeline
   - a character × scene matrix
   - a variant tree
3. **Story on the map:** scenes placed on the building's floor plan by `IfcSpace`.
4. **Vids Studio** (§4) and the NoFateOS media-story UI read the same graph. Later, a Godot 3D
   view: the scenes stand in the building along a time axis.
5. **Graph diff:** two script versions compared as graphs (which threads, payoffs and scenes
   changed), not as text lines.

Views are **read-only first**. Editing in a view writes back to the text files only once the
IDs are stable; otherwise the graph and the files drift apart.

**Tree-sitter grammar** for the script format (`.md` + inline tags, later `.html`):
- highlighting and an outline in Neovim, Helix and Zed
- structural queries (every line of one character in one space)
- incremental parsing for live views

It lives in its own repo (`tree-sitter-vids1`), as tree-sitter grammars usually do.

**One tool, one implementation.** The story check and the graph live in one Python package,
`storyroom` (skills repo, MIT), installed as a command-line tool (`uv tool install`). The
skill, Vids1 and NoFateOS all call the same command. Godot runs it with
`OS.execute("storyroom", ["graph", …])` in the editor and at render time. Web players (twins,
HTML viewer) get a prebuilt `graph.json`, because there's no Python in a browser. Everything
else reads the JSON, so no checker is written twice.

`graph.json` has a `version` field and a JSON Schema, so Godot, NoFateOS and the viewer stay
compatible as it grows.

**Line IDs** are more than link targets. They also key:
- the voice cache (line ID + text hash: unchanged lines are never spoken again)
- translation tables
- subtitles and captions

**Branching uses Ink** (inkle, MIT): guide tours, the live companion, interactive versions.
- **No .NET anywhere.** The official compiler (`inklecate`) and the C# runtimes are .NET, so
  neither is used.
- **Author:** `.ink` files, compiled to JSON with the **inkjs compiler** (a JavaScript port of the
  official compiler, run with Node or Bun). `storyroom` calls it.
- **Run:**
  - **Rendered videos don't run Ink in Godot.** `storyroom` plays the story with inkjs for a
    chosen path and set of variables (audience, unit, language) and writes an ordinary linear
    script. Godot renders that script like any other. One video per path, and nothing new in
    the renderer.
  - **Interactive Godot** (desktop, VR, live) **doesn't depend on inkgd either.** Ink always
    runs in inkjs, and Godot talks to it:
    - Godot web export: inkjs on the same page, called through `JavaScriptBridge`.
    - Desktop and VR: `storyroom serve`, an inkjs sidecar process (Node or Bun; `bun build
      --compile` makes it one binary). It speaks JSON lines over stdin/stdout: `continue`,
      `choose`, `set`, external calls back to Godot. A small GDScript client (`ink_client.gd`)
      wraps it.

    One Ink runtime everywhere (inkjs, maintained, fast), nothing unmaintained vendored. inkgd and
    inkcpp stay as fallbacks only if a target can't run a sidecar.

  **Tested 2026-12-23 on Godot 4.7.2:** inkgd's `godot4` branch (no release; last commit
  2024-01) runs a tour story compiled by the inkjs compiler (inkjs 2.4.1, ink format 21). It gives
  the same lines, tags, choices, external function calls, variables (`set_variable`) and save
  state as inkjs. Speed on a stress story (3,000 knots, 1.6 MB of JSON):

  | Runtime | Load | Per line |
  |---|---|---|
  | inkgd | 61 s | 8.3 ms |
  | inkjs (Node) | 1 s | 0.46 ms |

  inkgd works, but it's unmaintained and about 20 to 60 times slower, so it's not the plan: see
  the sidecar above.
  - Browser, the NoFateOS live guide and the HTML viewer: **inkjs**.
- **Graph:** `storyroom` reads the same compiled JSON. A branch point in a script links to a
  knot, and knots show up as variants.
- **Line IDs:** Ink has none of its own, so each line carries one as a tag (`#id:t3-kitchen-2`).
- **Ink calls the engine:** external functions such as `walk_to(space)`, `point_at(element)`,
  `show(unit)`. Data from the model and live feeds (availability, prices) goes into Ink
  variables.
- **Ink + an LLM for the live guide:** Ink is the safe skeleton: route, facts, lines that must
  be said. Inside a knot, an LLM answers free-form questions from the same facts.
- **Branch testing:** a bot plays every Ink path and reports dead ends, knots that can't be
  reached, and setups with no payoff on some path. That's the story check for branching stories.

**Accessibility:** captions come from line IDs, and an **audio-description track** is generated
from the `>` action lines (spoken in the gaps between dialogue).

**Analytics on live tours:** which branches visitors pick and which questions they ask, fed back
into the scripts as notes.

**Not now: Blood** (the systems language). It's pre-alpha with no backward compatibility, and
Godot would need a GDExtension through its C interface, for work Python already does well
enough. Its small WebAssembly output may suit a fast in-browser component later; look again at
1.0.

**Formats and tools to know:** JSON Canvas, Fountain (plain-text screenplay, for import and
export), Twine, Ink, Yarn Spinner, Cytoscape.js, D2, Mermaid. Articy:draft as a reference only
(commercial).

**Slices:** `storyroom` package + `graph.json` (schema, stable IDs) → `.canvas` export → HTML viewer →
tree-sitter grammar → Ink (inkjs compiler + runtime, sidecar, line-ID tags, branch tests) → graph diff →
audio description.

## Decisions (2026-12-23)

1. **Story check:** one `storyroom` Python package in the skills repo. The skill, Vids1 and
   NoFateOS call the same CLI; no copies.
2. **Action beats:** `>` lines render as action by default (`<direction>` in the HTML format). No
   `[beat:]` verb.
3. **Faces:** the 2D drawn face ([M22](plan-looks-silent.md)) first. Blend shapes later.
4. **Story graph:** built by `storyroom` (Python). Godot calls it through `OS.execute`; web
   players read a prebuilt `graph.json`.
5. **Branching:** Ink, with no .NET dependency: the inkjs compiler to compile; renders get a
   linear script flattened by `storyroom`; interactive Godot talks to inkjs (`JavaScriptBridge`
   on web, the `storyroom serve` sidecar on desktop). No inkgd.

## Open questions

1. Sidecar transport for desktop: stdin/stdout JSON lines (simplest), or a local WebSocket (also
   lets a browser panel watch the same story)?
2. Where the `storyroom` package's script parser meets the tree-sitter grammar: does
   `storyroom` parse with tree-sitter's Python bindings once the grammar exists?
