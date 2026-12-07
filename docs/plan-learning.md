# Plan — Learning: a filmmaking course, live DIY sessions, "how they did it" stories  [M15]

**Status: ideas.** Builds on the public-domain library in
[`plan-content-packs.md`](plan-content-packs.md) (M14) and the cinematography layer
([`plan-moviemaking.md`](plan-moviemaking.md), M10). Three parts, one idea: **Vids1 teaches by
showing its own source.** Every lesson is a Vids1 episode, and its script is the lesson text.

## 1. Mini filmmaking course ("Film School")

A `shows/film_school/` show: about 12 short lessons (2–4 min). Each one teaches one concept,
shows it **wrong then right** with the same cast and set, and ends with an exercise. Students
copy the episode, change one line, and render.

| # | Lesson | Shown with | Vids1 feature it exercises |
|---|--------|-----------|-----------------------------|
| 1 | What a script is: scene, line, direction | Aesop *Fox and Crow* | parser, `## Scene:`, `[...]` |
| 2 | Shot sizes: wide, medium, close | same scene, three shots | `[shot:]` |
| 3 | Framing: rule of thirds, headroom, lead room | two actors talking | camera framing |
| 4 | The 180° rule and shot/reverse-shot | a broken take, then the fixed one | camera placement |
| 5 | Blocking: who moves where, and why | Tolstoy *How Much Land* bargain | `[place:] [walk:] [wait:]` |
| 6 | Light and mood | one scene lit calm / tense / night | moods, grade |
| 7 | The Kuleshov effect: one face, three meanings | neutral close-up cut against soup / coffin / child | edit order changes meaning |
| 8 | Editing rhythm: cut on action, pacing, J and L cuts | a chase | timing, voice pace |
| 9 | Sound: dialogue, foley, ambience, music, loudness | a silent scene built up layer by layer | audio, M13 own sounds |
| 10 | Story shape: rule of three, setup/payoff | Grimm | formats |
| 11 | Previs and storyboards | plan a scene before shooting it | previs tier, prep check |
| 12 | Make your own 30-second film | the student's own | everything |

Deliverables per lesson: the episode (`episodes/film_school/NN_<slug>.md`), a "broken" twin
for the wrong-then-right comparison, a lesson page (`docs/learn/NN_<slug>.md`: concept, what to
look for, exercise, glossary), and a starter file for the exercise.

Ideas:
- **Annotated render mode:** an overlay that shows the script line being played and a teacher
  note (`# note:` comments promoted to on-screen callouts). The HUD belongs to the showcase work
  (M12); ask there for a hook rather than building a second one.
- **Split screen:** the script on the left, the picture on the right. It's one of the styles, so
  any episode can be rendered as a lesson.
- **"Fix this scene" exercises:** an episode with deliberate mistakes (crossed line, cut
  mid-word, wrong mood). The prep check could later flag some of them automatically, which makes
  them graded exercises.
- **Glossary as data:** film terms with a one-line definition and the lesson that shows them;
  the course pages and the in-video callouts read the same list.
- **Languages:** English first; Spanish later through M6 localization (same episodes, new
  voices and captions).

## 2. Live DIY movie making

Making a film in front of an audience (a class, a workshop, a stream), with the picture
updating as the script changes.

- **Live mode in the Studio:** save the `.md` and the preview replays the current scene within a
  second or two (`preview` timing, cached voices, no movie export). This is the one core
  feature the whole idea depends on; scope it as its own slice.
- **Step-through Director:** pause on a line, step to the next beat, show what the Director
  resolved (who stands where, which shot, which mood). That makes the pipeline visible for
  teaching and is also a debugging tool.
- **Formats for sessions:**
  - *10-minute film:* the audience picks a pack, two characters and a moral; we write and
    render live.
  - *Kids' workshop:* the blocky cast plus three commands (`say`, `walk`, `shot`); every child
    leaves with an MP4.
  - *Remake challenge:* same Aesop fable, three groups, three styles (noir `bw`, vertical,
    `anaglyph`); compare.
  - *Director's cut:* one script rendered with two different shot plans side by side.
- **Workshop kit:** a facilitator guide (timing, setup checklist, offline install: Godot, Piper
  voices, fetched assets), printable cheat sheets (script syntax, shot sizes), and a USB/offline
  bundle so a room without internet works.
- **Record the session itself:** screen and voice capture as a "making of", which is the start
  of §3 for our own films.

## 3. "How they did it" stories

Short reenactments of how something was first done, played by the archetype cast in the
generic sets. All of them are historical events or public-domain works; the scripts are ours.

**Film history** (everything before 1931 is safe to reenact; for later techniques we explain
the technique, never reuse the footage or its look):
- The Lumière train arrival (1896) and the "audience fled" myth: what really happened.
- Méliès' stop trick: stop the camera, swap the actor, restart. We reproduce it with a cut.
- Muybridge's galloping horse (1878): settle a bet with 12 cameras; leads into frame rates.
- Kuleshov's experiment (pairs with lesson 7).
- Early close-ups and crosscutting; the first montage; the Odessa-steps rhythm (1925).
- Foley's live sound for early talkies; we perform it with M13 own sounds.
- Techniques without footage: the dolly zoom, bullet time, the multiplane camera, matte paintings,
  explained with our own camera.

**Science and invention:**
- Eratosthenes measures the Earth with a well and a shadow.
- Archimedes and the crown (Eureka); Galileo's ramps and falling bodies.
- John Snow's cholera map (1854): data that stopped an epidemic. A good data-driven episode.
- Semmelweis and handwashing; Pasteur's swan-neck flask.
- Franklin's kite; Morse's first message; Harrison's clocks and longitude.
- Gutenberg's press; how paper and printing spread.
- The Wright brothers' wind tunnel; Ada Lovelace's Note G (links to M14 §5).

**How things are made** (generic processes, no client content): bread, paper, glass, a book,
a radio. Uses the factory/workshop set and the Mover, and shows off the data-driven
"journey" format already used for `order_journey`.

**Making of our own films:** every pack sample gets a "how we made it" companion (script,
previs, the shot plan, render), which is marketing for Vids1 and course material at once.

Format: a new `how-they-did-it` skeleton: the problem → the people and what they had → the
attempt(s) → the trick or insight → what it changed → "try it yourself".

## 4. Where it lives

```
shows/film_school/            the course show
episodes/film_school/         lesson episodes + their "broken" twins
episodes/how_they_did_it/     reenactments
docs/learn/                   lesson pages, glossary, workshop kit, cheat sheets
templates/episodes/           how-they-did-it, lesson (concept → wrong → right → exercise)
```

## 5. Slices

1. **Lesson pilot:** lessons 2 (shot sizes) and 4 (180° rule) with their broken twins and
   pages; proves the wrong-then-right shape.
2. **Live mode** in the Studio (save → replay the scene) plus the step-through Director.
3. **"How they did it" pilot:** Méliès' stop trick (a film lesson and a story at once) and
   Eratosthenes.
4. **Workshop kit** + the kids' workshop format; run one session and fold back what broke.
5. The rest of the course; annotated render mode once M12's HUD hook exists.
6. Spanish versions through M6.

## Open questions

- Is the course public and free (a showcase for Vids1), or a paid workshop product, or both?
- Who is the first audience: kids, film students, or business users making explainers?
- Is live mode (§2) core Vids1 (likely yes) or a Studio add-on?
