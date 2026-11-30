---
# SHOWCASE: a night car chase in a small Kenney city (set city_night, look toy).
# Minimal on purpose: two cars on the core movers, car-mount / follow / track shots, two set
# setups, music and a few sound effects (no engine sounds). The chase is a comedy: the car
# chasing the delivery van is bringing the box the driver forgot.
episode: "showcase-last-delivery"
title: "The Last Delivery"
language: en
stage: 3d
set: city_night
style: toy
captions: roles
cast: { driver: lucas, dispatcher: dispatch, stranger: leo }
voices: { dispatcher: en_US-norman-medium, driver: en_US-joe-medium, stranger: en_US-ljspeech-high }
---

## EXT. CITY — NIGHT {mood: tense}

> 11:52 pm. A delivery van idles on Main Street. The toy store closes at midnight.

[place: driver at voice, dispatcher at voice2, stranger at voice3, van at van_start, rival at rival_start]
[camera: manual]
[shot: setup skyline]
[music: tense start]
dispatcher: Unit seven, it's eleven fifty-two. The toy store closes at midnight.
[move: van along chase_van 16]
[move: rival along chase_rival 18]
[camera: follow van]
driver: Copy that. Eight minutes, eight blocks. Easy.
[shot: setup main_st]
[sfx: whoosh]
driver: (worried) Uh. Why is a red car following me?
[sfx: whoosh]
[camera: follow rival]
dispatcher: Probably nothing. Keep going.
driver: It's still there! It's flashing its lights!
stranger: (excited) Stop! Stop the van!
[camera: follow van]
driver: Not tonight! The kids need their toys!
[shot: setup store_front]
[wait: arrive van]
[wait: arrive rival]
[sfx: thud]
[music: stop]
[camera: push-in 9]
stranger: You forgot box number twelve!
[sfx: ding]
driver: (surprised) That's the one with the bikes, isn't it.
[shot: setup store_close]
dispatcher: Eleven fifty-nine. Nice work. Both of you.
[sfx: ding]
[wait: 1.0]
