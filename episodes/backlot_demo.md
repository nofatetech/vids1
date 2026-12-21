---
episode: "backlot-demo"
title: "Backlot Demo — a call between a car and a room"
language: en
stage: 3d
set: backlot_night
cast: { driver: user_1, rider: farmer, left: kid, right: devil }
voices: { driver: en_US-joe-medium, rider: en_US-norman-medium, left: en_US-ljspeech-high, right: en_US-joe-medium }
---

## INT. CAR — NIGHT {mood: tense}
> Two in the car. Two in a room across town, on the phone.
[place: driver at driver, rider at passenger, left at ch_left, right at ch_right]
[cue: drive on]
[shot: setup street_wide]
[wait: 1.5]
driver: You're late. [shot: setup car_front]
rider: Bus. Everyone on it was rubbing their ears. [shot: setup car_passenger]
left: (on the phone) That's the low power. Tonight it's only a whisper.
right: (on the phone) Pager. It just came in.
[feed: monitor_l text "POWER UP" "tomorrow 00:00"]
driver: So tonight is the only night. [shot: setup car_driver]
rider: Then we go now. [shot: setup car_rear]

## INT. ROOM — NIGHT {mood: calm}
[cue: drive off]
left: They're moving. Two blocks out.
right: Lights are on our side.
right: Look. [shot: setup room_monitors]
[wait: 1.5]
