# Plan — ElevenLabs voices  [M13 step 2]

The most realistic voices for hero characters and client videos, with acting from the script's
`(emote)`, without giving up what Vids1 already guarantees: renders that repeat exactly, no
network while rendering, drafts that cost nothing, and only commercially safe audio.

Status: planned, not built. Written 2026-12-09 from ElevenLabs' docs of that date
([models](https://elevenlabs.io/docs/models), [convert](https://elevenlabs.io/docs/api-reference/text-to-speech/convert),
[with timestamps](https://elevenlabs.io/docs/api-reference/text-to-speech/convert-with-timestamps),
[API pricing](https://elevenlabs.io/pricing/api)). Check those again before building: models and
prices change often.

Builds on: Kokoro voices (M13 step 1, `domains/audio/tts.gd`, `tools/kokoro_tts.py`), the voice
catalog ([`voices.md`](voices.md)) and the audio-sources plan ([`plan-audio.md`](plan-audio.md) §4).

## 1. What we get

- **Realism and acting.** `eleven_v4` (default) is ElevenLabs' most emotive model and follows
  inline audio tags (`[whispers]`, `[laughs]`…), so `leo: (whisper) Prove it.` finally whispers.
- **Many voices.** The account's voices, the shared voice library, voices designed from a text
  description, and (with consent) cloned voices: fixes Kokoro's gaps (no child voices, three
  Spanish voices).
- **Word timing for free.** The `with-timestamps` endpoint returns per-character start/end times.
  We store them now; later they drive word-timed captions and better lip sync (visemes).

## 2. Cost, in numbers

API price per 1,000 characters (2026-12-09): `eleven_v4`, `eleven_v3`, `eleven_multilingual_v2`
$0.08; `eleven_v4_turbo`, `eleven_flash_v2_5` $0.04. Self-serve plans pay from plan credits at
the same dollar rate.

All 12 episodes in `episodes/` today hold ~2,250 characters of dialogue: about **$0.18** to voice
every line once with `eleven_v4`. A 5-minute episode is roughly 4,000–5,000 characters
(**~$0.35**). Retakes cost again, so the design makes every character be paid for once (§4).

Plan: Starter ($6/month) is the cheapest plan with commercial rights; the Free plan has none and
is never used for a video (§8). Creator ($22) if we want professional voice cloning.

## 3. Choosing a voice

Same places as today. An ElevenLabs voice is a **voice recipe** (`@name`) in
`voices/recipes.json`, the file local acting already uses (built 2026-12-09, [`voices.md`](voices.md) §6),
with `voice: eleven:<voice_id>`:

```
# character (.tres/.tscn)
voices = { "en": "@leo", "es": "@leo_es" }
# episode frontmatter
voices: { narrator: "@narrator_warm" }
```

A raw voice id also works (`eleven:21m00Tcm4…`) with default settings. ElevenLabs fields added to
a recipe:

```json
{
  "leo": {
    "voice": "eleven:<voice_id>",          // from tools/eleven_tts.py voices / search
    "name": "…", "source": "library",      // library | designed | account | clone
    "model": "eleven_v4",
    "settings": { "stability": 0.45, "similarity_boost": 0.75, "style": 0.3 },
    "fallback": "@kid_boy",                // what speaks when the line isn't bought yet
    "notes": "young, playful"
  }
}
```

Local fields (pitch, fx, gain) still apply after ElevenLabs, so a radio or phone effect works on
any voice.

Voice ids aren't secrets, so this file is public. The **fallback** is the key to free drafts: any
line not yet bought speaks with the recipe's local voice (Kokoro/Piper, with local acting), with correct timing, so the
whole episode can be blocked, timed and reviewed before spending anything.

## 4. Buying lines: the voice pass

Renders never call the API. A separate, explicit **voice pass** buys missing lines into a cache:

```
./render.sh cookie --voices          # dry run: what's missing, characters, estimated $; spends nothing
./render.sh cookie --voices --buy    # buy the missing lines, then stop
./render.sh cookie --buy-voices      # buy missing lines, then render (final renders)
```

- The pass runs inside Godot with the Director's own resolution code (cast, `voices:`, language,
  mood, emote), walking the beats without playing them: no second parser in Python, so what it
  buys is exactly what the render asks for.
- **Cache key**: model + voice id + settings (after mood) + seed + audio tags + text. Change a
  word and only that line is re-bought; nothing else changes.
- **Seed**: fixed per line (from the key), so a re-buy of the same request is as close to the
  same take as the API allows (seed is best effort).
- **Budget guard**: `--buy` refuses above `max_usd_per_run` (keys file, default $2) unless
  `--max-usd <n>` is given, and prints the plan's remaining credits first.
- **Ledger**: every purchase appends a line to `ledger.jsonl` (date, episode, line, voice, model,
  characters, $). `tools/eleven_tts.py usage` totals it per episode and month.
- **Prep check / call sheet** shows per role: `leo  12 lines  eleven 9 bought, 3 missing (kokoro
  fallback)  ~$0.02 to buy`.

### Retakes

A bought line can be re-rolled without editing the script: `./render.sh cookie --voices --retake
leo:3` (line 3 of Leo) buys a new take with another seed and keeps both; `{take: 2}` on the line
pins the one you liked. Old takes stay in the cache (and the ledger) until pruned with
`tools/eleven_tts.py prune <episode>`.

## 5. Delivery: emotes and moods

- **Emotes → audio tags.** `(whisper)` → `[whispers]`, `(laugh)` → `[laughs]`, `(angry)`,
  `(excited)`, `(sad)`, `(sigh)`… `voices/emotes.json` (local acting presets, with aliases in
  English and Spanish) gains a `tag` per emote that turns our words into the model's tags; an unknown emote passes through as `[emote]` (v4 accepts free
  tags) and the check lists it. Tags also work mid-line: `Prove it. (beat) [laughs] Fine.`
  Fallback lines use the local presets (speed, pitch, gain, effects) for the same emote.
- **Moods → settings.** The scene mood already sets pace; for ElevenLabs it also sets `speed`
  (clamped to what the API accepts) and nudges `stability`/`style` (tense: lower stability; calm:
  higher). Changing a scene's mood re-buys that scene's lines: the call sheet says so.
- **Continuity.** Each request sends `previous_text`/`next_text` (the neighbouring lines in the
  scene) so intonation flows across a conversation. They are *not* in the cache key: editing a
  neighbour doesn't re-buy a line (`--retake` does if you want the new context).

## 6. Code

| Where | What |
|---|---|
| `tools/eleven_tts.py` | stdlib only (urllib, no venv). `voices` (account), `search "<words>"` (shared library), `say <alias\|id> "text"` (audition; prints the cost), `usage` (subscription credits + ledger), `serve` (same JSON-lines protocol as Kokoro, plus `chars` and `usd` in each reply), `prune`. Later: `design "<description>"`. |
| `domains/audio/tts.gd` | `eleven:` provider. Cache-only `synth` (no network); the server is used only by the voice pass. The Kokoro server code becomes a shared `_ServerProcess` for both. Raw PCM 24 kHz like Kokoro (`output_format=pcm_24000`, any plan), trailing silence trimmed. |
| `domains/audio/acting.gd` | (exists) recipes gain `model`, `settings`, `fallback`; emotes gain `tag`. |
| `domains/director/director.gd` | `_clip_for`: eleven line cached → play it; else the alias's fallback. New voice-pass mode (`--voices`, `--buy`) that walks beats and collects requests. |
| `domains/director/prep_check.gd` | bought/missing/fallback per role, $ to buy, unknown emotes, Free plan error. |
| `domains/credits/credits.gd` | ElevenLabs voices: license `ElevenLabs <plan> plan`, `commercial` from the plan; `made_with` lists ElevenLabs. |
| `render.sh` | `--voices`, `--buy`, `--buy-voices`, `--max-usd`, `--retake`. |
| `voices/recipes.json`, `voices/emotes.json` | (exist) committed recipes and emotes (no keys). |

Alignment JSON (per-character times) is saved beside each cached clip for later captions/visemes.

## 7. Where files live

- **Key**: `ELEVENLABS_API_KEY`, else `~/.config/vids1/keys.json` (`chmod 600`):
  `{ "elevenlabs": { "api_key": "…", "plan": "starter", "max_usd_per_run": 2 } }`. Never in the
  repo, never printed, never in logs or the ledger.
- **Cache** (paid audio, keep it): `~/Vids1-media/voices/eleven/<voice_id>/<key>.raw` + `.json`
  (alignment, request, seed), and `ledger.jsonl`, not Godot's user data folder, which is easy to
  wipe. `VIDS_MEDIA_DIR` overrides. Back it up like project media.
- **Public repo** holds only code, aliases and docs. Client voices (clones, client-specific
  designs) go in a private recipe file: `~/Vids1-media/voices/recipes.json` merges over the
  committed one.

## 8. Rules (licensing, consent, safety)

- **Commercial only.** A paid plan is required. `plan: free` in the keys file → the prep check
  errors on any ElevenLabs line (Free plan audio has no commercial rights), matching our rule:
  never use non-commercial audio.
- **Credits** name ElevenLabs and the plan per voice; library voices also record the voice's
  name and owner from the library (some library voices carry their own terms; `search` shows
  them and `say` warns).
- **Clones need consent.** An alias with `source: clone` must have `consent: { who, when, scope }`,
  else the check errors. No cloning a real person without their written yes.
- **No network at render** and **no key in drafts**: a machine without a key renders everything
  with fallbacks.

## 9. Build order

1. **Tool + key**: `tools/eleven_tts.py voices | search | say | usage`, keys file, ledger.
   Done when: we audition 5 library voices for Leo, Lucas and the narrator for < $0.05.
2. **Cache-only provider + aliases + fallback**: `eleven:` in `Tts`, recipe fields, call
   sheet counts, credits. Done when: an episode with eleven aliases and nothing bought renders
   fully on Kokoro fallbacks, and the check says what's missing and what it costs.
3. **Voice pass**: `--voices`, `--buy`, `--buy-voices`, budget guard, seeds, retakes.
   Done when: `cookie` is bought once ($0.01), a second `--buy` costs $0, editing one line re-buys
   one line, and a render with the network off is identical.
4. **Acting**: emote → tag table, mood → settings, `previous_text`/`next_text`, alignment saved.
   Done when: `(whisper)` audibly whispers and a tense scene sounds tense.
5. **Later**: voice design (`design`), speech-to-speech for recorded takes (plan-audio §4),
   word-timed captions and visemes from the alignment, private client alias file in use.

Testing costs nothing by default: `VIDS_ELEVEN_FAKE=1` makes `serve` answer from Kokoro with
fake cost numbers, so the pass, cache, ledger and budget logic are tested offline; one real smoke
test per slice spends a few hundred characters.

## Open questions

- Plan: Starter ($6, commercial) to start? Creator ($22) only if we clone or design a lot.
- Which roles get ElevenLabs first: Leo and Lucas (10 episodes each) and a narrator, the blocky
  samples stay on Kokoro?
- Child voices for Leo/Lucas (library or designed), or keep young-adult voices?
- `eleven_v4` for everything, or `eleven_v4_turbo` ($0.04) for minor roles?
