---
# SHOWCASE (family / creating together): a family recipe as a tiny cooking show, in 3D.
# Uses the kitchen_night set that already exists, so it proves the 3D stage with no new assets.
# Placeholder recipe and roles; swap in the real one (or mom's actual thing: her craft, her
# shop, her class). Scales: one recipe card (title, ingredients, steps) = one episode.
episode: "showcase-family-recipe"
title: "Grandma's Banana Bread"
language: en
stage: 3d
set: kitchen_night
cast: { chef: leo, helper: lucas }
---

## INT. KITCHEN — NIGHT {mood: happy, grade: warm}

> The chef is at the counter. The helper comes in from the door, already hungry.

[place: chef at counter, helper at door]
[music: happy start]
chef: Tonight, Grandma's banana bread. The recipe nobody wrote down until now.
[walk: helper to counter]
[wait: arrive helper]
helper: (excited) Can I mash the bananas?
chef: That's the most important job. Three very brown bananas.
[sfx: thud]
# FUTURE [card: recipe.yaml step 1]  ingredient card slides in from the side

chef: Then butter, sugar, one egg, and a cup of flour.
[sfx: pop]
helper: (curious) Why does it have to be so brown?
chef: Brown bananas are sweeter. Grandma never used a ruler, only her nose.
[turn: chef to helper]

chef: One hour in the oven. Now the hard part.
helper: (worried) What's the hard part?
chef: Waiting.
[wait: 1.0]
[sfx: ding]
[music: stop]
helper: (happy) It smells like Grandma's house.
chef: Write it down. Next time, you're the chef.
