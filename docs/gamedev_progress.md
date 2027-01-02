# Game Dev Progress
Updated: 02.01.2027
 
## Setup
 
- Godot version: 4.8 (upgraded from 4.7 on 23.12.2026)
- OS: Windows
- Language: GDScript (tabs for indentation, see .editorconfig)
- Editor: VS Code
- GDD: in Project Knowledge (v1.6, key icon changed 02.01.2027)
- Roadmap: roadmap.md in Project Knowledge (and docs/ in the repo)
- Type: 3D only, third-person
- Repo: github.com/Lazy13909/the-adventure-of-lazy
## Roadmap (short; details in roadmap.md)
 
| # | Milestone | Status |
|---|---|---|
| M0 | Foundation | done |
| M1 | Player systems | done (20.11.2026) |
| M2 | Interaction, notes, journal | done (05.12.2026) |
| M3 | Food and radial menu | done (17.12.2026) |
| M4 | Doors, keys, torches | done (27.12.2026) |
| M5 | Entry Hall and Kitchen | in progress |
| M6 | Living Room and the Screamer (vertical slice) | todo |
| M7 | Bedroom and ending | todo |
| M8 | Saves, lose condition, full run (MVP), then feature freeze | todo |
| M9 | Audio, lighting, art polish | todo |
| M10 | Bug fixing, export, release | todo |
 
## Current milestone
 
M5: Entry Hall and Kitchen (in progress). M5.1a to M5.1d done. M5.1e is in progress:
step 1 (rattle) done, next is step 2 (key into the lock).
M4 done (27.12.2026): door, key, torch, sounds, greybox corridor.
M3 done (17.12.2026).
M3: M3.1 food pickup (05.12.2026) and M3.2 food
tutorial hint (06.12.2026) and M3.3 radial menu (17.12.2026) and M3.4 matches flag (17.12.2026) done.
M3 cleanup pass done (17.12.2026).
 
## Done
 
- M0 (17.10.2026): git cleanup, mouse capture, interact and inventory input actions.
- Player state machine: Idle, Walking, Jump, CrouchIdle, CrouchWalk, Running.
- Health and Stamina with signals + setters. HUD in Main (tested).
- FearDamage and the Kitchen trigger (tested).
- DamageOverlay: red blotches, fade with a Tween (tested).
- M1.1 jump zones (13.11.2026): JumpZone (Area3D) counts zones with
  player.jump_zone_count. can_jump() needs a zone and 20% stamina.
  Each jump costs 20%. Free jump is off.
- Stamina regen changes (13.11.2026): standing 10/s, walking 5/s,
  no regen while running or jumping, 1 s delay after landing.
- M1.3 refactor (15.11.2026): helpers in PlayerController, states use them,
  tabs everywhere, folders renamed.
- M1.2 crouch camera (17.11.2026): signal crouch_changed, Tween moves the
  pivot from 1.65 to 0.5, max_limit_x 20 -> 25 while crouching.
  SpringArm3D: sphere radius 0.1, spring length 1.0.
- M1.4 stamina delay after running (20.11.2026): regen_delay_after_run = 1.0.
  While running, _regen_delay_left is reset every frame.
- M1 is complete.
- M2.1 interaction detection and prompt (24.11.2026, tested):
  - Camera tree:
    CameraController (SpringArm3D, root of camera_controller.tscn)
    └── CameraRig (Node3D)
        └── Camera3D (position X = 0.5, shoulder camera)
            └── RayCast3D (interaction_detector.gd, Target Position Z = -2.2)
                └── TargetHighlighter (Node, target_highlighter.gd)
  - CameraRig exists because SpringArm3D overwrites the position of its
    DIRECT children.
  - InteractionDetector: add_exception(owner.player), only group
    "interactable", signal target_changed(target), adds itself to group
    "interaction_detector".
  - ui/interaction_prompt/: CanvasLayer + Label "[E]", finds the detector
    by group after one frame. In Main.
  - target_highlighter.gd: material_overlay (highlight_material.tres).
- M2.2 base interactable (26.11.2026, tested, no errors):
  - interactables/interactable.gd: class_name Interactable,
    extends StaticBody3D. add_to_group("interactable") in _ready().
    signal interacted. interact() emits it and calls _on_interact().
    Child scripts override _on_interact().
  - interactables/test_box.tscn (test only).
  - Detector: _unhandled_input() calls current_target.interact()
    on action "interact", only if current_target is Interactable.
