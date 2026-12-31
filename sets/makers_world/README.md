# makers_world

A small, reusable Makers Clubs site plan for promo and explainer videos. It is made from
procedural shapes, so it has no external asset downloads.

The high-level map shows a city area, a remote track area, a mobile club truck, and one simple
route between them. Each hub is a marker on the regional map, not a plan of the facility. There
are no interiors or character models. Small dots stand for illustrative participant activity.
The terrain and distance are conceptual, not to scale.

## Use it

Set `set: makers_world` in an episode. Available camera setups:

- `master` — both connected hubs
- `city` — simple city hub marker
- `route` — road and approximate city-to-track distance
- `track` — simple track hub marker

Example data cards:

```markdown
[cue: stat Hubs=5]
[cue: stat Projects=12]
```

The panel is labeled **Concept Map · Not to Scale**. The sample shows an approximate route
distance and illustrative activity markers. Replace or remove those values for a real promo.
Hide the panel with `[cue: stats off]`.

Use `[cue: focus city]`, `route`, or `track` to show only that map label. Use
`[cue: focus all]` for the overview.

The sample episode is `episodes/makers_clubs_world.md`.
