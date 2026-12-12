#!/usr/bin/env bash
# render.sh - render an episode to MP4 from the command line (same steps as the Studio dock).
#
#   ./render.sh <episode> [style] [--lang <code>] [--stage 2d|3d] [--body mannequin|rigged|blocky]
#               [--tier previs] [--check | --no-check] [--lufs -16|off]
#               [--end-credits card|roll|off] [--credits]
#
#   <episode>  name (cow), file (cow.md) or path (episodes/cow.md)
#   [style]    wide | vertical | square | anaglyph | bw | crt | a universe style id.
#              Explicit styles suffix the output (output/cow_vertical.mp4) so they never
#              overwrite the default render. Without it, the episode's own `style:` applies.
#   --lang     fallback language below the script's own `language:`
#   --stage    render on the flat 2D stage or the 3D stage (default: the episode's `stage:`).
#              A forced stage suffixes the output (output/cookie_3d.mp4).
#   --body     3D only: every actor gets this body (mannequin = procedural, rigged, blocky),
#              whatever their character's `body` says
#              (output gets a _<body> suffix).
#   --tier     previs: a fast draft: half the output size; in 3D also grey sets, no GI/fog/
#              point shadows, and the shot name + timecode burnt in. Output gets a _previs
#              suffix. Default: final.
#   --check    only run the prep check: print the call sheet and every missing name
#              (cast, voices, marks, props, paths, setups, clips, sounds, slides); exit 1 on
#              errors. It also runs before every render and stops it on errors.
#   --no-check render even if the prep check finds errors.
#   --lufs     loudness target for the final mix (EBU R128, two-pass): default -16 (web/social;
#              YouTube plays at -14), or `off` to keep the raw mix.
#   --end-credits  the credits shown after the last line: card (default, 4 s), roll, or off.
#              Overrides the episode's `end_credits:`.
#   --credits  only write the credits and share files (below, without chapters) and print the
#              description; no render.
#
# Output: output/<episode>[_<style>].mp4 (AVI kept only if ffmpeg is missing), with title,
# credits and scene chapters in its metadata, plus beside it:
#   .credits.json (cast, voices, sources, licenses, lineage), .jsonld (schema.org VideoObject),
#   .description.txt (share text: logline, chapters, credits, hashtags).
# Needs a display: Movie Maker can't rasterize under --headless. On a box without one,
# xvfb-run is used when installed.
set -euo pipefail
cd "$(dirname "$0")"

usage() { sed -n '2,36p' "$0" | sed 's/^# \{0,1\}//'; exit "${1:-1}"; }
die() { echo "render.sh: $*" >&2; exit 1; }

episode="" style="" lang="" force_stage="" body="" tier="" check_only="" no_check="" lufs="-16"
end_credits="" credits_only=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage 0 ;;
    --lang) [[ $# -ge 2 ]] || die "--lang needs a value"; lang="$2"; shift 2 ;;
    --stage) [[ $# -ge 2 ]] || die "--stage needs 2d or 3d"; force_stage="$2"; shift 2
             [[ "$force_stage" == 2d || "$force_stage" == 3d ]] || die "--stage must be 2d or 3d" ;;
    --body) [[ $# -ge 2 ]] || die "--body needs a value"; body="$2"; shift 2 ;;
    --tier) [[ $# -ge 2 ]] || die "--tier needs previs or final"; tier="$2"; shift 2
            [[ "$tier" == previs || "$tier" == final ]] || die "--tier must be previs or final"
            [[ "$tier" == final ]] && tier="" ;;
    --check) check_only=1; shift ;;
    --no-check) no_check=1; shift ;;
    --end-credits) [[ $# -ge 2 ]] || die "--end-credits needs card, roll or off"; end_credits="$2"; shift 2
            [[ "$end_credits" =~ ^(card|roll|off)$ ]] || die "--end-credits must be card, roll or off" ;;
    --credits) credits_only=1; shift ;;
    --lufs) [[ $# -ge 2 ]] || die "--lufs needs a number (e.g. -14) or off"; lufs="$2"; shift 2 ;;
    -*) die "unknown option $1" ;;
    *) if [[ -z "$episode" ]]; then episode="$1"; elif [[ -z "$style" ]]; then style="$1"
       else die "too many arguments"; fi; shift ;;
  esac
done
[[ -n "$episode" ]] || usage

# --- resolve the episode file ---
case "$episode" in
  *.md) [[ -f "$episode" ]] || episode="episodes/$(basename "$episode")" ;;
  *)    episode="episodes/$episode.md" ;;
