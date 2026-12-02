# Enough — story bible

A short film adapted from Leo Tolstoy's *How Much Land Does a Man Need?* (1886, public domain;
the closing line quotes the Louise and Aylmer Maude translation, 1906, also public domain).
Script: `episodes/showcase_enough.md`.

## Logline

A farmer who swears that with enough land he'd fear nothing is offered all the land he can walk
around before sunset — and walks too far.

## Theme

**Enough is a number you choose before you start, or you never reach it.**
Shown, never said: the only line that states it is the boast, and the film proves it wrong.

## Why it works (what we protect in every rewrite)

| Engine | How the film uses it |
|---|---|
| Dramatic irony | We see the stranger hear the boast; Pahom doesn't. Every deal after that is a trap we watch him walk into. |
| A goal you can see | Land lights up under his feet: progress is literally on screen. |
| A clock you can see | The sun moves across the sky in one shot after another; no timer, no numbers. |
| Rule of three | "There's better land further on" — three times, each one smaller in frame, lonelier. |
| Setup / payoff | The first shot is a plain 1×2 patch of earth and a shovel. We don't know what it is. The last shot tells us. |
| Choice under pressure | "Just to that hill" — every extension is his decision, not bad luck. |
| Economy | Three characters, ~15 lines, ~4 minutes. Silence and music do the rest. |

## Characters

- **Pahom** — a farmer, warm, proud, a little restless. Wants: more land. Needs: to see what he has.
- **Anna** — his wife. Content. Her motif: she sets two plates. Later one.
  (Tolstoy's servant digs the grave; we give that to Anna, so the person he left is the one who stays.)
- **The Stranger** — a polite man in a hat. Sells the land, makes the offer. Never says he's the
  Devil; the hat on the ground marking the start does the work.

The cast are block characters (`body: blocky`): `farmer` (core sample), `anna` and `stranger`.

## Visual rules

- **One world, top-down readable.** The `map_diorama` land, toy look. Land Pahom owns glows
  warm; everything else stays plain.
- **The sun is the clock.** Warm dawn → hard white noon → long orange shadows → red rim.
- **Camera grammar.** Close and low while he's happy; higher and wider as he gets greedier.
  The only fast cuts are the run. The ending is the slowest shot in the film.
- **Sound.** No score in the opening. Music enters with the first purchase and drops out
  completely for the last steps of the run: breath, footsteps, silence, one thud.

## Beat sheet (Pixar story spine, ~4 min)

| # | Spine | Beat | Time |
|---|---|---|---|
| 0 | — | **Cold open.** Top-down: a 1×2 patch of fresh earth, a shovel. Hold. Cut to black. Title. | 0:00 |
| 1 | Once upon a time… | Dawn on a small farm. Anna sets two plates. "We have enough." | 0:15 |
| 2 | Every day… | Pahom looks past the fence: "With enough land, I wouldn't fear the Devil himself." Behind him, on the fence, the Stranger, listening. | 0:35 |
| 3 | One day… | The Stranger sells him the field next door. The fence moves out; the land lights. Music starts. | 0:55 |
| 4 | Because of that… | "There's better land further on." ×3 — bigger plots, farther away, Anna smaller each time. Second plate missing. | 1:15 |
| 5 | Because of that… | **The offer** on a hilltop at dawn. The Stranger sets his hat on the ground. "Everything you walk around before sunset is yours. Be back here by then." | 1:50 |
| 6 | Because of that… | The walk. Land lights behind him. "Just to that lake." "That hill too." The sun climbs, peaks, starts to fall. | 2:15 |
| 7 | — (the turn) | He looks back. Pull-out: the hat is a speck. The sun touches the hills. | 3:00 |
| 8 | Until finally… | The run. Cross-cut: sun / hat / him. Music drops out. He reaches the hat. Falls. "Well run. All of it is yours." | 3:15 |
| 9 | And ever since… | Anna digs. Top-down: the 1×2 patch from the cold open, inside all that glowing land. Caption: Tolstoy's last line. | 3:45 |

## What renders today vs FUTURE

Renders today on `map_diorama` with the existing cues as placeholders (claim light = `stores light`,
sky shift = `grade`). The `# FUTURE` lines in the script name what the set needs next:

- `[viz: claim follow pahom]` — land lights under an actor as they walk (GPU tiles, like the stores).
- `[viz: sun <dawn|noon|dusk|set> dur N]` — sun arc + sky colour.
- `[viz: fence <radius>]` — a fence ring around the owned land.
- `[viz: plot]` — the 1×2 earth patch and shovel.
- Marks for the farm, the hill, and a far walk loop (`walk_1`…`walk_4`).
