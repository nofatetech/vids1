# Voices: options, catalog and cast

Everything about who speaks how: the voice engines Vids1 has or plans, every voice you can
pick today, and which character uses which. Updated 2026-12-09.

Rule: use only voices that are fine for commercial use. Non-commercial ones stay listed
(marked ❌) so it's clear which is which; don't cast them.

- Plan for audio sources (takes, ElevenLabs, own sounds): [`plan-audio.md`](plan-audio.md) (M13)
- Code: `domains/audio/tts.gd` (engines), `domains/director/director.gd` `_clip_for` (choice),
  `domains/credits/credits.gd` (licenses)

## 1. How a line gets its voice

For each spoken line, most specific first:

0. The line's own `{voice: …}` override (§8).
1. The episode's `voices:` frontmatter, by role alias, then by cast id:
   `voices: { narrator: kokoro:bm_george, picker: en_US-norman-medium }`
2. The character's `voices` for the line's language (`CharacterData.voices`, e.g.
   `{ "en": "kokoro:am_puck", "es": "kokoro:em_alex" }`). The language comes from `@lang` on
   the line, then the character's `language`, the episode's `language:`, `--lang`, then `en`.
3. A placeholder tone (pitch from `voice_pitch`) if none resolves or the voice isn't installed.

The voice name says the engine: `kokoro:<voice>` is Kokoro, a bare name is a Piper model,
`@name` is a **voice recipe** from `voices/recipes.json` (a base voice plus blend, pitch, effects:
§8). `eleven:<voice_id>` is reserved for ElevenLabs (planned).

Delivery: the scene's **mood** sets pace (Kokoro speed, Piper `length_scale`) and, for Piper,
expressiveness (`noise_scale`). The episode's `voice_speed:` scales pace on top. Then **local
acting** (§8): the recipe, the line's `(emote)` and its `{overrides}` set speed, pitch, gain,
expressiveness and effects.

`./render.sh <episode> --check` prints the call sheet: each role's voice, and a warning with the
fix when an engine or voice is missing. Credits (`output/<episode>.credits.json`) list every
voice's license and flag non-commercial ones.

## 2. Engines

| Engine | Status | Quality | Cost | Offline | Emotion | License | Setup |
|---|---|---|---|---|---|---|---|
| **Kokoro-82M** | ✅ built | natural, best local so far | free | yes | no (speed, blends, effects: §6) | Apache-2.0 (commercial OK) | `tools/kokoro_tts.py install` |
| **Piper** | ✅ built | robotic but clear, tiny, fast | free | yes | pace + noise | per voice (§4) | binary in `~/Apps/piper/`, `tools/piper_voice.py <voice>` |
| **ElevenLabs** | ⬜ planned (M13 step 2, [`plan-elevenlabs.md`](plan-elevenlabs.md)) | most realistic, many voices | paid per character | cache only (fetch before render) | yes (audio tags from `(emote)`) | paid plan for commercial use | `ELEVENLABS_API_KEY` |
| **Recorded takes** | ⬜ planned (M13 step 3) | real people | free | yes | the actor's | yours (consent for others) | `tools/takes.py` (planned) |
| Speech-to-speech, designed and cloned voices | ⬜ planned (M13 step 5) | real performance, character voice | ElevenLabs | cache | yes | consent required for clones | — |

Other local open-weight engines worth trying behind the same prefix scheme (not built):
**Chatterbox** (MIT; emotion control, voice cloning; needs a GPU), **F5-TTS** / **XTTS-v2**
(cloning; check licenses: XTTS is non-commercial). Kokoro stays the default because it's small,
Apache-2.0 and fast.

### Kokoro: how it runs

- Installed in `~/Apps/kokoro/` (venv + `kokoro-v1.0.onnx` + `voices-v1.0.bin`, checksummed;
  `VIDS_KOKORO_DIR` overrides). Uses the NVIDIA GPU when there is one, else the CPU.
