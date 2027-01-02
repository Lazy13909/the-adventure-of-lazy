# Roadmap: The Adventure of Lazy
 
**Updated:** 02.01.2027
**Based on:** GDD 1.6 (Section 14, original week plan) and all decisions up to 20.11.2026.
**Rule:** this file is the working plan. GDD Section 14 is only the first estimate. If they differ, this file wins.
 
## How we use this plan
 
1. Work on **one milestone** at a time, and **one task** at a time.
2. Every task must be tested in the game before the next one starts.
3. After each finished milestone, update the status here and in `gamedev_progress.md`.
4. New idea during a milestone? Write it in "Ideas for later" at the bottom. Do not add it to the current milestone.
5. **Feature freeze** comes after M8. After that, no new mechanics.
6. Greybox first (simple boxes and placeholders). Final art comes in M9.
Status: `[x]` done, `[~]` in progress, `[ ]` not started.
 
Size is a rough guess at about 4 hours per day: S = 2-3 days, M = about 1 week, L = about 2 weeks. After M2 we measure the real speed and adjust.
 
## Overview
 
| # | Milestone | Size | Status |
|---|---|---|---|
| M0 | Foundation | S | [x] |
| M1 | Player systems | M | [x] |
| M2 | Interaction, notes, journal | M | [x] |
| M3 | Food and radial menu | M | [x] |
| M4 | Doors, keys, torches | M | [x] |
| M5 | Entry Hall and Kitchen | L | [~] |
| M6 | Living Room and the Screamer | L | [ ] |
| M7 | Bedroom and ending | L | [ ] |
| M8 | Saves, lose condition, full run | L | [ ] |
| M9 | Audio, lighting, art polish | L | [ ] |
| M10 | Bug fixing, export, release | M | [ ] |
 
**Playable stages**
- **Vertical slice** = end of M6 (Entry Hall, Kitchen, Living Room with the Screamer; greybox is fine).
- **MVP** = end of M8 (all 4 rooms, ending, saves; greybox is fine).
- **Release** = end of M10.
---
 
## M0: Foundation `[x]`
 
**Goal:** a clean project to build on.
**Done (17.10.2026):** git cleanup, mouse capture, interact and inventory input actions.
 
---
 
## M1: Player systems `[x]`
 
**Goal:** the player moves, gets tired, and gets scared, as in GDD Section 3.
**Depends on:** M0.
**Done:** 20.11.2026.
 
**Already done**
- Player state machine: Idle, Walking, Jump, CrouchIdle, CrouchWalk, Running.
- Health and Stamina (signals + setters), HUD with two bars.
- FearDamage (2-5 Health, one hit every 30-60 s) and the Kitchen trigger.
- DamageOverlay (red blotches that fade; permanent-scar dial ready for the Screamer).
**Tasks**
- `[x]` **M1.1 Jump zones.** Done 13.11.2026.
- `[x]` **M1.2 Crouch camera.** Done 17.11.2026. While crouching, the camera pivot goes lower and the camera can look under furniture.
- `[x]` **M1.3 Cleanup.** Done 15.11.2026 (helpers, tabs, folder names).
- `[x]` **M1.4 Stamina delay after running.** Done 20.11.2026. After the player stops running, stamina regen waits 1 second, like after a jump.
**Done when**
- Space does nothing outside a zone. Inside a zone it makes a jump and costs 20% Stamina. (done)
- In a test room, a crouching player can see under a test bed. (done)
- No fear damage in the test hall before the Kitchen trigger. (done)
- Stamina does not refill for 1 second after running. (done)
- No errors in the Output panel. (done)
**Risks:** third-person camera clipping into furniture while crouching.
**Concepts:** Area3D signals (`body_entered`, `body_exited`), guarding a state transition with a flag, camera height and collision.
**GDD:** 3.1, 3.3, 3.4.
 
---
 
## M2: Interaction, notes, journal `[x]`
 
**Goal:** the player can look at an object, press E, and read a note.
**Depends on:** M1.
 
