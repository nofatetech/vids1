# Plan — Public-domain content packs: actors, sets, formats, sample episodes  [M14]

**Status: ideas.** Nothing here is built yet beyond what exists today: the `public_domain`
universe (`sage`, `glyph`, and the blocky Tolstoy trio `farmer` / `devil` / `kid` from *How Much
Land Does a Man Need?*), the `fable` / `interview` / `promo` formats, and the `kitchen_night` /
`loading_yard` sets. This plan turns that start into a library that renders out of the box.
The companion plan [`plan-learning.md`](plan-learning.md) (M15) builds the course and
"how they did it" stories on top of it.

## 1. Shape: packs, built on a shared core

A **pack** is one source (Aesop, Grimm, Holmes…) shipped across all four template axes
([`plan-templates.md`](plan-templates.md)):

```
universes/public_domain/
  characters/            shared archetype cast (the core, §3)
  packs/<pack>/
    characters/          pack-only characters (a costume over an archetype, or new)
    episodes/            2–3 sample episodes that render as-is
    formats/             a story shape this source suits (copied into templates/episodes/)
    pack.md              source edition, synopsis list, casting table, open ideas
  LICENSES/              one note per sourced text edition and asset
sets/<set>/              generic sets shared by every pack (§4)
```

**Reuse is the point.** One forest and one fox serve Aesop, Grimm, Panchatantra and Anansi. So
the work is mostly the **archetype core + generic sets**; a pack is then scripts and casting.

Open decision: one `public_domain` universe with `packs/` inside (above), or one universe per
pack (`universes/aesop/`)? The first keeps the archetypes shared without cross-universe
casting; the second matches how `CastRegistry` discovers universes today.

## 2. Story packs

Ranked by reuse and how easily they fit short videos.

