HANDOFF: The Adventure of Lazy (02.01.2027)
Godot 4.8, GDScript (tabs), VS Code, Windows.
Mentor role, English only (A2).
GDD 1.6, roadmap.md and gamedev_progress.md (02.01.2027, after M5.1e step 1) are in
the project files (knowledge/). Repo: github.com/Lazy13909/the-adventure-of-lazy
Rules: one task at a time, test before moving on, greybox first,
new ideas go to "Ideas for later", update notes after each milestone.

STATUS
M0, M1, M2, M3 and M4 done (M4: 27.12.2026, final test passed).
The M4 cleanup is done and on GitHub (28.12.2026, commit 03b3dc7).
M5.1a (empty Entry Hall) done 28.12.2026. New key system decided the same day:
see GDD 1.5 Section 4.2 and roadmap M5.1. It replaces the key rules below.
M5.1b (carry the key) done 29.12.2026.
M5.1c (Key cell) done 29.12.2026, on GitHub, reviewed.
M5.1d (key in the right hand + icon) done 02.01.2027, on GitHub, reviewed.
M5.1e step 1 (locked door rattles) done 02.01.2027, on GitHub, reviewed.
NEXT: M5.1e step 2, the key moves into the lock and turns.
Step 3: matching signs on keys and doors.

CODE STATE (M5.1e step 1)
- door.gd: _rattle() Tween on rotation:y (1.5 degrees, 0.28 s), called when
  _try_held_key() fails. door.tscn: RattleSound (audio/door_rattle.wav).
- key_icon.gd: listens to held_key_changed; "KEY" at the center fades in on
  pickup, stays 2 s, fades out.

CODE STATE (M5.1d, reviewed 02.01.2027)
- GameState: signal key_in_hand_changed(in_hand); key_in_hand has a setter.
- player/character/erika.tscn: Skeleton3D > RightHand (BoneAttachment3D) >
  HeldKey (MeshInstance3D, held_key.gd).
  The key is in the hand only after choosing it in the radial menu.
- ui/key_icon/: key_icon.tscn + key_icon.gd (CanvasLayer in Main).

CODE STATE (M5.1c, reviewed 29.12.2026)
- radial_menu.tscn: KeyLabel under Wheel. wheel.gd: KEY_SECTOR = 1 (bottom).
- radial_menu.gd: left click -> _choose() -> _eat() or _take_key().
  _update_key_label() in open(): "No key" / "Key" / "Key (in hand)".
- GameState.key_in_hand. The held_key setter sets it to false.

CODE STATE (M5.1b)
- @export key_id on DoorKey and Door. GameState.held_key (setter, signal
  held_key_changed). E on a key saves the id and deletes the key.
- door.gd: LMB on a locked door -> _try_held_key(): needs key_in_hand and the
  same key_id, then clears held_key and calls unlock().
- Key ids: entry_hall, kitchen, living_room, bedroom, final.
- This replaces the M4.2 behaviour below.

CODE STATE (M4.5)
- levels/corridor/corridor.tscn, in main.tscn at (0, 0, 0): CSG floor and walls
  with holes, Doors (Node3D) > EntryHallDoor, LivingRoomDoor (left, +X),
  KitchenDoor, BedroomDoor (right, -X), FinalDoor (+Z end). All five are
  locked. Torches (Node3D) > KitchenTorch1, KitchenTorch2, LivingRoomTorch,
  EntryHallTorch. EntryHallKey (id entry_hall) lies in the corridor.
- main.tscn: only player, UI, light, corridor. Old rooms with notes, food, fear
  trigger, jump zone: levels/test_level.tscn (run with F6).
- door.gd: _on_interact() is pass. E does nothing on doors, only LMB.

CODE STATE (M4.4)
- door.tscn: child UnlockSound (AudioStreamPlayer3D). unlock() plays it.
- autoload/sfx.tscn (Sfx, play_pickup()): not used by the key any more, kept
  for food and notes in M9. Sounds in audio/.