**Tasks**
- `[x]` **M2.1 Interaction detection and "E" prompt.** Done 24.11.2026. RayCast3D chosen (it matches what the player looks at; Area3D could pick the wrong object in the Kitchen). Ray, "E" prompt and target highlight all work.
- `[x]` **M2.2 Base interactable.** Done 26.11.2026. `interactables/interactable.gd` (class_name Interactable, StaticBody3D). E calls `interact()`, children override `_on_interact()`.
- `[x]` **M2.3 Note pickup.** Done 29.11.2026. NoteData resource (id, title, text). Collected notes are stored in `GameState` (autoload). The detector clears its target with `tree_exiting` when a note is deleted.
- `[x]` **M2.4 Pages viewer.** Done 01.12.2026. `ui/pages_viewer/` (CanvasLayer, Layer 10). Greybox paper with a blurred text box (`shaders/blur.gdshader`), Escape closes, E is blocked while open. Crumpled paper texture comes in M9.
- `[x]` **M2.5 Journal (Tab).** Done 03.12.2026. `ui/journal/` (CanvasLayer, Layer 9, ItemList). Tab or Escape closes, double-click or Enter opens the note in the viewer (Layer 10, on top). Pickup still opens the viewer at once. Journal and viewer are in group `blocking_ui`; the camera does not capture the mouse while one is open.
- `[x]` **M2.6 Pause rules.** Done 05.12.2026. `GameState.is_blocking_ui_open()` checks group `blocking_ui`. While the journal or viewer is open: no movement, jump or crouch, no Stamina change, fear timer paused (`Timer.paused`). The tree is not paused, so audio keeps playing.
**Done when:** two test notes can be picked up, read, and reopened from the journal. Fear damage does not tick while they are open, and it continues after closing.
 
**Risks:** pausing the whole tree would also stop audio, so use `process_mode` or our own pause flag.
**Concepts:** raycast or area detection, autoload, custom Resource, Control nodes, `process_mode`.
**GDD:** 3.2, 5, 9, 18.
 
---
 
## M3: Food and radial menu `[x]`

Done 17.12.2026 (incl. cleanup pass).
 
**Goal:** the player can eat food to heal.
**Depends on:** M2 (interaction).
 
**Tasks**
- `[x]` **M3.1 Food pickup.** Done 05.12.2026. A counter in `game_state.gd`. No capacity limit.
- `[x]` **M3.2 One-time tutorial prompt.** Done 06.12.2026. `ui/tutorial_hint/`: non-blocking text, fades in, stays 4 s, fades out. Reusable `show_hint(text)` (M5.1 Space hint).
- `[x]` **M3.3 Radial menu.** Done 17.12.2026. Hold Q to open, choose Food (the cell shows the food count), each left click eats 1 portion (decided 16.12.2026, replaces the visual stack). Each portion gives +20 Health (clamped by the Health setter).
- `[x]` **M3.4 Matches flag** in `game_state.gd` (used in M7). Done 17.12.2026. `signal matches_changed(has_matches)`, `var has_matches: bool` with a setter.
**Done when:** 3 food items can be picked up. Q opens the menu. Eating 2 portions gives +40 Health, and Health never goes above 100. Mouse look still works after the menu closes.
 
**Risks:** angle math for choosing a sector (atan2); mouse mode while the menu is open.
**Concepts:** 2D angles and `atan2`, custom UI drawing and input, mouse capture modes, hold-input.
**GDD:** 3.3, 5, 9.
 
---
 
## M4: Doors, keys, torches `[x]`

Done 27.12.2026.
 
**Goal:** the navigation language of the game works.
**Depends on:** M2.
 