- A render starts `tools/kokoro_tts.py serve` on its first uncached line: ~10 s to load once,
  then ~0.5 s per line on an RTX 3060 (CPU: several seconds per line).
- Every line is cached in Godot's user data (`tts_cache/kokoro_<voice>_<hash>.raw`), keyed by
  voice + pace + text: re-renders and unchanged lines cost nothing.
- Audition: `tools/kokoro_tts.py say bm_george "Hello there." -o /tmp/george.wav`, or
  `tools/kokoro_tts.py sample` for one file per voice. List voices: `tools/kokoro_tts.py --list`.

## 3. Kokoro voice catalog

41 voices are usable (Japanese and Chinese voices exist but need extra packages, not set up).
The first letter is the language, the second the gender (f/m). **Grade** is upstream's overall
quality grade ([hexgrad/Kokoro-82M VOICES.md](https://huggingface.co/hexgrad/Kokoro-82M/blob/main/VOICES.md)):
prefer A to C+; D voices are fine for minor roles. Spanish and Portuguese voices have no upstream grade.

### English, US (`a`)

| Voice | Gender | Grade | Notes |
|---|---|---|---|
| `af_heart` | F | **A** | best overall; warm narrator/lead |
| `af_bella` | F | **A-** | expressive, bright |
| `af_nicole` | F | B- | soft, close-mic (ASMR-like) |
| `af_aoede` | F | C+ | |
| `af_kore` | F | C+ | |
| `af_sarah` | F | C+ | |
| `af_alloy` | F | C | |
| `af_nova` | F | C | |
| `af_sky` | F | C- | younger-sounding |
| `af_jessica` | F | D | |
| `af_river` | F | D | |
| `am_fenrir` | M | C+ | deep, strong |
| `am_michael` | M | C+ | neutral adult, good narrator |
| `am_puck` | M | C+ | playful, lively (good for kids' characters) |
| `am_echo` | M | D | |
| `am_eric` | M | D | |
| `am_liam` | M | D | |
| `am_onyx` | M | D | low, dark |
| `am_santa` | M | D- | jolly old man |
| `am_adam` | M | F+ | avoid |

### English, British (`b`)

| Voice | Gender | Grade | Notes |
|---|---|---|---|
| `bf_emma` | F | B- | best British |
| `bf_isabella` | F | C | |
| `bf_alice` | F | D | |
| `bf_lily` | F | D | |
| `bm_fable` | M | C | storyteller |
| `bm_george` | M | C | older, calm (sage/narrator) |
| `bm_lewis` | M | D+ | |
| `bm_daniel` | M | D | |

### Other languages

| Language | Voices |
|---|---|
| Spanish (`e`) | `ef_dora` (F), `em_alex` (M), `em_santa` (M, jolly) |
| French (`f`) | `ff_siwis` (F, B-) |
| Italian (`i`) | `if_sara` (F, C), `im_nicola` (M, C) |
| Portuguese, Brazil (`p`) | `pf_dora` (F), `pm_alex` (M), `pm_santa` (M) |
| Hindi (`h`) | `hf_alpha`, `hf_beta` (F, C), `hm_omega`, `hm_psi` (M, C) |

No child voices: for kids, use the youngest-sounding adults (`am_puck`, `af_sky`) or wait for
recorded takes / ElevenLabs. Spanish has only three voices; Piper's Spanish voices (§4) add variety.

## 4. Piper voices

Installed here (`~/Apps/piper/voices/`), with the training data's license (from each voice's
MODEL_CARD, saved by `tools/piper_voice.py`):

| Voice | Language | Gender | License | Commercial |
|---|---|---|---|---|
| `en_US-ljspeech-high` | en-US | F | public domain | ✅ |
| `en_US-joe-medium` | en-US | M | CC0 | ✅ |
| `en_US-norman-medium` | en-US | M | public domain | ✅ |
| `en_GB-alan-medium` | en-GB | M | Mycroft mimic3 ("see URL") | ⚠️ check |
| `en_US-ryan-high` | en-US | M | CC BY-NC-SA 4.0 | ❌ |
| `en_US-hfc_male-medium` | en-US | M | CC BY-NC-SA 4.0 | ❌ |
| `es_MX-claude-high` | es-MX | M | Apache-2.0 | ✅ |
| `es_AR-daniela-high` | es-AR | F | CC BY-SA 4.0 | ✅ (attribution, share-alike) |

More at [rhasspy/piper-voices](https://huggingface.co/rhasspy/piper-voices); install one with
`tools/piper_voice.py <name>`. Other commercially safe picks: `en_US-john-medium` (public
domain), `en_GB-alba-medium` (CC BY 4.0). Avoid `lessac` (research only) for client work.

## 5. Characters and their voices

Characters live in `universes/<universe>/characters/`. Rule: **every voice a character or episode
uses is fine for commercial use.** Non-commercial voices (§4) stay installed and listed so you
know which is which, but nothing in the repo uses them; the credits flag one if it creeps in.

| Character | Universe | Who | Voices | License | Episodes |
|---|---|---|---|---|---|
| `leo` | leo_lucas | Leo, co-lead (kid) | en `@kid_boy` (`am_puck`), es `@kid_boy_es` (`em_alex`) | Apache-2.0 | 10 (cookie, cow, taco_debate, promo_vids1, order_journey, …) |
| `lucas` | leo_lucas | Lucas, co-lead (kid) | en `@kid_boy_uk` (`bm_fable`), es `@kid_boy_es_mx` (`es_MX-claude-high`, Piper) | Apache-2.0 | 10 (same as Leo) |
| `sage` | public_domain | calm, data-driven | en `kokoro:bm_george` | Apache-2.0 | order_journey, pd_demo |
| `user_1` | public_domain | studio anchor (detective look) | en `@detective` (`bm_daniel` + `bm_george`), es `kokoro:em_alex` | Apache-2.0 | desk_demo |
| `glyph` | public_domain | image-cutout sample | en `kokoro:bm_lewis` | Apache-2.0 | pd_demo |
| `farmer` | public_domain | wants more land (blocky) | en `kokoro:am_michael` | Apache-2.0 | blocky_demo |
| `devil` | public_domain | smiling, generous offers (blocky) | en `kokoro:am_onyx` | Apache-2.0 | blocky_demo |
| `kid` | public_domain | curious, red cap (blocky) | en `kokoro:af_sky` | Apache-2.0 | blocky_demo |

Lucas speaks Spanish with Piper's `es_MX-claude-high` because Kokoro has one young male Spanish
voice (`em_alex`), and Leo has it. Both are kids since 2026-12-09: adult voices pitched up with
the formant shifted (recipes in `voices/recipes.json`). Switched from Piper on 2026-12-09; before that Leo and Sage
used `en_US-ryan-high` (non-commercial).

Episode overrides: `order_journey` casts `narrator: sage`, `dispatcher: leo`, `picker: lucas`
and sets `voices: { narrator: kokoro:af_heart, dispatcher: kokoro:am_michael, picker:
kokoro:am_eric }`.

## 6. What we can control (knobs)

Tested 2026-12-09 (samples were made in `~/Downloads/vids1-voices/knobs/`, not in the repo).
"Used" says whether Vids1 sets it today.

### Kokoro

| Knob | Range | What it does | Used |
|---|---|---|---|
| `speed` | 0.5–2.0 | pace (0.8 = +20 % length, 1.3 = −24 %); pitch stays | ✅ mood pace × `voice_speed:` |
| voice | 41 voices | timbre, accent, gender | ✅ |
| **voice blend** | any mix | the voice is a style vector: `0.7·am_puck + 0.3·bm_george` is a new, stable in-between voice (new characters without new models) | ✅ recipe `blend` |
| style gain | ~0.7–1.6 | push a voice away from an average voice: >1 more of its character, <1 flatter. Experimental, artifacts past ~1.6 | ✅ recipe/emote `style_gain` |
| punctuation | text | `!`, `?`, `…`, `—`, commas change rhythm and some intonation; `…` and `—` add pauses. Questions barely rise. | ✅ (whatever the script says) |
| phonemes | IPA text | exact pronunciation and stress (names, brands, Spanish words in English lines) | ❌ (respellings instead: §8) |
| language | per voice | `en-us`, `en-gb`, `es`, `fr-fr`, `it`, `pt-br`, `hi` phonemizer | ✅ from the voice's letter |

No emotion, pitch or whisper control in the model: Kokoro reads "neutral-expressive"; local acting (§8) adds them around it. Same input → same audio
(we cache anyway).

### Piper

| Knob | Range | What it does | Used |
|---|---|---|---|
| `length_scale` | ~0.5–2 | pace (>1 slower) | ✅ mood pace × `voice_speed:` |
| `noise_scale` | 0–1 (0.667) | expressiveness / variation in tone; low = flat, high = lively, unstable | ✅ mood × `style_gain` |
| `noise_w` | 0–1 (0.8) | rhythm variation between sounds | ❌ |
| `sentence_silence` | seconds | pause between sentences | ✅ fixed 0.05 s |
| speaker | multi-speaker models | e.g. `en_US-libritts-high` has hundreds of speakers in one model (check each license) | ❌ |

### Any engine: after synthesis (ffmpeg, all installed here; built as `fx`, §8)

| Effect | How | Good for |
|---|---|---|
| pitch shift, keep speed | `rubberband=pitch=1.35:formant=shifted` | **kid voices** from adult voices; deeper villains (`pitch=0.8`) |
| speed, keep pitch | `atempo` / `rubberband=tempo=` | fine pacing beyond the engine's |
| phone / radio | `highpass=300,lowpass=3400` | calls, walkie-talkies, dispatch |
| whisper-ish | phase-randomized spectrum (`afftfilt`), quieter, high-passed | `(whisper)` until ElevenLabs |
| echo / room | `aecho`, convolution reverb | caves, halls, thoughts, narrator voice-of-god |
| gain | `volume` | `(shout)` louder, `(mutter)` quieter (the final mix is loudness-normalized as a whole) |
| robot / tremble | `vibrato`, `tremolo` | robots, scared, cold |

Lip flap and timing follow the processed clip, so effects need no other change.

Next for local emotion: **Chatterbox** (MIT, local, GPU) has a real emotion-intensity control;
worth a test before paying for every emotional line.

## 7. Casting a voice

1. Listen: `tools/kokoro_tts.py say <voice> "<a line from the script>"`, or every voice at once:
   `tools/kokoro_tts.py sample -o /tmp/sampler --langs ab "I'm {name}, and that's my cookie."`
   (one wav per voice; `--langs` takes language letters, default `abe`).
2. Try it in one episode first, without touching the character:
   `voices: { leo: kokoro:am_puck }` in the episode frontmatter, then
   `./render.sh <episode> --tier previs`.
3. Keep it: set the character's `voices` (`{ "en": "kokoro:am_puck" }`) in its `.tres`/`.tscn`.
   For a voice with pitch, blend or effects, add a recipe (§8) and use `{ "en": "@kid_boy" }`.
4. Check: `./render.sh <episode> --check` shows the voice per role; the credits flag any
   non-commercial voice before client work.

## 8. Local acting: recipes, emotes, overrides, pronunciation

Built 2026-12-09. Everything is data in `voices/` (no code to tune it); code in
`domains/audio/acting.gd` (resolves) and `domains/audio/voice_fx.gd` (ffmpeg). Works on Kokoro and
Piper; ElevenLabs will reuse the same files ([`plan-elevenlabs.md`](plan-elevenlabs.md)).

A line's sound = **recipe** (who) × **emote** (how) × **overrides** (this line), on top of the
scene mood: speeds and pitches multiply, gains add, effects add up.

### Recipes (`voices/recipes.json`, used as `@name`)

| Field | Example | Meaning |
|---|---|---|
| `voice` | `"kokoro:am_puck"` | base voice (required) |
| `blend` | `{ "bm_george": 0.3 }` | Kokoro only: mix in other voices (base keeps 1 − the rest) |
| `style_gain` | `1.2` | more (>1) or less (<1) of the voice's character; Piper: expressiveness |
| `speed` | `1.05` | pace on top of mood (Kokoro clamps the total to 0.5–2.0) |
| `pitch` | `1.3` | 1 = unchanged; speed is kept |
| `formant` | `"shifted"` | `preserved` (default: same person, higher/lower) or `shifted` (a smaller/bigger person: kids, giants) |
| `gain_db` | `-3` | louder/quieter (a limiter stops clipping) |
| `fx` | `["radio"]` | effects, in order (below) |

Ready-made: `kid_boy`, `kid_boy_uk`, `kid_boy_es`, `kid_boy_es_mx`, `kid_girl`, `old_man`, `old_woman`, `giant`, `villain`, `narrator_warm`,
`narrator_deep`, `dispatcher` (radio), `on_the_phone`, `robot`. Use one for a character
(`voices = { "en": "@kid_boy" }`), an episode role (`voices: { narrator: "@narrator_warm" }`; quote
it in the frontmatter) or one line (`{voice: @robot}`). Credits use the base voice's license.

### Emotes (`voices/emotes.json`)

`leo: (whisper) Prove it.` The emote picks a preset by name or alias (English and Spanish):

| Emote | Aliases (some) | Does |
|---|---|---|
| whisper | susurrando, en voz baja | slower, −7 dB, whisper filter |
| mutter | murmurando | −6 dB, muffled |
| shout | yelling, gritando | faster, higher, +4 dB, more character, ends with `!` |
| angry | furious, enojado | faster, lower, +2 dB, more character, `!` |
| annoyed | molesto | a bit slower and lower |
| excited | happy, animado, feliz | faster, higher, more character |
| surprised | shocked, sorprendido | faster, higher, `!` |
| impressed, curious, proud, sarcastic | | small pace/pitch/character changes |
| laughing | riéndose | faster, higher, light tremble |
| sad | crying, triste | slower, lower, quieter, flatter |
| scared | nervous, asustado | faster, tremble |
| tired | cansado | much slower, lower, quieter |
| calm, thinking | tranquilo, pensando | slower, flatter |
| robotic, on the phone, on the radio, echo | | the effect only |

`end` swaps the line's final punctuation for the speech only (captions keep the script).
Gestures (`(wave)`, `(nods)`, `(saluda)`… the `_gestures` list) don't change the voice. Any other
emote is spoken neutral and the prep check lists it: add it to the file if it's a voice.

### Per-line overrides

Anywhere on a dialogue line, removed from captions:

```
lucas: (on the phone) Mom? Leo is crying again. {speed: 1.1}
leo: Wait, there's another jar! {voice: @kid_boy, pitch: 1.05}
lucas: Bye now. {fx: echo+tremble_light, gain: -2}
```

Keys: `speed`, `pitch` (multiply), `gain` (dB, adds), `style` (style gain), `fx` (`a+b`),
`voice` (any voice or recipe), `end` (punctuation). Unknown keys and effects show in the prep
check.

### Effects (`fx`)

`phone`, `radio`, `whisper`, `muffled`, `echo`, `hall`, `robot`, `tremble`, `tremble_light`
(ffmpeg filter chains in `domains/audio/voice_fx.gd`; add one there). Pitch uses ffmpeg's
`rubberband`. Without ffmpeg, lines play dry and the check warns.

### Pronunciation (`voices/pronounce.json`)

Word → how to say it, whole words, case-insensitive: `"Vids1": "Vids one"`. Under `all` for
every language or a language code (`en`, `es`). Captions keep the script's spelling.

### Caching

Each step is cached: the voice clip (by voice, blend, style, pace, text) and the processed clip
(by clip + effect chain). Re-renders are instant; changing one line's emote redoes that line.