- interaction_prompt.gd: "[LMB]" for Door, else "[E]".
- PlayerController, group Movement: walk_speed 1.8, run_speed 3.7,
  crouch_speed 1.3, acceleration 12. accelerate() uses move_toward to
  movement_input * max_speed. Idle states: brake(player.acceleration, delta).
  Running animation: play("player/running", -1, 0.8). Do not change the
  speeds until the end of M6.
- The speed changes and the corridor walls are on GitHub (27.12.2026).

CODE STATE (M4.3)
- interactables/torch/: torch.tscn + torch.gd (class_name Torch extends
  Node3D). Torch > Handle, Flame (MeshInstance3D), OmniLight3D.
- @export is_lit (setter: save, then _update_look()), @export door: Door.
  _ready(): is_lit = not door.is_locked, connects door.unlocked to
  _on_door_unlocked() (is_lit = true). No door -> uses the Is Lit checkbox.
- door.gd: signal unlocked, sent at the end of unlock().
- main.tscn: Torches/Torch -> Doors/Door, Torches/Torch2 -> Doors/Door2.

CODE STATE (M4.2)
- interactables/door_key/: door_key.tscn + door_key.gd (class_name DoorKey
  extends Interactable, @export door: Door). E -> door.unlock() +
  queue_free(). No door assigned -> push_warning and the key stays.
- door.gd: unlock() sets is_locked = false, prints "Door unlocked: <name>".
- main.tscn: DoorKey -> Doors/Door2 (is_locked = true). Test objects are
  grouped under the nodes notes, Foods, Doors, PagesViewer.
- All of this is pushed to GitHub (master, commit "key pickup and use").

CODE STATE (M4.1)
- interactables/door/: door.tscn + door.gd (class_name Door extends
  Interactable). Door (AnimatableBody3D, origin = hinge) > MeshInstance3D +
  CollisionShape3D, both 1.0 x 2.1 x 0.1 at Position (0.5, 0, 0).
  Both doors in main.tscn are scaled by 1.235.
- Hold LMB (action grab) and move the mouse left/right to swing the door.
  Release: it stays, or friction stops it after a hard flick.
- @export is_locked, max_angle_degrees (90-180, default 120), push_strength
  0.5 (degrees per pixel), max_speed 300, friction 400, grab_distance 2.5.
- interaction_detector.gd: on grab, if current_target is Door ->
  start_grab(owner.player). A locked door prints "Door is locked".
- Side: to_grabber.dot(_closed_forward) > 0 -> _side = 1, else -1.
- GameState.is_grabbing_door: the camera does not turn while it is true.
- The door lets go if the player is > 2.5 m away or a blocking UI opens.

CODE STATE (M3.3, M3.4)
- Input action radial_menu = Q.
- ui/radial_menu/: RadialMenu (CanvasLayer, Layer 8, in Main,
  radial_menu.gd, joins "blocking_ui", @export player: PlayerController)
  > Dim (ColorRect, Full Rect, black alpha 0.4, Mouse Filter Ignore)
  > Wheel (Control, Center preset, wheel.gd, class_name RadialWheel)
  > FoodLabel (Label "Food", top) + FoodCount (Label, food number).
- radial_menu.gd: _input(): Q pressed opens (not if another blocking UI
  is open), Q released closes, E blocked while open, left click -> _eat().
  open(): visible, MOUSE_MODE_VISIBLE, warp_mouse to wheel center.
  close(): MOUSE_MODE_CAPTURED. _process() calls wheel.update_selection().
  _eat(): only on FOOD_SECTOR and food > 0: player.health += 20 (setter
  clamps to 100), GameState.food -= 1, count label updates, menu stays open.
- wheel.gd: selected (-1 = mouse inside the small circle), sector =
  wrapi(roundi(offset.angle() / (TAU / 4)), 0, 4); 0 right, 1 bottom,
  2 left, 3 top = FOOD_SECTOR. _draw(): two circles, 4 lines at +45 deg,
  highlight = thick draw_arc. queue_redraw() only when selected changes.
- Journal: Tab does not open while another blocking UI is open
  (if not visible and GameState.is_blocking_ui_open(): return).

CODE STATE (M3.2)
- ui/tutorial_hint/: TutorialHint (CanvasLayer, Layer 5, in Main)
  > Margin (MarginContainer, Full Rect, Mouse Filter Ignore, bottom 160)
  > HintLabel (Label, size 24, Center/Bottom, outline).