**Tasks**
- `[x]` **M4.1 Door.** Hold LMB and move the mouse left/right to swing it (Amnesia: The Bunker style), locked or unlocked state. Done 23.12.2026.
- `[x]` **M4.2 Key pickup and use.** Done 23.12.2026. `interactables/door_key/`. Picking up the key unlocks its door at once. No inventory slot.
- `[x]` **M4.3 Torch.** Done 24.12.2026. `interactables/torch/`. Lit or unlit look (light and flame). A lit torch beside a door means "you can go here". The door sends the signal `unlocked`, and its torch lights up.
- `[x]` **M4.4 Placeholders.** Done 27.12.2026. Door unlock sound (the key has no own sound), "[LMB]" prompt on doors. Also fixed: sliding on sharp turns, new movement speeds.
- `[x]` **M4.5 Greybox corridor** (`levels/corridor/`). Done 27.12.2026. Two doors left, two right, the final door at the far end. Used for the final M4 test. It replaces the old test rooms in Main.
**Done when:** a test room has a locked door and a key somewhere else. The door opens only with the key. Two lit torches mark an open door. An unlit torch is dark.
 
**Risks:** door collision and animation; too many lights hurting performance.
**Concepts:** AnimationPlayer, scene instancing, signals between scenes, Light3D.
**GDD:** 4.2, 5.
 
---
 
## M5: Entry Hall and Kitchen `[~]`
 
**Goal:** the first two rooms are playable, including the Kitchen puzzle.
**Depends on:** M2, M3, M4.
 
**Tasks**
- `[~]` **M5.1 Entry Hall and the new key system** (GDD 1.6, Section 4.2). The game starts in the corridor, all doors locked.
  - `[x]` **M5.1a Empty room** (`levels/entry_hall/`), placed in Main at (1.7, 0, -3). Done 28.12.2026.
  - `[x]` **M5.1b Carry the key.** Pickup saves the key id in `GameState.held_key`. LMB on the door with the same id unlocks it. Done 29.12.2026.
  - `[x]` **M5.1c Key cell** in the radial menu. Done 29.12.2026.
  - `[x]` **M5.1d Key in the right hand** (BoneAttachment3D, bone mixamorig_RightHand) and a short "KEY" icon on pickup. Done 02.01.2027.
  - `[~]` **M5.1e Use the key.** The key moves into the lock and turns (scripted, no arm animation), rattle on a locked door, matching signs on key and door. Step 1 (rattle) done 02.01.2027.
  - `[ ]` **M5.1f Fill the room.** Note #1 on a table, one food, the Kitchen key, one low obstacle with a jump zone, one-time Space hint. No fear damage.
- `[ ]` **M5.2 Kitchen.** Window light, props, one food. Move `KitchenFearTrigger` into `kitchen.tscn`. One low obstacle (fallen chair) on the way to the padlock, with a jump zone.
- `[ ]` **M5.3 Code puzzle.** Three digits: in the wall cabinet, behind the wall clock (lift the clock to see a hole in the wall; discard it or hang it back), and on the refrigerator. Digits are upside-down and out of order. Padlock UI for a 3-digit code.
- `[ ]` **M5.4 Living Room key** is the reward of the padlock. Solving the padlock gives +10 Health. 
- `[ ]` **M5.5 Level structure.** Each room is its own scene in `levels/`, and the Main scene loads them.
**Done when:** start in the corridor, find the Entry Hall key, read the note, find the Kitchen key, enter the Kitchen (fear damage starts once), find three digits, solve the padlock, and the Living Room key opens its door. The player jumps over the obstacle in both rooms.
 
**Risks:** how to show upside-down digits; too much time on room decoration (greybox is enough here). Obstacle height at most 0.5 m; it must block the whole path.
**Concepts:** scene composition, Label3D or textures, UI for the padlock, scene loading.
**GDD:** 4.3 (Rooms 1 and 2), 6.
 
---
 
## M6: Living Room and the Screamer `[ ]` (vertical slice)
 
**Goal:** the one big scare of the game.
**Depends on:** M5, DamageOverlay.
 
**Tasks**
- `[ ]` **M6.1 Living Room.** Sofa with Note #2, cold fireplace, bookshelf blocking the door.
- `[ ]` **M6.2 Bookshelf push.** A scripted push (not physics, because physics puzzles are out of scope). It costs Stamina.
- `[ ]` **M6.3 Screamer sequence** (starts when the push starts):
  1. White or black cut, a few seconds of silence.
  2. The scream (loudest sound, capped at -6 dB), -25 Health, `flash(1.0)`.
  3. "Blinking" return of sight, four cycles.
  4. `set_permanent_strength(...)` so the red edge blotches stay until the end.
  5. Heavy breathing for 10 seconds, then it fades.
