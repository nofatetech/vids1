# studio_a

A TV studio with a news/talk desk (Vids1 M17, `docs/plan-studio.md`). Built from code in real
metres by `studio_a.gd` (no fetched assets): a 16 x 12 m stage, a 4.8 x 2.7 m LED wall, two
side screens on stands, a desk with a screen on its front, an anchor chair and a guest chair,
three-point light and coloured wall washes. Camera setups are framed for the render's aspect
ratio when the set loads, so wide, vertical and square all work from the same script.

- Marks: `anchor` (seat, behind the desk), `guest` (seat), `wall` (standing by the LED wall), `center`
- Setups: `master` (front; the auto-editor's direction), `wide`, `wall`, `desk`, `anchor_close`, `guest_close`
- Surfaces: `wall_main`, `side_l`, `side_r`, `desk_front`

Directives (from `domains/studio/studio_set.gd`, any studio set):

| Directive | Does |
|---|---|
| `[feed: wall_main chart.png]` | picture or video on a surface; kind from the extension |
| `[feed: wall_main image chart.png fill]` | `fill` crops to fill (default: fit) |
| `[feed: side_l video clip.mp4 loop sound]` | any common video format (converted once with ffmpeg to Ogg Theora, cached); `loop`; `sound` plays its audio (default muted) |
| `[feed: side_r text "Big words" "small"]` | a text slate in the show's colours |
| `[feed: wall_main off]`, `[feed: all off]` | back to the idle screen (the show's name) |
| `[lower_third: "Ada Lovelace" "Guest"]`, `[lower_third: off]` | name strap above the captions |
| `[bug: "CHANNEL"]` | corner logo text |
| `[ticker: "one" "two" "three"]` | scrolling strip along the top |
| `[card: "Title" "Subtitle"]`, `[card: off]` | full-screen title card |
| `[cue: dress name="MY SHOW" accent=#e94f37]` | the show's name on idle screens and its accent colour |

Feed files are found next to the episode, in its `media/` folder, or in `res://media`, so an
episode kept outside the repo brings its own pictures.

**Direct the cameras.** With one anchor, the auto-editor keeps cutting to close-ups and the
screens are rarely seen. Start a desk segment with `[camera: manual]`, then each
`[shot: setup wall|desk|wide|anchor_close|guest_close]` holds until the next one;
`[camera: auto]` hands back to the editor (good for anchor–guest talk). Episode: `desk_demo`.