esac
[[ -f "$episode" ]] || die "episode not found: $episode (have: $(ls episodes | sed 's/\.md$//' | tr '\n' ' '))"
name="$(basename "$episode" .md)"
# Godot path: project files as res://, episodes outside the repo (e.g. a private notes folder) as-is
[[ "$episode" == /* ]] && ep_arg="$episode" || ep_arg="res://$episode"

# --- frontmatter: a key from the episode, else from its show pack (`show:`, domains/script/show_pack.gd) ---
front_of() { awk -v k="$2" 'NR==1&&/^---/{f=1;next} f&&/^---/{exit} f&&index($0,k":")==1{sub("^"k":[ \t]*","");gsub(/["\x27]/,"");print;exit}' "$1"; }
pack_md=""
show="$(front_of "$episode" show)"
if [[ -n "$show" ]]; then
  cands=()
  if [[ "$show" == /* ]]; then cands+=("$show")
  else
    cands+=("$(dirname "$episode")/$show")
    IFS=: read -ra roots <<<"${VIDS_PACKS:-}"
    for r in "${roots[@]}"; do [[ -n "$r" ]] && cands+=("$r/$show"); done
  fi
  for d in "${cands[@]}"; do [[ -f "$d/pack.md" ]] && { pack_md="$d/pack.md"; break; }; done
  [[ -n "$pack_md" ]] || echo "render.sh: warning: show pack '$show' not found" >&2
fi
front() { local v; v="$(front_of "$episode" "$1")"; [[ -z "$v" && -n "$pack_md" ]] && v="$(front_of "$pack_md" "$1")"; printf '%s' "$v"; }

# --- resolve the style's resolution (single source: universe .tres, then StyleLibrary.BUILTIN) ---
effective="$style"
if [[ -z "$effective" ]]; then   # frontmatter `style:` (the episode's, else its show pack's)
  effective="$(front style)"
fi
resolution=""
if [[ -n "$effective" ]]; then
  tres="$(ls universes/*/styles/"$effective".tres 2>/dev/null | head -1 || true)"
  if [[ -n "$tres" ]]; then
    resolution="$(sed -nE 's/^resolution = Vector2i\(([0-9]+), *([0-9]+)\).*/\1 \2/p' "$tres")"
  elif grep -q "^\s*\"$effective\":" domains/style/style_library.gd; then
    resolution="$(sed -nE "s/^\s*\"$effective\":\s*\[Vector2i\(([0-9]+), *([0-9]+)\).*/\1 \2/p" domains/style/style_library.gd)"
  else
    builtins="$(sed -nE 's/^\s*"([a-z_]+)":\s*\[Vector2i.*/\1/p' domains/style/style_library.gd | tr '\n' ' ')"
    die "unknown style '$effective' (built-in: $builtins; or universes/<u>/styles/<id>.tres)"
  fi
  [[ "$resolution" == "0 0" ]] && resolution=""   # shader-only style: keep project size
fi

# --- renderer: 3D episodes (`stage: 3d`) need Forward+ for real lighting; 2D keeps Compatibility ---
stage="$(front stage | tr '[:upper:]' '[:lower:]')"
[[ -n "$force_stage" ]] && stage="$force_stage"
renderer=()
[[ "$stage" == "3d" ]] && renderer=(--rendering-method forward_plus)

# --- display ---
runner=()
if [[ -z "${DISPLAY:-}" && -z "${WAYLAND_DISPLAY:-}" ]]; then
  command -v xvfb-run >/dev/null || die "no display: run in a desktop session, or install xvfb (xvfb-run)"
  runner=(xvfb-run -a)
fi
godot_bin="${GODOT_BIN:-godot}"   # the Studio dock passes the editor's own executable
command -v "$godot_bin" >/dev/null || die "godot not on PATH (or set GODOT_BIN)"
# A fresh clone or worktree has no .godot/ import cache: without it, class names don't resolve
# and the episode never finishes (the render runs forever). Import first.
# Data CSVs must be kept as files, not imported as translation tables (data-driven episodes).
while IFS= read -r csv; do
  [[ -f "$csv.import" ]] || printf '[remap]\n\nimporter="keep"\n' > "$csv.import"
done < <(find . -path ./.godot -prune -o \( -name '*.csv' -o -name '*.tsv' \) -print)
# Same when a script was added or changed since the last import (a new class_name isn't known
# until the class cache is rebuilt).
cache=.godot/global_script_class_cache.cfg
if [[ ! -f $cache ]] || [[ -n "$(find . -name '*.gd' -newer "$cache" -not -path './.godot/*' -print -quit)" ]] \
   || [[ -n "$(find . -path '*/fetched/*' -newer "$cache" -not -name '*.import' -print -quit)" ]]; then
  echo "render.sh: importing the project (new or changed scripts or fetched assets)…"
  "$godot_bin" --headless --path . --import >/dev/null 2>&1 || true
fi

# --- override.cfg: Movie Maker bakes the viewport size at launch ---
[[ -e override.cfg ]] && die "override.cfg already exists (a render in progress, or a leftover?); remove it first"
cleanup() { rm -f override.cfg; }
trap cleanup EXIT
if [[ -n "$tier" ]]; then   # previs: half the output size (drawing and encoding both get cheaper)
  read -r w h <<<"${resolution:-1280 720}"
  resolution="$((w / 2)) $((h / 2))"
fi
if [[ -n "$resolution" ]]; then
  read -r w h <<<"$resolution"
  printf '[display]\n\nwindow/size/viewport_width=%s\nwindow/size/viewport_height=%s\n' "$w" "$h" > override.cfg
