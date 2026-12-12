# Plan: The House, a stage for reality shows  [M18]

**Status: plan only** (2026-12-12). Nothing built. Builds on the studio
([`plan-studio.md`](plan-studio.md), M17): stage, sets, surfaces, setups, feeds, graphics, live
mode and keying. Characters and relationships come from the universe
([`plan-universe.md`](plan-universe.md), M7); branching seasons can use the story graph (M8).

**Goal:** a house that works as a studio. Rooms are sets, every room has fixed cameras, a
confessional reuses the desk tech, and the house remembers who is where and how people feel about
each other from one scene to the next. The same house serves four kinds of show:

1. **Scripted reality**: episodes written by hand, set in the house.
2. **Simulated house**: the cast are agents (or NPCs) living in a simulation; a story editor turns
   what happened into episode scripts; the house can also run live.
3. **Remote house**: real people film at home and appear on the house's screens, later keyed into
   its rooms.
4. **Twin of a real house**: a real location modelled from a floor plan or IFC, used to plan
   coverage and make recap graphics for a real production.

**Bias:** same as M17. Each level renders something on its own; scripts and videos come first.
The public repo holds a generic house and a made-up cast; formats, brands, real people and
portals live outside it (packs, and NoFateOS for the business side).

---

## 1. Model: the house is a stage

| Studio layer (M17) | In the house |
|---|---|
| **Stage** | The house: floor plan, walls, doors, garden, in metres. `sets/house_a/` |
| **Set** | A room and its furniture: living room, kitchen, bedroom, garden, pool, confessional |
| **Dressing** | Day/night, season, a show's colours and signs; packs bring their own |
| **Rig** | Practical lights per room (lamps, windows, fridge), a day/night cycle |
| **Surface** | The living-room TV (host messages, challenges), the confessional screen, a board in the kitchen |
| **Setups** | Fixed **room cams** (high corners, wide, CCTV look) plus a few **roaming** setups |
| **Feed** | As in M17: images, video, text, data on any surface |

New in the house:

- **Rooms** are named areas with bounds, doors and seats. A character is always in exactly one
  room. Moving between rooms is a walk along a `Paths/` route through doors.
- **Room cams** are setups owned by a room. The auto-editor picks among the cams of the room
  where the talking happens, so a scene never has to name a camera.
- **The confessional** is a one-chair, one-camera set with the desk show's graphics (lower third
  with name and day count). It is the first room to build: it reuses everything in M17 level 0.

## 2. House state: what persists between scenes

Today each scene sets up its own stage. A house needs memory. `HouseState` is a resource saved
with the production (one file per day or episode):

| Field | Example |
|---|---|
| `day`, `time` | day 4, 21:30 (drives dressing: light, night, outdoor sky) |
| `positions` | `{"ada": "kitchen", "bo": "garden"}` |
| `relationships` | per pair: `trust`, `like`, `rivalry` in -1..1, plus a short label ("alliance") |
| `mood` | per character, one of the existing moods (M7), which shapes voice delivery |
| `flags` | anything a format needs: `nominated`, `immune`, `task_done` |
| `objects` | props that moved or changed: the trophy is in the bedroom, the fridge is empty |

`CharacterData` already has `relationships` and `personality`; in a house they are the **starting
values**, and `HouseState` holds how they changed. Scripts can read and set it:

```
## Scene: kitchen — night {day: 4}
[enter: ada kitchen]          # walk in through the door; positions update
[state: ada.bo trust -0.2]    # a change the story editor or writer records
```

A scripted episode may ignore state entirely; it is only required for the simulated house.

## 3. The simulated house

The house runs as a **simulation** that doesn't need a camera, and episodes are cut from what
happened, the way real reality TV is made.

```
sim (headless, fast)  →  event log (JSON lines)  →  story editor  →  episode .md  →  render
         ↑                                                ↓
   house rules, format, audience input           highlights, arcs, confessionals
```

- **The sim runner** (`tools/house_sim/` or a headless Godot scene) advances time in ticks. Each
  tick, every character chooses an action from a small set: move, talk to, do a task, use an
  object, sleep, go to the confessional. Choices come from:
  - **NPC brains** (behaviour trees or utility scoring; LimboAI or Beehave, see M17 §6): cheap,
    deterministic with a seed, good for extras and tests;
  - **agents from outside** through the same bridge M17 §5 plans for co-hosts (socket or HTTP):
    each turn the house sends the agent what it can see and hear, the agent answers with one
    action and, if it talks, its line. The house validates the action against the rules.
- **The event log** is the source of truth: one JSON line per event (`talk`, `move`, `task`,
  `confess`, `vote`, `state_change`), with day, time, room, who, text and the state change. It is
  replayable: the same log rebuilds the same `HouseState`.
- **The story editor** reads a day's log and writes an episode: it finds the arcs (a conflict, an
  alliance, a task that went wrong), orders them, cuts in confessionals that comment on them, and
  writes ordinary Vids1 `.md` with scenes, lines, `[enter:]`, room names and moods. It can be a
  script with rules first and an AI agent later. Its output is a draft: a person approves it before
  render.
- **Confessionals** are generated on demand: the story editor asks a character's agent "how did
  you feel about X" and gets lines in that character's voice.
- **Live**: the same sim at real-time speed, rendered through `live.sh` (M17 level 2), with room
  cams auto-switched to the busiest room. A 24/7 stream is just the live mode left running.