- M2.3 note pickup (29.11.2026, tested, no errors):
  - interactables/note/note_data.gd: class_name NoteData (Resource):
    id (StringName), title, text (@export_multiline).
  - Test notes: interactables/note/note_test_1.tres, note_test_2.tres.
  - autoload/game_state.gd, autoload name GameState (no class_name):
    signal note_collected(note), var notes: Array[NoteData],
    add_note() (skips duplicates by id), has_note(id).
  - interactables/note/note.gd + note.tscn: class_name Note extends
    Interactable, @export data: NoteData. _on_interact() calls
    GameState.add_note(data), then queue_free().
  - Bug fixed: after queue_free() the "[E]" stayed and E gave an error,
    because current_target still pointed to the freed note.
    Fix: detector uses _set_target(). It connects to the target's
    tree_exiting signal (disconnects from the old one), and
    _on_target_tree_exiting() calls _set_target(null).
- M2.4 pages viewer (01.12.2026, tested, no errors, blur checked):
  - ui/pages_viewer/pages_viewer.tscn + pages_viewer.gd
    (class_name PagesViewer extends CanvasLayer, Layer 10):
    PagesViewer (CanvasLayer)
    └── Root (Control, Full Rect)
        ├── Dim (ColorRect, black, alpha 0.6, Full Rect)
        └── Center (CenterContainer, Full Rect)
            └── Paper (ColorRect, #d9cfb8, min size 640 x 820)
                └── TextArea (Control, Full Rect, offsets 60)
                    ├── Blur (ColorRect, ShaderMaterial blur.gdshader)
                    └── Margin (MarginContainer, margins 24)
                        └── VBox (VBoxContainer)
                            ├── TitleLabel (Label, size 28)
                            └── TextLabel (Label, size 22, autowrap Word
                                (Smart), Expand Fill, min width 472)
  - shaders/blur.gdshader: hint_screen_texture + filter_linear_mipmap,
    textureLod(blur_amount 2.5), mixed with tint (white, alpha 0.45).
  - API: open_note(note), close(), is_open(). Hidden in _ready().
  - _input(): when visible, Escape (ui_cancel) closes, E (interact) is
    marked as handled so the detector does not get it.
  - Opens on GameState.note_collected (kept on purpose, decided in M2.5).
  - Fixed warning: autowrap Label needs a custom minimum width
    (640 - 60*2 - 24*2 = 472). Update it if paper size or margins change.
- M2.5 journal (03.12.2026, tested, works):
  - ui/journal/journal.tscn + journal.gd (class_name Journal extends
    CanvasLayer, Layer 9, below the viewer):
    Journal (CanvasLayer)
    └── Root (Control, Full Rect)
        ├── Dim (ColorRect, black, alpha 0.6, Full Rect)
        └── CenterContainer (Full Rect)
            └── Panel (PanelContainer, min size 500 x 600)
                └── Margin (MarginContainer, margins 24)
                    └── VBox (VBoxContainer)
                        ├── TitleLabel (Label "Journal", size 28)
                        └── NoteList (ItemList, size 22, vertical Expand)
  - API: open(), close(), toggle(), is_open(). @export pages_viewer
    (assigned in Main). Hidden in _ready().
  - open() refills the list from GameState.notes (row index = note index),
    shows the mouse, selects row 0, grab_focus(). close() captures the mouse.
  - _input(): returns at once if the viewer is open. Tab (inventory)
    toggles, Escape closes, E is blocked while open.
  - item_activated (double-click or Enter) calls pages_viewer.open_note().
    Escape in the viewer goes back to the journal (layers, no extra code).
  - Bug fixed: a click captured the mouse (camera_controller.gd _input,
    action mouse_captured). Fix: journal and viewer add_to_group("blocking_ui");
    camera has _is_ui_open() and skips capture while one is open.
- M2.6 pause rules (05.12.2026, tested, works). M2 is complete.
  - GameState.is_blocking_ui_open(): loops over group "blocking_ui",
    returns true if any node is_open(). One shared check.
  - PlayerController: _input() returns while a UI is open (no crouch).
    _physics_process(): movement_input = Vector2.ZERO and
    update_stamina() is skipped while a UI is open. Gravity and
    move_and_slide() still run. wants_to_jump() also checks the UI.
  - FearDamage: _process() sets timer.paused = GameState.is_blocking_ui_open().
    The timer keeps its time left and continues after closing.
  - The whole tree is NOT paused, so audio keeps playing.
- M3.1 food pickup (05.12.2026, tested, works with 3 food items):
  - GameState: signal food_changed(amount), var food: int with a setter
    (max(0, value), emit only on change, prints "Food: N"),
    add_food(amount = 1) does food += amount (goes through the setter).
  - interactables/food/food.gd: class_name Food extends Interactable,
    @export amount: int = 1. _on_interact(): GameState.add_food(amount),
    then queue_free().
  - interactables/food/food.tscn: Food (StaticBody3D) with MeshInstance3D
    (BoxMesh 0.2 x 0.15 x 0.2, orange greybox) and CollisionShape3D.
- M3.2 food tutorial hint (06.12.2026, tested, works):
  - ui/tutorial_hint/tutorial_hint.tscn + tutorial_hint.gd
    (class_name TutorialHint extends CanvasLayer, Layer 5, in Main):
    TutorialHint (CanvasLayer)
    └── Margin (MarginContainer, Full Rect, Mouse Filter Ignore,
        margin bottom 160)
        └── HintLabel (Label, size 24, Center / Bottom, black outline 6)
  - show_hint(text): Tween chain on modulate:a: fade in (fade_time 0.5),
    tween_interval(show_time 4.0), fade out. Kills the old tween first.
  - Listens to GameState.food_changed. One-time flag _food_hint_shown;
    skips amount <= 0. Text: "You picked up food. Hold Q to eat it."
  - Does NOT join "blocking_ui": the game keeps running.
- M3.3 radial menu (17.12.2026, tested, works). ui/radial_menu/:
  RadialMenu (CanvasLayer, Layer 8, in Main, group "blocking_ui",
  @export player) > Dim (ColorRect) > Wheel (Control, Center, wheel.gd,
  class_name RadialWheel) > FoodLabel + FoodCount (Labels).
  - Hold Q (action radial_menu) opens: mouse VISIBLE + warp_mouse to center.
    Release closes: mouse CAPTURED. Does not open if another UI is open.
  - Wheel: _draw() circles + 4 lines (+45 deg), sector from
    wrapi(roundi(offset.angle() / sector_size), 0, 4); -1 = inside the
    small circle. Highlight = thick draw_arc. FOOD_SECTOR = 3 (top).
  - Left click on Food: player.health += 20 (setter clamps), food -= 1,
    count updates, menu stays open. E is blocked while open.
  - Journal: Tab does not open while another blocking UI is open.
- M3.4 matches flag (17.12.2026, tested with the Remote tab, works).
  GameState: signal matches_changed(has_matches: bool), var has_matches:
  bool = false with a setter (no max(); return if unchanged; emit +
  print "Has matches: X"). Used in M7 (matches pickup sets it, candle
  and torch check it) and saved in M8.
- M3 cleanup pass (17.12.2026, tested, works): camera_controller.gd
  _is_ui_open() removed (calls GameState.is_blocking_ui_open() directly),
  type hints added (mouse_acceleration, joystick_direction,
  rotate_from_vector -> void). radial_menu.gd: new _is_left_click(event).
  wheel.gd: comment that FOOD_SECTOR = 3 is only true for 4 sectors.
  tutorial_hint.gd was not reviewed in this pass (clean in M3.2).
  Bug found and fixed in the pass: "_is_left_click" without "(event)" is
  a Callable, always true, so every mouse move ate 1 food.
- M4.1 door (23.12.2026, the person reports it works, on Godot 4.8):
  Amnesia: The Bunker style. Hold LMB on the door and move the mouse to swing it.
  - interactables/door/door.tscn: Door (AnimatableBody3D, door.gd, origin
    = hinge) > MeshInstance3D + CollisionShape3D, both 1.0 x 2.1 x 0.1 at
    Position (0.5, 1.05, 0).
  - door.gd: class_name Door extends Interactable. @export is_locked,
    max_angle_degrees (90-180, default 120), push_strength 0.5 (degrees per
    pixel), max_speed 300, friction 400, grab_distance 2.5.
  - start_grab(grabber): locked -> prints "Door is locked". Else saves the
    grabber, finds the side with dot (_side = 1 or -1), sets
    GameState.is_grabbing_door = true.
  - _input(): mouse left/right adds to _mouse_push, LMB released -> _release().
  - _physics_process(): holding = speed from the mouse; released = friction
    slows the door. Angle clamped 0..max. Lets go if the player is too far
    or a blocking UI opens.
  - Input action grab = LMB. interaction_detector.gd calls start_grab().
    camera_controller.gd does not turn while is_grabbing_door is true.
  - Bug fixed on the way: the door spun around its middle, because the mesh
    was centered on the origin. The origin must be the hinge.
- M4.2 key (23.12.2026, the person reports it works; commit "key pickup and use"):
  - interactables/door_key/door_key.tscn: DoorKey (StaticBody3D) >
    MeshInstance3D (BoxMesh 0.2 x 0.05 x 0.08, yellow) + CollisionShape3D
    (box 0.3 x 0.2 x 0.2, bigger than the mesh so it is easy to aim at).
  - door_key.gd: class_name DoorKey extends Interactable, @export door: Door.
    _on_interact(): no door -> push_warning, the key stays. Else
    door.unlock(), then queue_free().
  - door.gd: new unlock(): is_locked = false, prints "Door unlocked: <name>".
  - main.tscn: DoorKey opens Doors/Door2 (is_locked = true). Test objects
    are now grouped under the nodes notes, Foods, Doors, PagesViewer.
  - In the repo, the door mesh and collision are at Position (0.5, 0, 0),
    and both doors in main.tscn are scaled by 1.235.
- M4.3 torch (24.12.2026, the person reports it works):
  - interactables/torch/torch.tscn: Torch (Node3D, torch.gd) >
    Handle (MeshInstance3D, brown cylinder), Flame (MeshInstance3D, orange
    sphere with emission, Y 0.28), OmniLight3D (Y 0.3, orange, energy 2,
    range 4).
  - torch.gd: class_name Torch extends Node3D. @export is_lit with a setter
    (saves the value, calls _update_look()). _update_look() returns if
    not is_node_ready(), else shows/hides Flame and OmniLight3D.
  - @export door: Door. In _ready(): if a door is set,
    is_lit = not door.is_locked, and door.unlocked is connected to
    _on_door_unlocked() (is_lit = true). No door: the Is Lit checkbox is used.
  - door.gd: new signal unlocked, sent at the end of unlock().
  - main.tscn: Torches/Torch (-0.25, 2, 1) -> Doors/Door, and
    Torches/Torch2 (5.5, 2, 1) -> Doors/Door2.
- M4.4 door sound and prompt fix (27.12.2026, the person reports it works):
  - door.tscn: new child UnlockSound (AudioStreamPlayer3D, door_unlock.wav).
    door.gd: unlock_sound.play() in unlock(), before unlocked.emit().
  - The key has no own sound (decided 24.12.2026: the door sound is enough).
    autoload/sfx.tscn + sfx.gd (autoload Sfx, play_pickup()) stays for
    food and notes in M9. Sounds are in audio/ (placeholders, made by code).
  - interaction_prompt.gd: "[LMB]" for a Door, "[E]" for everything else.
- Movement tuning (27.12.2026, the person reports it works great):
  - Bug: long sliding after a sharp turn. accelerate() only added the new
    direction to the old speed. Now it uses move_toward(target_velocity,
    acceleration * delta). A 90 degree turn: 3.0 s -> 0.2 s (walking).
  - PlayerController, group Movement: walk_speed 1.8, run_speed 3.7,
    crouch_speed 1.3, acceleration 12. The static speeds and stop_force in
    the state files are removed. Idle states: brake(player.acceleration, delta).
  - Running animation plays at 0.8 speed (3.7 / 4.6), so the feet do not slide.
- M4.5 greybox corridor and final M4 test (27.12.2026, the person reports it
  works). M4 is complete.
  - levels/corridor/corridor.tscn (at 0, 0, 0 in main.tscn): Corridor (Node3D) >
    Floor, WallLeft (+X), WallRight (-X), WallStart (-Z), WallEnd (+Z) (CSGBox3D
    with Use Collision; door holes are child boxes with Subtraction),
    Doors (Node3D), Torches (Node3D), LivingRoomKey.
  - Doors, scale 1, they open out of the corridor: EntryHallDoor (near left),
    LivingRoomDoor (far left), KitchenDoor (near right, the only open one),
    BedroomDoor (far right), FinalDoor (far end).
  - KitchenTorch1 and KitchenTorch2 -> KitchenDoor, LivingRoomTorch and
    LivingRoomKey -> LivingRoomDoor.
  - The parents Doors and Torches must be Node3D: a plain Node breaks the
    position chain, and the children do not move with the corridor.
  - main.tscn has only the player, UI, light and corridor. The old rooms with
    notes, food, fear trigger and jump zone are in levels/test_level.tscn (F6).
  - door.gd: _on_interact() is empty (pass), so E does nothing on a door.
    Without it, the parent version prints "Interacted with: ...".
- M5.1a empty Entry Hall (28.12.2026, the person reports it works):
  levels/entry_hall/entry_hall.tscn, in Main at (1.7, 0, -3). The origin is on
  the floor in the middle of the doorway. The corridor wall is the 4th wall.
  All five corridor doors are locked. EntryHallKey opens EntryHallDoor.
- M5.1b carry the key (29.12.2026, the person reports it is finished):
  - Goal: pickup saves the key id in GameState.held_key. LMB on the door with
    the same key_id unlocks it. Replaces "pickup unlocks the door at once".
  - Code (commit 11c3898, read on 29.12.2026): DoorKey and Door have
    @export key_id. GameState.held_key (setter, signal held_key_changed).
    door.gd: _try_held_key() clears held_key and calls unlock().
  - Key ids: entry_hall, kitchen, living_room, bedroom, final.
- M5.1c key cell (29.12.2026, the person reports it works; on GitHub,
  reviewed on 29.12.2026, no bugs found):
  - KeyLabel under Wheel. Bottom sector: KEY_SECTOR = 1.
  - GameState.key_in_hand: true after a click on the Key cell. A change of
    held_key sets it to false.
  - A door opens only with key_in_hand and the same key_id.
  - Cell text: "No key", "Key", "Key (in hand)".
- M5.1d key in the right hand + icon (the person reports on 02.01.2027 that
  everything works; on GitHub, reviewed, commit "Key in the right hand"):
  - GameState: signal key_in_hand_changed(in_hand), key_in_hand has a setter.
  - player/character/erika.tscn: Skeleton3D > RightHand (BoneAttachment3D,
    bone mixamorig_RightHand) > HeldKey (MeshInstance3D, yellow box
    0.14 x 0.02 x 0.04, held_key.gd). The position was adjusted in
    player.tscn: about (0.033, 0.082, 0.036).
  - ui/key_icon/: KeyIcon (CanvasLayer, key_icon.gd) > Margin
    (MarginContainer, Mouse Filter Ignore) > IconLabel ("KEY"). In Main.
  - held_key.gd shows or hides the key on key_in_hand_changed.
  - The key goes to the hand only after the player chooses it in the radial
    menu (decided 02.01.2027).
- M5.1e step 1, rattle (02.01.2027, works, on GitHub, reviewed, commit
  "Use the key"):
  - door.gd: _rattle() (Tween on rotation:y, +-1.5 degrees, 3 times, 0.28 s,
    physics process). Called from _try_held_key() when the key is wrong or
    not in hand. It does not restart while it is running.
  - door.tscn: RattleSound (AudioStreamPlayer3D, audio/door_rattle.wav,
    placeholder made by code).
  - Key icon changed: key_icon.gd listens to held_key_changed. "KEY" fades in
    at the center on pickup, stays 2 s, fades out (modulate.a on Margin).
## In progress

- M5.1e, use the key. Next: step 2, the key moves into the lock and turns.
## Known bugs
 
- No floor outside the corridor doors yet (the rooms come in M5).
- Future risk (M5.1f): picking up a second key replaces held_key, and the
  first key is already deleted. The room order prevents this now.
- Low objects (lower than about 1 m) can be reached only while crouching:
  the ray is 2.2 m and starts at the camera, behind the player (measured in
  a copy, 27.12.2026). Decide in M5 if it is OK (longer ray, or tables).
- The door can push the player when it swings into them. Watch it in M5.
- Future risk (M5.5): if a door is deleted while it is held,
  GameState.is_grabbing_door stays true and the camera stays locked.
- StateMachine is_log_enabled is on (turn off in M10).
- stop_fear_damage() not used yet (needed in M7 ending and M8 lose condition).
- Cannot jump while running (must release Shift first). Fine for now.
- GameState prints "Notes collected" and "Food: N" (debug prints, remove in M10).
- Future risk: min_stamina_to_run (25) exists in PlayerController, but the
  Running state only checks stamina <= 0. Check the feel in playtests.
- Future risk: with the shoulder camera (X = 0.5), the camera can go into
  a wall on the right side. Check in M5 in the real rooms.
- Future risk: ray reach gets a bit longer when the spring arm is short.
  Fine for now.
- Future risk (M8): _food_hint_shown lives only in TutorialHint. After a
  load, the hint could show again. Save it (or move it to GameState) in M8.
- Long notes may not fit on the paper (no scrolling). Add it only if a real
  note is too long.
- Future risk (M8): GameState.notes holds NoteData resources. Saving will
  need to store note ids, not the resources.
## Technical decisions
 
- Slower running at low stamina: rejected. GDD unchanged.
- Food: radial menu (BioShock style), hold Q.
- Ending: no second key. Opening the final door is the "key". Door ~35 degrees,
  white 3-5 s, camera turns 180 degrees, fade to black within 10 s.
- Fear damage: starts in the Kitchen, none in the Entry Hall, pauses with journal/pages viewer.
- Health/Stamina: signals + setters (clamp in setter, emit only on change).
  Same pattern for is_crouching.
- Stamina regen delay: one timer (_regen_delay_left).
- Camera: SpringArm3D pivot. Crouch lowers the pivot, not the spring length.
- If a room is small, spring length 1.0 may need tuning in M5.
- HUD in Main scene, listens to player signals.
- DamageOverlay: CanvasLayer in Main (below HUD), ColorRect with ShaderMaterial.
  flash(intensity), set_permanent_strength(value). remap(2..5 -> 0.5..1.0).
- Screamer later (M6): flash(1.0) and set_permanent_strength(...).
- Plan: greybox first, art in M9. Feature freeze after M8.
- Bookshelf push (M6) is a scripted push, not physics.
- Folder rule: put a file next to the thing it belongs to.
- Jump zones: levels/jump_zone/. Counter, not true/false. One in the Entry Hall,
  one in the Kitchen (fallen chair). Obstacles at most 0.5 m high.
- Interaction code: player/interaction/. Prompt UI: ui/interaction_prompt/.
- Detector does not know the UI or the highlight; they listen to target_changed.
- Detector stays inside camera_controller.tscn (owner.player works only there).
- Highlight uses material_overlay, original material never changes.
- Every interactable extends Interactable (StaticBody3D root, mesh and
  collision as children). Behavior goes in _on_interact().
- E input uses _unhandled_input(), so UI (journal, viewer) can block it later.
- A node reference to an object that can be deleted must handle "gone":
  use tree_exiting (still valid) or is_instance_valid().
- Notes: one NoteData .tres per note. Collected notes live in GameState (autoload).
- Rename files only in the Godot FileSystem dock (Windows: Name -> name_tmp -> name).
- Puzzle healing +10 Health: confirmed.
- Cutscene limit: 15 s; the ending may use up to 20 s.
- Note #4 ends: "The door is the only way out. Don't wait. If you stay still, it never leaves you."
- After the credits: end menu, Play again / Quit.
- Pages viewer: always in the scene, shown and hidden with visible (not
  created on every pickup). UI that blocks E uses _input() +
  set_input_as_handled().
- Greybox paper is a ColorRect; swap for a crumpled paper texture in M9.
- UI that must block the game (journal, viewer) joins group "blocking_ui"
  and has is_open(). Other code asks GameState.is_blocking_ui_open()
  (camera, player, fear damage). A future pause menu (M8) only joins the group.
- Radial menu (06.12.2026): joins "blocking_ui" (movement, stamina, fear,
  camera stop while open). Q held: mouse VISIBLE + moved to center, the
  angle from center picks a sector. Q released: close + mouse CAPTURED.
  Eating needs a click (release alone never eats). Action: radial_menu = Q.
  16.12.2026: no portion stack. Food cell shows the count; each left click
  eats 1 portion (+20 HP), menu stays open. GDD 9 updated.
  Journal Tab does not open while another blocking UI is open.
- Doors (21.12.2026): Amnesia: The Bunker style direct manipulation, hold
  LMB + mouse (scripted, not physics). No Tween, no E toggle. Each door has
  max_angle_degrees 90-180. E does not open doors. Ending door (35 deg)
  may be scripted in M7 with AnimationPlayer.
- Keys (23.12.2026): picking up a key unlocks its door at once (no inventory,
  no "has key" flag). The key calls unlock() on the door. Class name DoorKey.
- New key system (28.12.2026, replaces "unlocks at once"; GDD 4.2): the game
  starts in the corridor, all doors locked, 5 keys. Pick up -> choose in the
  radial menu -> key in the right hand + icon -> LMB on the door -> torches
  light. Unlocked doors stay open. A lit torch = "unlocked", not "go here".
- Torches (24.12.2026): the door does not know its torches. It sends the
  signal unlocked, and each torch listens to its own door. A torch reads
  door.is_locked at the start, because an open door never sends the signal.
  Torch is a Node3D, not an Interactable, so it shows no "[E]". In M7 the
  player lights a torch with matches; decide then how to add E.
  Do not put a torch inside a Door node (it would swing with the door).
- A key and its door share a key_id (28.12.2026), so they can be in
  different scenes. Finished rooms stay open until the end of the game.
- Pausing (M2.6): no get_tree().paused (it would stop audio). Each system
  checks the shared function; timers use Timer.paused, not stop().
- Journal is Layer 9, viewer Layer 10 (viewer always on top).
- Note pickup (01.12.2026): the pages viewer still opens at once, AND the
  note goes into the journal. The journal (Tab) is for rereading.
- Food (M3.1): a plain int counter in GameState, no capacity limit, same
  setter + signal pattern as Health. No data resource needed.
- Tutorial hints (M3.2): one reusable TutorialHint UI with show_hint(text).
  Non-blocking (no pause, no key press needed). The M5.1 Space hint
  reuses show_hint().
- Cleanup and refactor rules (05.12.2026):
  - Keep one test level for trying new features. Do not put test objects
    in real rooms. Delete a test file when nothing uses it any more.
  - Test notes (note_test_*.tres) are replaced by real notes in M5.
    Debug prints and logs are removed in M10.
  - Short cleanup pass at the end of each milestone (like M1.3): names,
    unused code, folders. Never in the middle of a feature or while a
    bug is open. Commit before, test after.
  - Refactor when: the same code is copied a third time, a file is hard
    to read, or a new feature does not fit the current structure.
  - Big structure change: M5.5 (one scene per room). After M8 (feature
    freeze): bug fixes only, no big refactors.
- Main hall (25.12.2026): a straight corridor, two doors left, two right,
  the final door at the far end. The ending moves there from the Bedroom.
  Suggested doors: Entry Hall + Living Room left, Kitchen + Bedroom right.
- Sounds (24.12.2026): a sound lives on a node that stays. A deleted object
  uses the autoload Sfx. A parent calls play() on its own child directly.
- Movement speeds (27.12.2026): do not change them until the end of M6.
  If a speed changes, change the animation speed too.
- Key feedback (02.01.2027, minimize hints): the "KEY" icon shows only for a
  few seconds after a pickup. The key is in the hand only after choosing it in
  the radial menu, which is also where the player checks what they carry.
  With a straight camera the hand is just below the screen (accepted).
## Open questions
 
1. Main menu / pause menu: decide in M8.
2. After the final door: does the Screamer still follow the player? (sequel hook)
3. Which puzzles give +10 Health? Decide in M5.
4. Confirm the changes above are pasted into the GDD.
5. roadmap.md M7.2 says "note #3 under the bed". GDD says Note #3 is in the
   Living Room, Key #3 under the mattress, Note #4 on the door after the
   candle is lit. Fix M7.2 before M7.
## Concepts learned / need practice
 
- Learned: shader basics, hash/value_noise/fbm (idea level), mix/lerp, smoothstep,
  clamp, signals, @onready, $Node, Tween, remap, material vs shader,
  Area3D body_entered/body_exited, counter vs flag, helper functions,
  limit_length, pivot and sin() for camera height, connecting a signal in code,
  @export node reference, a timer reset every frame, RayCast3D, groups,
  class_name, owner, SpringArm3D moves direct children, CanvasLayer,
  find_children, material_overlay, is_instance_valid,
  inheritance (extends a script), override, "is" check, _unhandled_input,
  custom Resource, autoload, @export_multiline, queue_free,
  freed instance, tree_exiting signal, Control draw order (lower in tree =
  on top), CenterContainer + custom minimum size, MarginContainer,
  VBoxContainer, anchors Full Rect + offsets, Label autowrap min width,
  screen texture + mipmaps blur (textureLod), _input vs _unhandled_input,
  ItemList + item_activated, CanvasLayer layer order, Input.mouse_mode,
  groups as a shared rule ("duck typing": any node with is_open()),
  Timer.paused vs stop() (paused keeps the time left, stop() resets it),
  zero input instead of a pause flag (states brake by themselves),
  modulate.a for fading, Tween chain + tween_interval, tween.kill(),
  one-time bool flag, bool flag with a setter (no clamp needed),
  function call f(x) vs Callable f (a Callable is always true in an if),
  read the git diff first when a bug starts right after a change.
- Used in M4.2: @export reference from one object to another in the level
  (set in main.tscn, not in door_key.tscn), a method that changes its own
  state (door.unlock() instead of door.is_locked = false).
- Used in M4.3: setter vs regular variable, is_node_ready(), a custom signal
  (declare, connect, emit), one object listens to another, emission,
  OmniLight3D. Explained in detail on request; the check questions are
  not answered yet, so understanding is not confirmed.
- Used in M4.4: AudioStreamPlayer3D vs AudioStreamPlayer, autoload scene vs
  script, speed vs acceleration, move_toward with a target velocity,
  custom_speed in AnimationPlayer.play(). CSG Operation (Union, Subtraction,
  Intersection) was explained for the corridor.
- Used in M4.5: CSG holes (depth, width and height on different axes), hinge
  position from the hole edges, Node vs Node3D as a parent, an empty override
  with pass, why a parent class should not know its child classes.
- Seen in M4.1: AnimatableBody3D, origin as hinge, super._ready(), direct
  manipulation, velocity + friction, move_toward, Euler, global_basis,
  Quaternion (idea only), "is" for type checks.
- Needs practice: dot product. Tables and text did not help. An interactive
  picture was made (dot = length of a shadow):
  https://claude.ai/artifact/NqQArHiZXtDDePKVvkvxyx
  Not confirmed yet that it is clear.
- Practice: change one shader number at a time and predict the result;
  debug a shader by showing a variable as gray.
- Open check questions (not answered yet):
  1. What does Vector2(1, 0).angle() return?
  2. Why is the ray 2.2 m when the player reaches only about 2 m?
  3. Why do we wait one frame (await get_tree().process_frame) in the prompt?
  4. Why check "current_target is Interactable" before interact()?
  5. Why tree_exiting and not tree_exited?
  6. Why does the viewer use _input and not _unhandled_input?
  7. What do you see if Blur is moved below Margin in the Scene tree?
  8. Why does the journal _input() return at once when the viewer is open?
  9. Why can _is_ui_open() call is_open() on two different node types?
  10. One food has amount = 2. After all three pickups, what does Output print last?
  11. If you remove the line _food_hint_shown = true, what happens on the
      2nd and 3rd food pickup?
  12. With 8 sectors, how many degrees apart are the lines?
  13. offset (30, 20) -> which sector? Health 90, 2 clicks -> Health and food used?
  14. Why check is_blocking_ui_open() before the radial menu opens?
  15. Why does a bool need no max()? If has_matches = true is set two
      times, how many Output lines appear?
  16. After the cleanup, what happens if you press mouse_captured while
      the radial menu is open? Why?
  17. Door at 0 degrees: why does dot not change when you move only sideways?
  18. You stand behind the door (_side = -1) and move the mouse 4 px left.
      How much does _angle change? Bigger or smaller?
  19. current_target is a Food. What are "is Door" and "is Interactable"?
  20. Why does "[E]" disappear after the key is deleted?
  21. You add a second key and a second locked door. Do you need new code?
  22. In the is_lit setter, _update_look() comes before is_lit = value. The
      torch is dark and you set is_lit = true. What do you see?
  23. What must happen on the screen when health changes?
  24. The game is running and you turn Is Lit on in the Remote tab. Is
      is_node_ready() true or false?
  25. You want two torches beside Door2. What do you do? New code?
  26. M4.4 sound on unlock: what changes, the signal line, the emit() line,
      or only the list of listeners?
  27. unlock() is called two times on one door. How many sounds, and why?
  28. Why must the autoload be sfx.tscn and not only sfx.gd?
  29. What goes wrong in the prompt without the else: part?
  30. A hole is 2.2 m high, at Y = -0.5 in a wall with its center at Y = 1.5.
      How high is the top of the hole above the floor?
  31. M5.1c: why does key_in_hand become false after you unlock the door?
      Which line does it? (Explained on 29.12.2026, not confirmed yet.)
  32. M5.1d: why does held_key.gd connect to a signal and not check
      key_in_hand in _process()?
  33. M5.1e: in _rattle(), you change "for i in 3" to "for i in 1". How long
      is the rattle now?
- Used in M5.1e: Tween as a list of moves, for loop, "a and b" stops at a
  false a (null check before is_running()). Explained on request.
- Used in M5.1d: BoneAttachment3D (follows one bone), a 3D node in the world
  vs a CanvasLayer on the screen, two listeners on one signal.
- Learning style: small interactive visuals and numeric examples help. If "I don't understand",
  give the big picture first (what and why), then ask which part is unclear.
## Next task

M5.1e step 2: the key moves into the lock and turns (scripted, no arm
animation). Then the door unlocks (GDD 4.2).
Step 3 after that: matching signs on keys and doors.