- show_hint(text): kills old tween, Tween chain on modulate:a: fade in
  0.5 s, tween_interval 4 s, fade out 0.5 s. Reusable (M5.1 Space hint).
- Listens to GameState.food_changed; one-time flag _food_hint_shown,
  skips amount <= 0. Not in "blocking_ui" (game keeps running).

CODE STATE (M3.1)
- GameState (M3.4): signal matches_changed(has_matches: bool), var
  has_matches: bool = false with a setter (used in M7, saved in M8).
- GameState: signal food_changed(amount), var food: int with a setter
  (max(0, value), emit only on change, prints "Food: N"),
  add_food(amount = 1).
- interactables/food/: food.gd (class_name Food extends Interactable,
  @export amount = 1, _on_interact(): add_food + queue_free()) and
  food.tscn (StaticBody3D, orange box mesh, BoxShape3D).

CODE STATE (M2.6)
- GameState.is_blocking_ui_open(): loops over group "blocking_ui",
  returns true if any node is_open(). The one shared pause check.
- PlayerController: _input() returns while a UI is open (no crouch).
  _physics_process(): movement_input = Vector2.ZERO and update_stamina()
  skipped while a UI is open; gravity and move_and_slide() still run.
  wants_to_jump() also checks the UI.
- FearDamage: _process() sets timer.paused = GameState.is_blocking_ui_open().
- camera_controller.gd calls GameState.is_blocking_ui_open() directly.
- From M2.5: Journal (CanvasLayer Layer 9, ItemList, Tab toggles,
  Escape closes, Enter/double-click opens the note). PagesViewer
  (Layer 10, open_note(note), close(), is_open()). Both join
  "blocking_ui" in _ready(). Pickup opens the viewer at once.
- From M2.2-M2.3: Interactable base (StaticBody3D, _on_interact()),
  Note + NoteData (.tres), GameState autoload (notes, note_collected,
  add_note, has_note), detector uses _unhandled_input and tree_exiting.
- Player: state machine (Idle, Walking, Jump, CrouchIdle, CrouchWalk,
  Running). Health/Stamina with setters + signals. FearDamage: one-shot
  Timer, start_fear_damage(), stop_fear_damage() (not used yet).

