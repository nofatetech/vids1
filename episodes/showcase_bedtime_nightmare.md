---
# SHOWCASE: a family sitcom told as a retro first-person shooter. Original world and characters:
# a blocky, generated house in our own pixel style. No copied game assets, maps or names.
# The camera is the player (a parent). Health = patience, ammo = coffee, and the item in hand
# changes per level. Kids are billboard sprites or Kenney Blocky Characters (CC0, rigged).
# Renders today in 2D; the FUTURE lines are the target.
# FUTURE stage: 3d, set: house_generated (rooms: kitchen, hall, kids_room, bathroom), style: retro_fps
# FUTURE camera: [camera: pov player] (core hook to request), walks via [walk:]/[run:] to marks; HUD: patience, coffee, item, face portrait
# Scales: every relatable situation is a level: Monday Commute, The Meeting, Payday Groceries,
# Band Soundcheck. Same house generator, same HUD, new data.
episode: "showcase-bedtime-nightmare"
title: "Bedtime: Nightmare Difficulty"
language: en
cast: { player: sage, kid1: leo, kid2: lucas }
---

## Scene: level 1, the kitchen — 8 pm {mood: manic, grade: flash}
# FUTURE [hud: level "BEDTIME" difficulty "NIGHTMARE" patience 100 coffee 1 item spatula]
[music: tense start]
player: (tired) Level one. Dinner's done. Objective: two kids, asleep, by nine.
[sfx: pop]
player: Patience at one hundred. One coffee left. Let's go.
# FUTURE [walk: player to hall]  needs core hook [camera: pov player] (first-person on an actor, head-bob)

## Scene: level 2, the bathroom {mood: manic}
# FUTURE [hud: item toothbrush]
kid1: (excited) I already brushed!
player: The toothbrush is dry.
kid1: (whisper) I brushed with my mind.
[sfx: thud]
# FUTURE [hud: patience -15] red flash on the screen edge
player: Patience, eighty-five.

## Scene: level 3, the kids' room {mood: tense, grade: noir}
# FUTURE [hud: item bedtime_book] [camera: shake 0.5] lights go to night mode
kid2: One more story.
player: One.
kid2: (happy) One more one more story.
player: That's two stories.
kid2: That's one story, twice.
[sfx: thud]
# FUTURE [hud: patience -20]
player: (annoyed) Patience, sixty-five. Drinking the coffee.
[sfx: ding]
# FUTURE [hud: coffee 0 patience +30] the cup in hand empties

## Scene: boss fight, the glass of water {mood: spooky}
# FUTURE [shot: close on kid1] the boss intro card: "THE THIRSTY ONE"
[music: tense start]
kid1: (whisper) I'm thirsty.
player: There's water right there.
kid1: Not that water. Kitchen water.
[sfx: whoosh]
# FUTURE [run: player to kitchen] [wait: arrive player] [run: player to kids_bed]
player: (tired) Kitchen water. Delivered.
kid1: (happy) Thank you. Goodnight.

## Scene: level complete {mood: calm, grade: warm}
[music: stop]
# FUTURE [hud: "LEVEL COMPLETE" time 9:47 pm stories 3 waters 1]
player: Nine forty-seven. Both asleep. Patience, twelve.
[wait: 0.8]
kid2: (whisper) Are you still awake?
[sfx: thud]
player: (tired) New game plus.
