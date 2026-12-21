---
episode: "backlot-facility-demo"
title: "Backlot Demo — facility and a memory"
language: en
stage: 3d
set: backlot_night
cast: { worker: kid, guard: farmer, boss: devil, voice: user_1 }
voiceover: voice
voices: { worker: en_US-norman-medium, guard: en_US-joe-medium, boss: en_US-norman-medium, voice: en_US-ljspeech-high }
---

## INT. OFFICE — THREE WEEKS AGO {mood: calm}
[place: boss at office_chair, worker at office_right, guard at offstage]
[grade: bw]
boss: You do excellent work. Maybe more than the job needed.
worker: We just do what the contract says.
boss: So many people depend on things working.
[grade: neutral]

## EXT. FACILITY GATE — NIGHT {mood: tense}
[place: worker at gate, guard at booth, boss at offstage]
[feed: booth_monitor text "SHIFT" "B-4"]
[shot: setup gate_wide]
[wait: 1.0]
guard: Late shift?
worker: Always.
guard: (whisper) Cameras reset in ninety seconds. Walk.

## INT. SERVER ROOM — NIGHT {mood: spooky}
[place: worker at server_door, guard at offstage]
[feed: server_screen text "WARD 4 · LIFE SUPPORT" "network: primary"]
[shot: setup corridor]
[walk: worker to server]
[wait: arrive worker]
voice: (on the phone) Talk to me.
worker: (scared) They have the hospital on the same rack. [shot: setup server_screen]
[grade: bw]
boss: (echo) So many people depend on things working. [shot: setup server_screen]
[grade: neutral]
worker: Planting. [shot: insert drive]
[wait: 1.0]
