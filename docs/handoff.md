HANDOFF: The Adventure of Lazy (17.12.2026)
Godot 4.7, GDScript (tabs), VS Code, Windows. Mentor role, English only.
GDD 1.3, roadmap.md and gamedev_progress.md (17.12.2026, after M3.3) are in
the project files (knowledge/). Repo: github.com/Lazy13909/the-adventure-of-lazy
Rules: one task at a time, test before moving on, greybox first,
new ideas go to "Ideas for later", update notes after each milestone.

STATUS
M0, M1, M2 done. M3.1 food pickup done (05.12.2026, tested, works).
M3.2 food tutorial hint done (06.12.2026, tested, works).
M3.3 radial menu done (17.12.2026, tested, works): hold Q, Food cell shows
the count, each left click eats 1 (+20 HP), joins "blocking_ui".
M3.4 matches flag done (17.12.2026, tested with Remote tab): GameState
signal matches_changed(has_matches: bool), var has_matches: bool = false,
setter returns if unchanged, emits, prints "Has matches: X".
NEXT: short M3 cleanup pass, then M3 is done and M4 starts. "Done when" in roadmap.md.

CODE STATE (new in M3.3)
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

CODE STATE (new in M3.2)
- ui/tutorial_hint/: TutorialHint (CanvasLayer, Layer 5, in Main)
  > Margin (MarginContainer, Full Rect, Mouse Filter Ignore, bottom 160)
  > HintLabel (Label, size 24, Center/Bottom, outline).
- show_hint(text): kills old tween, Tween chain on modulate:a: fade in
  0.5 s, tween_interval 4 s, fade out 0.5 s. Reusable (M5.1 Space hint).
- Listens to GameState.food_changed; one-time flag _food_hint_shown,
  skips amount <= 0. Not in "blocking_ui" (game keeps running).

CODE STATE (M3.1)
- GameState (M3.4): matches_changed + has_matches flag (see STATUS).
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
- camera_controller.gd has _is_ui_open() (may now just call the
  GameState function; check the file if it matters).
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
pages_viewer/, journal/, tutorial_hint/, radial_menu/), levels/ (kitchen/, jump_zone/),
interactables/ (note/, food/), shaders/, audio/, assets/, docs/.
Rename files only in the Godot FileSystem dock (Windows: use a _tmp name).

DECISIONS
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
  2 clicks -> Health and food used?; why does a bool need no max()?

OPEN QUESTIONS
- Main menu / pause menu (decide in M8).
- Does the Screamer still follow the player after the final door?
- Which puzzles give +10 HP? (decide in M5)
- Confirm the 17.11 changes are pasted into the GDD.
- roadmap M7.2 says "note #3 under the bed"; GDD says Note #3 is in the
  Living Room, Key #3 under the mattress, Note #4 on the door. Fix before M7.
