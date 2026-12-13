# Godot Platformer

A small 2D pixel-art platformer built with Godot 4, made while learning
from HeartBeast's Godot platformer tutorials. It opens on a start menu, then
plays two levels that share one world template, with a fade between scenes.

## Features

- **Start menu:** the game opens on `start_menu.tscn`, a centred menu with
  **Start Game** and **Quit** buttons. **Start Game** has keyboard focus when
  the menu opens. Pressing it loads `level_one.tscn` and fades it in from
  black; **Quit** closes the game.
- **Smooth movement:** the player accelerates and decelerates instead of
  starting and stopping instantly. Ground friction, air resistance, and air
  acceleration are tuned separately, so moving and stopping in mid-air can
  feel different from doing it on the ground.
- **Variable jump height:** tap jump for a short hop, hold it for a full jump.
  Releasing jump early cuts the upward speed to half the jump velocity.
- **Coyote time:** for a short moment (0.05 s) after running off a ledge,
  the player can still jump.
- **Double jump:** press jump again while in the air for one extra full-height
  jump. It recharges as soon as the player lands.
- **Wall jump:** press jump while touching a wall (and not standing on the
  floor) to kick off it, away from the wall. Wall jumps don't use up the
  double jump, so you can chain them between walls.
- **Swappable movement presets:** all movement values (speed, acceleration,
  friction, jump velocity, gravity scale, air resistance, air acceleration)
  live in a `PlayerMovementData` resource, so you can change the feel without
  touching code. See [Tuning movement](#tuning-movement).
- **Slopes:** the player keeps a constant speed on slopes up to 50° and snaps
  to the floor going downhill instead of bouncing off. On the player instance
  in `world.tscn`, `floor_constant_speed` is on and `floor_snap_length` is 2.
  `floor_max_angle` (50°) is set on the player scene. Both levels inherit
  that player instance.
- **Animated cat character:** idle, run, jump, double-jump, and wall-cling
  animations, with the sprite flipping to face the direction of movement.
- **Spikes and respawning:** touching spikes sends the player back to where
  they started in the current level. Each spike is a `spikes.tscn` instance
  containing a `hazard_area.tscn`, an `Area2D` on the **HazardArea** physics
  layer. The player's `HazardDetection` area watches only that layer, so any
  shape you add to a hazard area becomes deadly. See
  [Physics layers](#physics-layers).
- **Gems and level completion:** each level scatters its own animated gems.
  Level one has five; level two has nine. Each gem is a `Gem.tscn` instance:
  an `Area2D` in the `Gems` group that only detects the **Player** layer.
  Touch a gem to collect it. When the last gem still in the current scene is
  collected, it emits `Events.level_completed`. `world.gd` shows a
  "Level Completed!" overlay and pauses the game. The count is whatever is in
  the `Gems` group, so extra `Gem.tscn` instances in a level scene are picked
  up automatically.
- **Two levels from one template:** `world.tscn` is the shared level: the
  player, an empty tilemap, and the completion overlay, with `world.gd`
  attached. `level_one.tscn` and `level_two.tscn` inherit that scene and add
  their own player start, painted tiles, spikes, and gems. The start menu
  loads level one. Its **Next Level** export points at `level_two.tscn`.
  Level two leaves **Next Level** empty, so finishing it keeps the overlay up
  and the game paused. See [Levels](#levels).
- **Fade between scenes:** `LevelTransition` is an autoloaded `CanvasLayer`
  that stays in the tree across scene changes. It plays a 0.5 s fade to black
  and back. Its process mode is **Always**, so the fade still runs while the
  tree is paused. After the fade-out, `world.gd` unpauses, loads **Next Level**,
  and fades back in. The start menu uses only the fade-in when it loads level
  one. The fade's `ColorRect` covers the whole screen on canvas layer 10, so
  its **Mouse Filter** is set to **Ignore**. Otherwise it would swallow clicks
  meant for the menu buttons, even while fully transparent.
- **Signal bus:** `Events.gd` is an autoload that holds game-wide signals
  (currently just `level_completed`), so scenes can talk to each other without
  holding direct references.
- **Following camera:** a smoothed `Camera2D` on the player keeps them in
  view as they climb the tall walls of the level.
- **Tilemap levels:** the terrain comes from `level_tile_map.tscn`, a `TileMap`
  instanced by `world.tscn`. The tileset is built from the Kenney tiles in
  `Tiles/`. Its physics layer is **World**, so painted tiles collide with the
  player. Solid tiles use a 16×16 box; some tiles use a sloped collision
  polygon. The tileset also has an autotile terrain named `Autotile`. The map
  has two layers, **Base** and **Slope**. Painted cells live on the level
  scenes, on the **Base** layer: level two paints the inherited `LevelTileMap`,
  and level one paints a second instance of the same scene, `LevelTileMap2`.
- **Pixel-perfect display:** renders at 320×180 and scales up to a 1280×720
  window with nearest-neighbour filtering.

## Controls

### In game

| Action      | Key                                    |
| ----------- | -------------------------------------- |
| Move left   | A or Left arrow                        |
| Move right  | D or Right arrow                       |
| Jump        | Space                                  |
| Double jump | Jump again while in the air            |
| Wall jump   | Jump while touching a wall in the air  |

The player reads three custom input actions, `move_left`, `move_right`, and
`jump`, defined under **Project → Project Settings → Input Map**. The letter
keys are bound by physical key position, so on a non-QWERTY layout use the
keys in the A and D positions. Enter doesn't jump, and there are no gamepad
bindings yet. To rebind a control, add or change events on those actions in
the Input Map; `player.gd` doesn't need to change.

### Start menu

| Action               | Key                       |
| -------------------- | ------------------------- |
| Move between buttons | Up/Down arrows or W/S     |
| Press button         | Enter or Space, or click  |

The menu uses Godot's built-in `ui_*` actions, so it doesn't depend on the
in-game bindings above.

## Tuning movement

The player's movement settings come from a `PlayerMovementData` resource.
Three presets are included:

| Property           | Default | Fast  | Slow  |
| ------------------ | ------- | ----- | ----- |
| `speed`            | 100     | 120   | 50    |
| `acceleration`     | 800     | 1000  | 200   |
| `friction`         | 1000    | 1000  | 1000  |
| `jump_velocity`    | -300    | -500  | -200  |
| `gravity_scale`    | 1.0     | 1.0   | 0.5   |
| `air_resistance`   | 200     | 200   | 1000  |
| `air_acceleration` | 600     | 600   | 600   |

`speed` and `jump_velocity` also set the wall jump: the player is pushed
away from the wall at `speed` and upward at `jump_velocity`.

To switch presets, open `player.tscn`, select the **Player** node, and drag
a different `.tres` file onto **Movement Data** in the Inspector.

To make your own preset, right-click in the FileSystem dock, choose
**Create New → Resource…**, pick `PlayerMovementData`, and change its values
in the Inspector.

## Levels

`world.gd` listens for `Events.level_completed`. It shows the overlay and
pauses the tree. If **Next Level** is a packed scene, it waits for
`LevelTransition.fade_to_black()`, unpauses, calls
`change_scene_to_packed` with that scene, then starts
`LevelTransition.fade_from_black()`.

To add another level:

1. Instance `world.tscn` as a new scene (the same way `level_one.tscn` and
   `level_two.tscn` do).
2. Place the player, paint tiles, and drop in `spikes.tscn` and `Gem.tscn`
   instances.
3. On the previous level's root node, set **Next Level** to the new scene.
4. Leave **Next Level** empty on the last level. Completing it shows the
   overlay and stays paused.

## Physics layers

Layer names are set in `project.godot`:

| Layer | Name         | Used by                                               |
| ----- | ------------ | ----------------------------------------------------- |
| 1     | `World`      | The `TileMap` tileset physics layer in `level_tile_map.tscn` |
| 2     | `Player`     | The player's `CharacterBody2D`; detected by gems      |
| 3     | `HazardArea` | `hazard_area.tscn`; detected by the player to respawn |

## Running the project

1. Install [Godot 4.7](https://godotengine.org/download) or later
   (the standard build is enough; .NET is not required).
2. Clone this repository.
3. In the Godot Project Manager, click **Import** and select `project.godot`.
4. Press **F5** to run the main scene (`start_menu.tscn`). Choose
   **Start Game** to play `level_one.tscn`, then collect every gem to fade
   into `level_two.tscn`.

## Project structure

| File                              | Purpose                                                    |
| --------------------------------- | ---------------------------------------------------------- |
| `project.godot`                   | Project settings: main scene (`start_menu.tscn`), resolution, renderer, input actions (`move_left`, `move_right`, `jump`), physics layer names, `Events` and `LevelTransition` autoloads |
| `start_menu.tscn`                 | Main scene: centred **Start Game** and **Quit** buttons |
| `start_menu.gd`                   | Focuses **Start Game** on open, loads `level_one.tscn` with a fade-in, and quits the game from **Quit** |
| `world.tscn`                      | Shared level template: the player, an empty tilemap, and the level-completed overlay |
| `world.gd`                        | Sets a black background, shows the overlay, pauses on completion, and fades into **Next Level** when one is set |
| `level_one.tscn`                  | First level, loaded from the start menu. Inherits `world.tscn`, adds five gems, four spikes, and the first level's tiles. **Next Level** is `level_two.tscn` |
| `level_two.tscn`                  | Second level. Inherits `world.tscn`, adds nine gems, eight spikes, and its own tiles. No **Next Level** |
| `level_tile_map.tscn`             | `TileMap` scene: Kenney tileset (World-layer collision, `Autotile` terrain) with **Base** and **Slope** layers |
| `level_transition.tscn`           | Autoloaded full-screen fade (`fade_to_black` and `fade_from_black`, 0.5 s each). Process mode **Always**, canvas layer 10, mouse filter **Ignore** so it never blocks clicks |
| `level_transition.gd`             | Plays those animations and waits until each one finishes |
| `player.tscn`                     | Player scene: cat sprite animations, collision shape, hazard detection area, coyote-jump timer, smoothed camera |
| `player.gd`                       | Player movement, jumping, double jump, wall jump, coyote time, respawning on hazards, and animation logic. Reads the `move_left`, `move_right`, and `jump` actions |
| `PlayerMovementData.gd`           | Resource script defining the tunable movement values       |
| `DefaultPlayerMovementData.tres`  | Default movement preset (used by the player)               |
| `FastPlayerMovementData.tres`     | Faster movement with a higher jump                         |
| `SlowPlayerMovementData.tres`     | Slow, floaty movement with low gravity                     |
| `spikes.tscn`                     | Spike trap: a Kenney spike tile plus a hazard area         |
| `hazard_area.tscn`                | Reusable `Area2D` on the HazardArea layer that respawns the player |
| `Gem.tscn`                        | Collectible gem: animated sprite and pickup area in the `Gems` group |
| `gem.gd`                          | Removes the gem on pickup and emits `Events.level_completed` when it was the last one in the scene |
| `Events.gd`                       | Autoloaded signal bus (`level_completed`)                  |
| `level_completed.tscn`            | "Level Completed!" overlay, shown on a `CanvasLayer` in `world.tscn` |
| `world_copy.tscn`                 | Unused earlier copy of the single-level world. Nothing in the project loads it |
| `Cat/`                            | Cat character sprite sheets (32×32 frames). The player uses idle, walk, jump, double jump, and wall cling |
| `Tiles/`                          | Kenney Pixel Platformer tiles. They are the TileMap sources; `tile_0068.png` is also the spike sprite |
| `Collectibles/`                   | TotusLotus animated collectibles (16×16); `gem/gem.png` is used for the gems |

## Credits

- **Tutorial:** this project follows Godot tutorials by
  [HeartBeast](https://www.youtube.com/@uheartbeast).
- **Player character:** [Cat Player Asset](https://jumpbutton.itch.io/cat-player-asset)
  by [JumpButton](https://itch.io/profile/jumpbutton).
- **Tiles:** [Pixel Platformer](https://kenney.nl/assets/pixel-platformer)
  by [Kenney](https://kenney.nl) (CC0).
- **Collectibles:** [Animated Pixel Art Collectibles](https://totuslotus.itch.io/pixel-art-collectibles)
  by [TotusLotus](https://totuslotus.itch.io).