fi

out="output/$name${force_stage:+_$force_stage}${style:+_$style}${body:+_$body}${tier:+_$tier}"

# --- credits only: write the share files and print the description ---
if [[ -n "$credits_only" ]]; then
  mkdir -p output
  credit_args=(--credits --episode "$ep_arg" --meta-out "$PWD/$out")
  [[ -n "$lang" ]] && credit_args+=(--language "$lang")
  [[ -n "$force_stage" ]] && credit_args+=(--stage "$force_stage")
  "$godot_bin" --headless --path . res://scenes/main.tscn -- "${credit_args[@]}" 2>&1 \
    | grep -vE "^(Godot Engine|\[Director\]|\[Log\]|$)" || true
  echo "render.sh: wrote $out.credits.json, $out.jsonld, $out.description.txt"
  exit 0
fi

# --- prep check (script supervisor): fail in a second, not halfway through a render ---
check_args=(--check --episode "$ep_arg")
[[ -n "$end_credits" ]] && check_args+=(--end-credits "$end_credits")
[[ -n "$lang" ]] && check_args+=(--language "$lang")
[[ -n "$force_stage" ]] && check_args+=(--stage "$force_stage")
set +e
check_out=$("$godot_bin" --headless --path . res://scenes/main.tscn -- "${check_args[@]}" 2>&1)
check_code=$?
set -e
grep -E "^(── Call sheet|Title:|Data:|Cast:|Acting:|Marks|Setups:|Shots called|Lines:|Credits:|WARN  |ERROR |Prep check:)|SCRIPT ERROR" <<<"$check_out" || true
grep -q "^Prep check:" <<<"$check_out" || { echo "render.sh: the prep check did not finish (see above)"; check_code=1; }
if [[ -n "$check_only" ]]; then exit "$check_code"; fi
if [[ $check_code -ne 0 && -z "$no_check" ]]; then
  die "prep check failed; fix the errors above, or pass --no-check to render anyway"
fi

# --- render ---
mkdir -p output
user_args=(--render --episode "$ep_arg" --meta-out "$PWD/$out")
[[ -n "$end_credits" ]] && user_args+=(--end-credits "$end_credits")
[[ -n "$style" ]] && user_args+=(--style "$style")
[[ -n "$lang" ]] && user_args+=(--language "$lang")
[[ -n "$force_stage" ]] && user_args+=(--stage "$force_stage")
[[ -n "$body" ]] && user_args+=(--body "$body")
[[ -n "$tier" ]] && user_args+=(--tier "$tier")
echo "render.sh: $episode → $out.mp4 (style: ${effective:-default}${resolution:+, ${resolution/ /×}}${renderer:+, stage 3d}${tier:+, previs})"
rm -f "$out.avi" "$out.ffmeta"
"${runner[@]}" "$godot_bin" --path . "${renderer[@]}" --fixed-fps 30 --write-movie "$out.avi" res://scenes/main.tscn \
  -- "${user_args[@]}" 2>&1 | grep -E "Director|Stage3D|Editor|Done recording|frames at|ERROR|WARNING" || true
[[ -s "$out.avi" ]] || die "render produced no video ($out.avi missing or empty)"

# --- transcode ---
if command -v ffmpeg >/dev/null; then
  # Loudness: two-pass EBU R128 to $lufs LUFS (true peak -1.5 dB), linear, so every video
  # plays at the same level whatever voices and music it has (web/social ~ -16; --lufs off).
  af=()
  if [[ "$lufs" != off ]]; then
    m=$(ffmpeg -hide_banner -nostats -i "$out.avi" -map 0:a -af "loudnorm=I=$lufs:TP=-1.5:LRA=11:print_format=json" -f null - 2>&1 \
        | sed -n '/^{/,/^}/p')
    val() { sed -nE "s/.*\"$1\" : \"([^\"]+)\".*/\1/p" <<<"$m"; }
    if [[ -n "$(val input_i)" && "$(val input_i)" != "-inf" ]]; then
      af=(-af "loudnorm=I=$lufs:TP=-1.5:LRA=11:measured_I=$(val input_i):measured_TP=$(val input_tp):measured_LRA=$(val input_lra):measured_thresh=$(val input_thresh):offset=$(val target_offset):linear=true" -ar 48000)
    fi
  fi
  # Title, credits and scene chapters (written by the Director) go into the MP4's metadata.
  meta=()
  [[ -s "$out.ffmeta" ]] && meta=(-i "$out.ffmeta" -map 0 -map_metadata 1 -map_chapters 1)
  ffmpeg -loglevel error -y -i "$out.avi" "${meta[@]}" -c:v libx264 -pix_fmt yuv420p "${af[@]}" -c:a aac -b:a 160k -movflags +faststart "$out.mp4"
  rm -f "$out.avi" "$out.ffmeta"
  echo "render.sh: done → $out.mp4"
else
  echo "render.sh: ffmpeg not on PATH; kept $out.avi (MJPEG, plays poorly in browsers)"
fi