| Pack | Why | Needs (beyond the core) |
|------|-----|--------------------------|
| **Tolstoy+** (extend what exists) | Cast exists. Finish *How Much Land* (the bargain, the day's walk, the grave); add *Three Questions*, *Ivan the Fool*, *Where Love Is, God Is* | steppe/field, hut (a `kitchen_night` variant), hermit, cobbler |
| **Aesop** (the `fable` format already points here) | Tiny, moral built in; ideal 30–40 s vertical clips | animal archetypes |
| **Grimm / Perrault** | The most-known plots | forest, cottage, castle, well; witch, woodcutter |
| **Andersen** | *The Emperor's New Clothes* as a satire format; emotional range | throne room, street |
| **Sherlock Holmes** (all US PD since 2023) | Mystery format: crime → clues → deduction → reveal | Victorian study, foggy street |
| **Gothic**: *Frankenstein*, *Dracula*, *Jekyll & Hyde* | Seasonal (Halloween) content, the monster archetype | lab, castle at night, `mood: tense` |
| **Shakespeare** | Soliloquies and comic scenes; one stage set covers everything | theater stage |
| **Alice / Oz** (the books) | Surreal worlds that show off the 3D stage | tea party, road, emerald city |
| **Don Quixote / Lazarillo** | Knight-and-squire two-hander; the Spanish-language track later | windmill field, inn |
| **World myths & tales**: Greek, Norse, *Journey to the West*, *Arabian Nights*, Panchatantra, Jataka, Anansi, *Popol Vuh* | Global, not Euro-only; tricksters in every culture | desert market, mountain, sea, night sky |
| **R.U.R.** (Čapek, 1920) | The play that coined "robot"; pairs with the factory set | `loading_yard` as a factory |
| **Historic speeches & letters** (Gettysburg Address, Declaration texts, Socrates' *Apology*) | Monologue format; civics/education | stage, podium |

## 3. Archetype core (~25 actors)

Each archetype is one `CharacterData` `.tres` (blocky or procedural) with `tags:` the cast
picker can filter on (`animal`, `trickster`, `royalty`, `elder`, `villain`…) and a default,
commercially safe voice (see the voice license note in M11). A pack restyles an archetype by
palette and accessories (crown, cape, hat, staff), not by a new model.

- **People:** narrator/storyteller, elder/sage, king, queen, peasant/farmer, merchant, child,
  knight, squire, detective, companion, scientist, witch/wizard, soldier, crowd extra.
- **Animals:** fox, crow, tortoise, hare, wolf, lion, mouse, owl, lamb, ant, grasshopper.
- **Other:** devil (exists), monster, ghost, robot.

The animals need a quadruped/bird body: either a blocky animal body type or image cutouts
(`look = "image"`) from CC0 art. Decide per animal; cutouts are the cheap first pass.

## 4. Generic sets ("worlds")

Built once, each with a day/dusk/night mood range, each used by several packs:

| Set | Used by |
|-----|---------|
| field / steppe | Tolstoy, Aesop, Quixote |
| forest path | Grimm, Aesop, Anansi |
| cottage / hut interior | Tolstoy, Grimm (a `kitchen_night` variant) |
| castle / throne hall | Andersen, Shakespeare, Gothic |
| Victorian study + foggy street | Holmes, Jekyll |
| theater stage (curtains, spotlight) | Shakespeare, speeches, promos, the course (M15) |
| lab / workshop | Frankenstein, R.U.R., algorithm and science stories |
| market / bazaar | Arabian Nights, merchant tales |
| night sky / abstract void | myths, math, "inside the idea" shots |
| classroom / blackboard | algorithms, the course (M15) |

Sources: Kenney, Quaternius, Poly Haven, ambientCG (CC0) through the `assets.json` fetch flow.
A **storybook style**: public-domain paintings (Bruegel, Hokusai, Turner, Doré engravings,
Tenniel's *Alice*, Denslow's *Oz*) as 2D backdrops or skyboxes. Those are the books' own
illustrations, so they're also the safe "look" reference (§7).

## 5. Ideas & algorithms pack

Characters act out the idea; the steps come from data (`data:` frontmatter), so one format
renders any input.

- **Sorting:** blocky kids line up by height and swap neighbours (bubble, insertion, merge as
  "split the class in two").
- **Tower of Hanoi**, framed by its "temple of Benares" legend.
- **Shortest path (Dijkstra)** in `loading_yard`: a van routes between buildings.
- **Binary search:** "guess my number" between two characters.
- **Euclid's GCD, Sieve of Eratosthenes, Königsberg bridges, Conway's Life** (a grid of tiny
  actors).
- **Zeno's Achilles and the tortoise:** reuses the Aesop tortoise.
- **Plato's *Meno*:** Socrates and the boy doubling the square, the Socratic format's model.
- **Decisions:** prisoner's dilemma, Monty Hall, the tragedy of the commons.
- **Ada Lovelace's Note G:** the first published program, as a story (links to M15 §3).

A format `algorithm-walkthrough`: problem → naive try → step loop (from data) → result → why it
works. The Director turns each data step into blocking (`[walk:]`, `[place:]`).

## 6. New format skeletons (`templates/episodes/`)

| Format | Shape | Packs |
|--------|-------|-------|
| `trickster` | the weak one outwits the strong | Anansi, fox tales, Ivan the Fool |
| `rule-of-three` | three tries; the third one works (or fails) | Grimm, Goldilocks-style tales |
| `mystery` | crime → clues → deduction → reveal | Holmes |
| `socratic` | question → wrong answers → guided discovery | Plato, the course |
| `algorithm-walkthrough` | see §5 | ideas pack |
| `soliloquy` | one actor, spotlight, slow push-in | Shakespeare, speeches |
| `bedtime` | narrator in a chair frames the tale, cut into the set, back to the chair | every pack |
| `court-satire` | ruler + crowd + one honest voice | Andersen |

## 7. Licensing rules (extend the locked rule in `universes/public_domain/README.md`)

- **The text edition must be public domain too.** A modern translation is not: use pre-1931
  translations (US) or write our own retellings, which short videos need anyway. Record the
  edition in `LICENSES/`.
- **Book, not film.** Oz has silver shoes (ruby is MGM's); Frankenstein's creature gets no flat
  head and neck bolts; no studio-version princess looks. Use the original illustrations
  (Tenniel, Denslow, Doré, Paget for Holmes) as the reference.
- **US PD is not worldwide PD.** Check life+70 for each author; Aesop, Grimm, Tolstoy, Doyle,
  Shakespeare, Cervantes are PD everywhere.
- **Trademarks outlive copyright.** Skip recently freed characters that are still brands
  (Steamboat Willie, Popeye…).
- **Music:** PD compositions only in **CC0/PD recordings** (e.g. Musopen) or rendered by us; a
  recording has its own copyright.
- **Art, models, sounds:** CC0 or ours, one `LICENSES/<id>.md` each. **Voices:** only
  commercially safe Piper voices in shipped samples.
- **No client content** in this public repo.

## 8. Audio per pack

Sources, MIDI rendering, generated audio and looks: see
[`plan-media-library.md`](plan-media-library.md) (M16).

A small CC0 kit shared by all packs: ambiences (forest, wind, rain, crowd, fire, sea, night),
foley (footsteps, door, knock, hoof, thunder), stingers. PD music cues mapped to moods: Grieg
(*Hall of the Mountain King*, tense), Satie (calm), Joplin (comic), Bach (formal), Mussorgsky
(*Night on Bald Mountain*, Gothic). Depends on M13 own-sound files.

## 9. Slices

1. **Core A:** 8 archetypes (narrator, sage, king, peasant, fox, crow, tortoise, hare) + field
   and forest sets + the pack folder convention + `pack.md` template.
2. **Aesop pack:** 3 vertical episodes (*Fox and Crow*, *Tortoise and Hare*, *Ant and
   Grasshopper*) in the `fable` format.
3. **Tolstoy+:** *How Much Land* as a full three-scene episode on the field set.
4. **Ideas pilot:** bubble sort with the blocky kids, data-driven.
5. **Formats:** `bedtime`, `trickster`, `mystery`, `socratic` skeletons.
6. Then by demand: Holmes, Grimm, Gothic, Shakespeare, myths, the rest of §5.

## Open questions

- One universe with packs, or a universe per pack (§1)?
- English and Spanish together from the start for Quixote / *Popol Vuh*, or English first?
- Does the ideas pack (§5) live in core or join the showcase work (M12)?