- `[ ]` **M6.4 After the event.** Note #3 appears on the shelf, and the Bedroom key is in a drawer.
**Done when:** a full walk from the Entry Hall to the Living Room works. The scare happens only once. The permanent blotches stay. Note #3 appears only after the event. The Bedroom key opens its door.
 
**Risks:** loudness (test with low volume first); timing of the sequence; keeping the scare triggered only once.
**Concepts:** sequences with `await` or Tween, AudioStreamPlayer, screen effects in a CanvasLayer, one-shot flags.
**GDD:** 4.3 (Room 3), 7, 17.
**Stage:** vertical slice. If possible, let 1-2 people try it.
 
---
 
## M7: Bedroom and ending `[ ]`
 
**Goal:** the last room and the final scene.
**Depends on:** M6.
 
**Tasks**
- `[ ]` **M7.1 Dark Bedroom.** No torches lit. Matches on the nightstand (faint glint). After finding the matches, the candle on the desk gets a glint. Light the candle (E, needs matches). That shows the room enough to find a wall torch. Light it, and the room is fully lit.
- `[ ]` **M7.2** When the player finds **note #3** under the bed, the final **note #4** appears on the door, and after the door-opening scene, the credits appear.
- `[ ]` **M7.3 Ending sequence. Total length at most 20 s.**
  1. After reading Note #4, an unsettling ambient cue starts.
  2. The final key unlocks the final door, which opens about 35 degrees.
  3. Only white for 3-5 seconds.
  4. The camera turns 180 degrees and shows the corridor in complete disarray.
  5. Within 10 seconds, fade to black, then the credits.
  6. Call `stop_fear_damage()`.
- `[ ]` **M7.4 Credits scene** (simple text). For now, IDK what to add
 
**Done when:** the whole path, from entering the Bedroom to the credits, works.
 
**Risks:** showing the "disarray" version of the room (a second set of props or an animation); smooth camera turn; the bright white from the door.
**Concepts:** light and glow in WorldEnvironment, camera animation, Tween sequences, stopping systems cleanly, scene switching.
**GDD:** 4.3 (Room 4), 8.2, 15-18.
 
---
 
## M8: Saves, lose condition, full run `[ ]` (MVP)
 
**Goal:** the game is finished from start to end.
**Depends on:** M7.
 
**Tasks**
- `[ ]` **M8.1 Checkpoint save.** Save automatically when the player finds a room's key and passes through its exit. A simple local file.
- `[ ]` **M8.2 Resume.** If the player quits before finding the key, the next session starts at the beginning of that room.
- `[ ]` **M8.3 Lose condition.** Health 0 restarts from the last checkpoint. All collected items stay. Fear damage restarts correctly. Play again from the end menu = full wipe, like a brand‑new game.
- `[ ]` **M8.4 Real flow.** Replace the greybox Main scene with Entry Hall, Kitchen, Living Room, Bedroom, credits. Linear, no backtracking.
- `[ ]` **M8.5 Full playtest** from start to finish (target 20-35 minutes). Recruit 2-3 external testers.
**Done when:** one full run works without a crash. Death and resume work. A checkpoint survives closing the game.
 
**Risks:** deciding what to save (current room, Health, notes, food, matches, "Screamer happened" flag). If the Screamer already happened, the permanent blotches must come back after loading.
**Concepts:** saving a dictionary to a file, autoload state, loading scenes, flags.
**GDD:** 8.1, 8.3, 14.
 
**FEATURE FREEZE after M8.**
 
---
 
## M9: Audio, lighting, art polish `[ ]`
 
**Goal:** the game feels like the GDD.
**Depends on:** M8.
 
