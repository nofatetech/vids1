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
| 2 | **Timing report per card.** After a render, `output/<name>.timing.json` lists real seconds per scene (from the Director's clock) and per card and beat; the story check reads it instead of estimating. | The report for Open Channel matches the video to the frame |
| 3 | **Silent action beats.** Action is first-class, not only something that runs beside dialogue: `[beat: 3 ch02 stops his hand above the port]` holds the picture for its time (optional insert or shot), so a scene can turn with no line at all. `>` action lines can become beats with `--action-beats`. | A scene with no dialogue renders, and its timing shows in the report |
| 4 | **Faces that act.** Emotes drive the face (blocky pixel face and rigged faces): eyes, brows, mouth shape, a held look. Reactions read without a line. | `(scared)` and `(laughing)` look different in a close-up |
| 5 | **Montage and intercut.** `## MONTAGE {card: S10}`: short shots over music, no lines needed. `[intercut: room car]` alternates two places for a stretch, so a call or a race cuts by intent, not only by speaker. | The pager montage plays as a montage |
| 6 | **Overlaps and pauses.** Interruptions (`ch01: Wait— / ch02: (over) Go!`), held silences, a line said under breath while another speaks. | A fight scene with interruptions renders cleanly |
| 7 | **Music by emotion.** `[music: dread]`, `[music: release]` cue a mood from the pack's library, with stings on turns (a card's value change can cue one). | Turns are heard, not only seen |
| 8 | **Variations.** `--variant b` renders a scene's alternate block (`## … {card: S07, variant: b}`) so two versions can be compared side by side. | Two cuts of one scene render in one command |
| 9 | **Audience loop.** `tools/retention_map.py <youtube-retention.csv> <episode>` maps the audience curve onto scenes, cards and beats ("40% leave during S02"). | A real video's drop-offs land on named cards |
| 10 | **Cut-downs.** Trailer and Short from the cards: pick the hook, the turn and the best image; end before the twist. | `render.sh <ep> --cut trailer` gives a 30 s trailer |

Slices 1–2 are small and make every story measurable; 3–6 are what Open Channel's rewrite needs.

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

Open Channel (a 5-minute techno-thriller, private) is the first story through the whole loop: the
story folder passes the check; the 3D script is rewritten from the cards; the render's timing
report is compared with the cards; a few viewers' notes go into notes.md. Each slice above is built
only when this film, or the next, needs it.

## Open questions

1. Does the story check live only in the skill, or also as a copy in `tools/` so Vids1 works without the skills repo?
2. Action beats: new verb `[beat:]`, or render `>` lines by default?
3. Faces: extend the blocky pixel face first, or go straight to blend shapes on rigged actors?
