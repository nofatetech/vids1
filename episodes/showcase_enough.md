---
# SHOWCASE: "Enough", a short film after Tolstoy's "How Much Land Does a Man Need?" (1886, public
# domain; the last caption quotes the Maude translation, 1906, public domain).
# Story bible, beat sheet and FUTURE list: docs/story-enough.md.
# Almost wordless on purpose: the sun is the clock, lit land is the goal, silence is the climax.
# Renders today on map_diorama with placeholder cues; "# FUTURE" lines are the target.
# Cast: block characters (body: blocky): farmer (core sample), anna, stranger.
episode: "showcase-enough"
title: "Enough"
language: en
stage: 3d
set: map_diorama
style: toy
captions: roles
cast: { pahom: farmer, anna: anna, stranger: stranger }
voices: { pahom: en_US-joe-medium, anna: en_US-ljspeech-high, stranger: en_US-norman-medium }
voice_speed: 1.15
---

## Scene: cold open {mood: calm, grade: noir}
# Beat 0. A plain 1x2 patch of earth and a shovel, from above. We don't know what it is yet.
# FUTURE [viz: plot] [viz: sun set]
[place: pahom at backstage, anna at backstage, stranger at backstage]
[camera: manual]
[shot: setup top_down]
[ambience: calm start]
[wait: 4.0]
[viz: caption Enough]
[wait: 3.0]
[viz: caption clear]

## Scene: the farm {mood: calm, grade: warm}
# Beat 1. Dawn. Close and low: this is a happy man. No music yet.
# FUTURE [viz: sun dawn] [viz: fence 6] marks: farm_door, farm_table, fence_post
[place: pahom at front, anna at front]
[shot: setup macro_store]
[sfx: ding]
anna: (happy) Two plates. Fresh bread. We have enough, you know.
[wait: 1.0]
# Beat 2. The boast, and dramatic irony: the stranger hears it. Pahom doesn't see him.
# FUTURE [look: pahom at fence_post] [place: stranger at fence_post] [shot: over pahom toward the fence]
pahom: (smug) Enough? With enough land, I wouldn't fear the Devil himself.
[place: stranger at truck_stop]
[shot: setup store_wide]
[wait: 2.0]
stranger: (whisper) Is that so.

## Scene: more {mood: happy, grade: warm}
# Beats 3–4. The first sale, then the rule of three. Each time: bigger plot, higher camera,
# Anna smaller in frame. Music enters here.
# FUTURE [viz: fence 14] → [viz: fence 40] → [viz: fence 120]; claim light grows each time
[music: happy start]
stranger: The field next door is for sale. A fair price.
[viz: ring n 1 radius 25 dur 2]
[sfx: thud]
pahom: (happy) Done.
[shot: setup aerial_low]
stranger: There's better land further on.
[viz: ring n 1 radius 95 dur 3]
[sfx: thud]
pahom: Done.
[shot: setup aerial_high]
# FUTURE Anna sets one plate, not two. [cutaway: anna at farm_table]
[sfx: ding]
anna: (sad) He'll be back late again.
stranger: There's better land further on.
[viz: ring n 1 radius 230 dur 3]
pahom: (excited) How much?

## Scene: the offer {mood: tense, grade: neutral}
# Beat 5. A hilltop at dawn. The stranger sets his hat on the ground: the start, and the finish.
# FUTURE [viz: sun dawn] [place: hat at hilltop] marks: hilltop
[music: stop]
[shot: setup store_wide]
[wait: 1.5]
stranger: One price. Everything you walk around before sunset is yours.
stranger: Start at my hat. Be back here by sundown. If you're not, you lose it all.
pahom: Everything?
stranger: Everything.
[wait: 1.0]

## Scene: the walk {mood: tense, grade: warm}
# Beat 6. The land lights behind his steps. The sun climbs, peaks, starts down. Every extension
# is his choice.
# FUTURE [walk: pahom along walk_loop] [viz: claim follow pahom] [viz: sun noon dur 20] [camera: follow pahom]
[music: tense start]
[viz: fly top_down aerial_high dur 14]
[viz: stores light dur 14]
[camera: setup fly]
[wait: 3.0]
pahom: (happy) Just to that lake.
[wait: 3.0]
pahom: That hill too. Good grass on that hill.
[wait: 3.0]
pahom: (excited) And the valley. I'd be a fool to leave the valley.
[wait: 2.0]

## Scene: the turn {mood: tense, grade: noir}
# Beat 7. He looks back. The pull-out shows how far he went. The sun touches the hills.
# FUTURE [viz: sun dusk dur 8] [look: pahom at hat] [camera: pull-out 40]
[shot: setup map_wide]
[viz: ghost radius 360]
[wait: 2.0]
pahom: (worried) Where's the hat?
[wait: 1.5]
pahom: (scared) No. No, no, no.

## Scene: the run {mood: tense, grade: noir}
# Beat 8. Cross-cut sun / hat / him, faster each time. The music cuts out for the last steps:
# breath, footsteps, silence, one thud.
# FUTURE [run: pahom to hilltop] [cutaway: sun] [cutaway: hat] [sfx: breath] [sfx: steps]
[shot: setup aerial_low]
[sfx: whoosh]
[wait: 1.2]
[shot: setup store_wide]
[sfx: whoosh]
[wait: 1.0]
[shot: setup aerial_low]
[sfx: whoosh]
[wait: 0.8]
[music: stop]
[ambience: stop]
[shot: setup store_wide]
[wait: 2.0]
[sfx: thud]
[wait: 2.5]
stranger: (calm) Well run. All of it is yours.
[wait: 2.0]

## Scene: enough {mood: calm, grade: noir}
# Beat 9. Anna digs. The slowest shot in the film: top-down, the 1x2 patch from the cold open,
# alone inside all that glowing land. Tolstoy's last line, then the title.
# FUTURE [place: anna at plot] [anim: anna fix] [viz: plot] [viz: sun set] [camera: pull-out 120]
[place: anna at front]
[shot: setup macro_store]
[ambience: calm start]
[wait: 3.0]
[viz: fly macro_store top_down dur 10]
[camera: setup fly]
[wait: 4.0]
[viz: caption Six feet from his head to his heels was all he needed.]
[wait: 6.0]
[viz: caption Enough.]
[wait: 3.0]