**Tasks**
- `[ ]` **M9.1 Sounds** from the GDD sound map: footsteps, pickups, page turn, match, torch, eating, damage, scream, breathing, distant creak (every 60-90 s), door unlock, journal, low-health heartbeat (below 25 Health), and room ambience.
- `[ ]` **M9.2 Audio buses** (master, sfx, ambience, UI). Keep the scream peak at -6 dB.
- `[ ]` **M9.3 Lighting and color.** Each room cooler and less saturated than the last. Flickering torch light.
- `[ ]` **M9.4 Art pass.** Replace greybox with free assets (check each license).
- `[ ]` **M9.5 Performance.** Stable 60 FPS on mid-range hardware.
**Done when:** every row of the sound map is done or consciously cut. 60 FPS on the test PC.
 
**Risks:** asset licenses; polish that never ends, so set a time limit.
**Concepts:** AudioBus, AudioStreamPlayer vs AudioStreamPlayer3D, WorldEnvironment, the profiler.
**GDD:** 10, 20, 21.
 
---
 
## M10: Bug fixing, export, release `[ ]`
 
**Goal:** a public build on itch.io.
**Depends on:** M9.
 
**Tasks**
- `[ ]` **M10.1 Bug list** from playtests, then fix the important ones.
- `[ ]` **M10.2 Remove debug code.** Logs (`is_log_enabled`), test lines, test Inspector values.
- `[ ]` **M10.3 Export** a Windows build. Test it on another PC or a clean folder.
- `[ ]` **M10.4 itch.io page.** Description, screenshots, 18+ audience, credits for all assets and sounds.
- `[ ]` **M10.5 Announcement** (Telegram, Reddit dev log).
**Done when:** the build runs on another PC and the page is public.
 
**Risks:** missing export templates; file paths that work only in the editor.
**Concepts:** export presets, project settings, release checklist.
**GDD:** 11.
 
---
 
## Out of scope (GDD Section 12)
 
Combat, multiple enemy types, voice acting, branching story, mid-room saves, physics puzzles, multiplayer, hunger or warmth stats, more than 4 rooms. Ideas for v2 (GDD Section 13) wait until after release.
 
## Open questions
 
1. Main menu / pause menu: decide in M8.
2. After the final door: does the Screamer still follow the player? (sequel hook)
3. Which puzzles give +10 Health? Decide in M5.
4. Confirm the changes above are pasted into the GDD.
5. The main hall (25.12.2026): the Living Room bookshelf blocks the way onward in the GDD, but in a hall the way onward is the corridor. Decide what the shelf blocks before M6.
6. (Answered 28.12.2026) Finished rooms stay open until the end of the game.
7. (Answered 28.12.2026) A key and its door share a `key_id`, so they can be in different scenes.
8. M7.2 says "note #3 under the bed". GDD says Note #3 is in the Living Room, the final key is under the mattress, and Note #4 appears on the door after the candle is lit. Fix M7.2 before M7.
9. Low objects (under about 1 m) can be reached only while crouching. Decide in M5: tables, or a longer ray.
10. There is no floor outside the corridor doors yet. The rooms in M5 add it.
## Ideas for later

(write new ideas here, not into the current milestone)

- Arm animation for putting the key into the lock (optional, M9).
- Fade the character when the camera is very close to objects (only if the shoulder camera is not enough).
- Camera can go into a wall on the right side (shoulder offset). Check in M5 when the real rooms exist.
 - M8 saves: also store the carried key and the unlocked doors. Store collected note ids, not NoteData resources.
- Radial menu: you can eat at 100 Health and waste food. Maybe block eating at full Health (decide in playtesting).
- Sounds through walls: Godot does not make a sound quieter behind a wall, only by distance. The door unlock sound is clearly heard in the next room. Tune Unit Size in M5 (real rooms) or M9 (audio), not in M4.
- Interaction prompt: replace the text "[E]" / "[LMB]" with an image, like in Amnesia: The Bunker (idea 27.12.2026). Suggested for M9.4. Only ui/interaction_prompt/ changes. Update GDD Section 9 then.
- Movement speeds: the animations fit about walk 1.8, run 4.6, crouch 1.3 m/s (measured from the feet, 27.12.2026). If a speed is different, change the animation speed too (custom_speed in play()).