- **Seeds and budgets**: a sim day has a seed, a token budget for agents and a tick limit, so a
  season can be re-run and costs are known before it runs.

**Rules for agents in the house** (enforced by the runner, not by the agents):

- Every character is labelled synthetic in credits, with the agent's name and version.
- No character is a double of a real person (M17 §5 consent rules apply unchanged).
- The runner filters lines against a content policy before they enter the log; a refused line
  becomes a `refused` event, never silently dropped.
- Agents only see what their character could see and hear (same room, the house TV), never the
  log or other characters' confessionals.

## 4. Real people in the house

- **Screens first** (no keying): a contestant's phone clips play on the living-room TV or in the
  confessional screen, like M17's guests on screens.
- **Keyed in** (M17 level 1): a video-plane actor at a room mark. Fixed room cams suit keying well:
  the clip is filmed for one fixed angle.
- **Mixed casts**: real people plus NPC or agent housemates, neighbours, the "voice of the house".
- **Live remote house**: each contestant on a webcam, keyed live in OBS onto room surfaces or marks.

## 5. A real house as a twin

For a real production, the house is built from its plan:

- **DXF floor plan** → the generator in M17 §6 extrudes walls and doors into a grey-box
  `house.tscn`; rooms come from closed polygons and their labels.
- **IFC** (Bonsai, M17 §7) when the house is modelled properly; `IfcSpace` becomes a room, and
  each element keeps its `GlobalId` in glTF extras.
- **Uses:** plan camera and microphone coverage before the shoot (see what each cam sees, find
  blind spots), and make recap graphics from tracked positions ("where everyone was at 2am") as a
  2.5D map or a fly-through.

## 6. Levels and slices

| Level | What works | Slices |
|---|---|---|
| **0. Scripted house** | A written episode in a house with rooms, room cams and a confessional | 1–3 |
| **1. Remembering house** | `HouseState` carries over between scenes and episodes | 4 |
| **2. Simulated house** | NPCs live in the house; a day's log becomes a draft episode | 5–6 |
| **3. Agents and live** | Outside agents as housemates; the house streams live | 7–8 |
| **4. Real people and real houses** | Keyed contestants; a house from a floor plan | 9–10 |

1. **`house_a` stage.** Built from code in metres like `studio_a`: living room, kitchen,
   bedroom, garden, confessional; doors and paths between rooms; two or three room cams per room,
   framed per aspect like the studio. CC0 pieces only. Done: a two-room scene renders wide and
   vertical.
2. **Rooms in scripts.** `## Scene: living_room` picks the room and its cams; `[enter: ada
   kitchen]` and `[leave: ada]` walk through doors; the auto-editor cuts between room cams.
   Done: a scene that follows two people from the kitchen to the garden.
3. **Confessional.** One chair, one cam, day counter and name graphics; `[confess: ada]` cuts to it
   mid-scene and back. Done: `episodes/house_demo.md`, a made-up cast's first day.
4. **`HouseState`.** Saved per episode; `{day:}`, positions, relationships, moods, flags;
   `[state:]` directive; the prep check warns when a scene puts someone in two rooms. Done: day 2
   starts where day 1 ended.
5. **Sim runner with NPC brains.** Ticks, actions, rules, seeds, the event log; a text view of the
   log for debugging. Done: a seeded day with four NPCs produces the same log twice.
6. **Story editor, rules first.** Log → draft `.md` with the day's top arcs and confessionals.
   Done: a sim day renders as a 2-minute episode with no hand edits.
7. **Agent bridge.** The socket/HTTP bridge from M17 §5: perception in, action out, budgets,
   content filter, labels. Done: one agent housemate among NPCs for a full sim day.
8. **Live house.** Sim at real time through `live.sh`, room cams switched by activity, house TV
   fed by the producer. Done: a one-hour live test stream.
9. **Real contestants.** Clips on house screens, then keyed at marks; mixed cast episode.
10. **House from a floor plan.** DXF → grey-box house with rooms; then IFC. Coverage view for
    planning cams.

## 7. Where things live

- **Here (public):** the generic `house_a`, rooms, room cams, `HouseState`, the sim runner, the
  bridge protocol, a rules-based story editor, a made-up cast, `house_demo`. CC0/CC-BY only.
- **Packs (private):** a show's house dressing, logo, cast, voices, real contestants' clips.
- **NoFateOS (the business side):** formats, seasons, casting, releases and consent, audience
  votes, sponsors, publishing; agents as principals with versions. NoFateOS calls the sim and the
  renderer; it never needs Godot code. See NoFateOS `docs/work/media-shows/spec.md`.

## 8. Rules

- This repo is public: made-up people, houses and shows only.
- Synthetic characters are labelled in credits; no doubles of real people without written consent
  and a way to withdraw it (M17 §5).
- Agent output goes through the content filter and a person's approval before it is rendered or
  published. Live mode has a delay and a kill switch.
- Audience input (votes, suggestions) arrives as ordinary events through the bridge; this repo
  never counts or verifies votes.

## Open questions

1. Sim runner: a headless Godot scene (one codebase, same rooms) or a small separate program that
   only shares the house's room graph (faster, easier to test)?
2. `HouseState` per episode file, or one log per season with snapshots?
3. Story editor: in this repo (rules) with the AI version outside, or all of it outside?
4. How much the audience may steer a live sim: only votes the format defines, or suggestions that
   change an agent's goals?
5. Room cams: hand-placed per room, or generated from the room's polygon (corners, height)?