FOLDERS (res://)
autoload/, player/ (character/, camera/, state_machine/, fear_damage/,
interaction/), ui/ (hud/, damage_overlay/, interaction_prompt/,
pages_viewer/, journal/, tutorial_hint/, radial_menu/, key_icon/), levels/ (kitchen/, jump_zone/, corridor/, main.tscn, test_level.tscn),
interactables/ (note/, food/, door/, door_key/, torch/), shaders/, audio/, assets/, docs/.
Rename files only in the Godot FileSystem dock (Windows: use a _tmp name).

DECISIONS
- Doors: direct manipulation with LMB, scripted, not physics. E does not
  open doors. Ending door may use AnimationPlayer (M7).
- Keys (28.12.2026, GDD 4.2): pick up, choose in the radial menu, key in the
  right hand + icon, LMB on the door with the same key_id. Unlocked doors and
  finished rooms stay open. The torch and the door sound give the feedback.
- Torches listen to their door; the door does not know them. Torch is a
  Node3D (no "[E]"). Lighting it with matches comes in M7.
- Every E object extends Interactable; behavior in _on_interact().
- E uses _unhandled_input; UI that blocks E uses _input + handled.
- Viewer and journal always exist in Main; show/hide with visible.
- Blocking UI joins group "blocking_ui" and has is_open(). A future
  pause menu only needs to join the group too. Layers: radial 8,
  journal 9, viewer 10.
- Pausing: never get_tree().paused (stops audio). Systems ask
  GameState.is_blocking_ui_open(); timers use Timer.paused, not stop().
- Greybox paper is a ColorRect; crumpled paper texture in M9.
- References to deletable nodes: tree_exiting or is_instance_valid.
- Ending: no second key; opening the final door is the "key". Ending
  up to 20 s, other cutscenes 15 s. After credits: Play again / Quit.
- Food: radial menu, hold Q. No portion stack (changed 16.12.2026, GDD 9
  updated): Food cell shows the count, each left click eats 1 portion. Fear damage from the Kitchen, 2-5 HP
  every 30-60 s.
- Tutorial hints: one TutorialHint UI, non-blocking, show_hint(text).
- Puzzle healing +10 HP. Bookshelf push (M6) scripted, not physics.
- Cleanup: one test level, no test objects in real rooms. Short cleanup
  pass at the end of each milestone (never mid-feature). Refactor when
  code is copied a 3rd time or a file is hard to read. Test notes go in
  M5, debug prints in M10. After M8 feature freeze: no big refactors.

KNOWN TODO / RISKS
- Low objects (under about 1 m) need crouching: the ray (2.2 m) starts at
  the camera behind the player. Decide in M5.
- The door can push the player when it swings into them (watch in M5).
- M5.5: a door deleted while held leaves is_grabbing_door true.
- You can eat at 100 HP and waste food ("Ideas for later").
- Radial menu prints "Sector: N" and "Ate 1..." (remove in M10).
- No scrolling for long notes (add only if needed).
- TextLabel min width 472 must change if paper size or margins change.
- Turn off StateMachine is_log_enabled and GameState prints in M10.
- Cannot jump while running. min_stamina_to_run (25) unused.
- Shoulder camera may clip into a right-side wall; check in M5.
- M8 saves: store note ids, not resources. Also save _food_hint_shown
  (now only in TutorialHint), or the hint shows again after a load.

LEARNING NOTES
- Dot product is hard for the person; text and tables did not help. Use the
  picture https://claude.ai/artifact/NqQArHiZXtDDePKVvkvxyx (dot = shadow).
  Not confirmed yet that it is clear.
- Open from M4.1: why does dot not change when you move sideways?; behind
  the door, 4 px left -> _angle change?; Food: "is Door", "is Interactable"?
- Open from M4.2: why does "[E]" disappear after the key is deleted?;
  second key + second door -> new code?
- Open from M4.3 (questions 22-26 in gamedev_progress.md): setter order,
  is_node_ready, two torches on one door, what changes for the sound.
- The person asks for line-by-line explanations of new code. Setters,
  is_node_ready() and signals were explained; not confirmed yet.
- Numeric examples and small visuals help a lot.
- If "I don't understand": big picture first, then ask which part.
- M2.6 check question answered: paused keeps the time left (correct);
  reset is done by stop(), not by pause.
- Open check questions: Vector2(1, 0).angle() = ?; why is the ray
  longer than the reach?; why await one frame in the prompt?;
  why check "is Interactable" before interact()?; why tree_exiting
  and not tree_exited?; why does the viewer use _input?;
  what happens if Blur is moved below Margin?; why does the journal
  _input return when the viewer is open?; why can _is_ui_open() call
  is_open() on two node types?; one food has amount = 2, what is the
  last Output line after 3 pickups?; without _food_hint_shown = true,
  what happens on the 2nd and 3rd pickup?; with 8 sectors, how many
  degrees apart are the lines?; why check is_blocking_ui_open() before
  the radial menu opens?; offset (30, 20) -> which sector?; Health 90,
  2 clicks -> Health and food used?; why does a bool need no max()?;
  press mouse_captured while the radial menu is open -> what happens?
- Learned in the cleanup: f vs f(event) (a Callable is always true).

OPEN QUESTIONS
- M5.1c: why key_in_hand is false after unlocking was explained (setter);
  understanding not confirmed.
- M5.1d check question: why a signal and not _process() in held_key.gd?
- M5.1e check question: "for i in 1" in _rattle(): how long is the rattle?
- Main hall: what does the Living Room bookshelf block now? (before M6)
- Prompt image instead of text, like Amnesia: The Bunker (suggested for M9)
- Main menu / pause menu (decide in M8).
- Does the Screamer still follow the player after the final door?
- Which puzzles give +10 HP? (decide in M5)
- Confirm the 17.11 changes are pasted into the GDD.
- roadmap M7.2 says "note #3 under the bed"; GDD says Note #3 is in the
  Living Room, Key #3 under the mattress, Note #4 on the door. Fix before M7.
