---
title: "Desk Demo: a studio made of text"
language: en
stage: 3d
set: studio_a
cast: { anchor: user_1, guest: sage }
---

## Scene: open {mood: happy}

> A made-up channel. The anchor sits at the desk; the LED wall shows the show's name.

[cue: dress name="DESK DEMO" accent=#e94f37]
[bug: "DESK DEMO"]
[card: "Desk Demo" "A studio made of text"]
[wait: 2]
[card: off]
[camera: manual]
[shot: setup wide]
anchor: Good evening. This studio is a text file, and so is everything you're about to see.
[lower_third: "User 1" "Anchor"]
[shot: setup anchor_close]
anchor: The screens behind me take pictures, video and text, straight from the script.
[lower_third: off]

## Scene: story

[feed: wall_main image desk_demo/chart.png]
[feed: side_l text "Episodes" "one a week"]
[feed: side_r text "Formats" "wide, vertical, square"]
[shot: setup wall]
anchor: Here's a chart on the big wall. One line in the script put it there.
[feed: wall_main video desk_demo/clip.webm]
anchor: And a video. Any common format works; it's converted once, then reused.
[shot: setup desk]
anchor: The side screens hold the key numbers while we talk.

## Scene: guest

[feed: wall_main text "Today's guest" "Sage, data person"]
[feed: side_l off]
[feed: side_r off]
[camera: auto]
[lower_third: "Sage" "Guest, data person"]
guest: Thanks. What I like is that the whole show fits in one page you can read.
[lower_third: off]
anchor: And every show can bring its own name, colours and screens.
[ticker: "Desk Demo" "Made with Vids1" "Markdown in, video out"]
guest: Same script, wide or vertical. That's the part that saves the time.

## Scene: close

[feed: all off]
[shot: setup wide]
anchor: That's the desk. Good night.
[ticker: off]
[wait: 1.5]
