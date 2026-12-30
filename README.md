# Robot: how to build the game from scratch

Robot is a small side-scrolling platformer made in Godot. You guide a robot across one level, jumping over gaps, dodging patrolling enemies and flying over a gap that's too wide to jump. Jumping, running and flying all use energy, and crystals give it back.

![The robot flying across the wide gap](docs/screenshots/game-fly.png)

- **You need:** Godot 4.8 (the standard version) and the [assets](assets) folder from this repository, which holds all the pictures and sounds
- **You end up with:** the complete game, from the start of the level to "Level Complete!"
- **You don't need:** any earlier Godot experience. Every script is here in full.
- **Checked:** on 29 December 2026, with a script that rebuilt the game from the values here. The result matched the original's saved files and could be played to the end.

The editor pictures were taken on Linux, with the finished game open. On a Mac or Windows the editor looks almost the same, but some pictures show parts you haven't built yet. Use **Command** on a Mac wherever this says **Ctrl**.

**To play the finished game** instead of building it, download this repository and open its `project.godot` in Godot 4.8. Then click the play button at the top right.

## Contents

1. [Create the project](#1-create-the-project)
2. [Change the project settings](#2-change-the-project-settings)
3. [Add the controls](#3-add-the-controls)
4. [Add the pictures and sounds](#4-add-the-pictures-and-sounds)
5. [Build the robot](#5-build-the-robot)
6. [Write the robot's script](#6-write-the-robots-script)
7. [Build the level](#7-build-the-level)
8. [Make the main scene and play](#8-make-the-main-scene-and-play)
9. [Add the crystals](#9-add-the-crystals)
10. [Add the enemies](#10-add-the-enemies)
11. [Play it through](#11-play-it-through)
12. [If something goes wrong](#12-if-something-goes-wrong)
13. [Ideas for making it your own](#13-ideas-for-making-it-your-own)

## How the game works

| Key | What it does | Energy it uses |
| --- | --- | --- |
| Left and right arrows | Walk | None |
| Space | Jump | 5 per jump |
| R, held with an arrow | Run | 5 per second |
| F, held | Fly, up to 100 pixels above where you took off | 25 per second |

- **Energy** starts at 50 and can reach 100. Each crystal gives 25. Standing still recharges it slowly, but only up to 30.
- **Touching an enemy or falling into a gap** restarts the level.
- **Reaching the far right of the level** shows "Level Complete!" for three seconds, then closes the game.

The game is made of five scenes. A scene is a saved group of Godot's building blocks, called nodes.

```text
main.tscn            the scene that runs first
└─ levels/level1.tscn    background, ground, and everything placed in the level
   ├─ player/robot.tscn      the robot, camera, energy bar and sounds
   ├─ crystal/crystal.tscn   used 8 times
   └─ enemy/enemy.tscn       used 2 times
```

## 1. Create the project

1. Open Godot and click **Create**.
2. Set **Project Name** to `robot` and choose where to keep it.
3. Set **Renderer** to **Compatibility**. It suits simple 2D games and runs on almost anything.
4. Leave **Version Control Metadata** on **Git**, then click **Create**.

![The Create New Project window](docs/screenshots/new-project.png)

The editor opens on its 3D view. Click **2D** at the top.

Godot adds a file called `icon.svg`. The original game deleted it, but keeping it does no harm.

## 2. Change the project settings

Open **Project > Project Settings...** and turn on **Advanced Settings** at the top right. Without it, the two Override settings are hidden.

| Where, in the list on the left | Setting | Value |
| --- | --- | --- |
| Display > Window | Viewport Width | `480` |
| Display > Window | Viewport Height | `270` |
| Display > Window | Window Width Override | `1440` |
| Display > Window | Window Height Override | `810` |
| Rendering > Textures | Default Texture Filter | `Nearest` |

Also check these two, further down in Display > Window under **Stretch**. A new Godot 4.8 project already has them:

- **Mode:** `canvas_items`
- **Aspect:** `expand`

![The window settings](docs/screenshots/project-window.png)

The game is drawn on a small 480×270 screen and shown three times larger. **Nearest** keeps the pixel art sharp instead of blurry.

## 3. Add the controls

Still in Project Settings, open the **Input Map** tab.

1. Type `move_left` in **Add New Action** and click **Add**.
2. Click the **+** at the end of its row, press the left arrow key, then click **OK**.
3. Do the same for the other four.

| Action | Key |
| --- | --- |
| `move_left` | Left arrow |
| `move_right` | Right arrow |
| `jump` | Space |
| `run` | R |
| `fly` | F |

![The finished Input Map](docs/screenshots/input-map.png)

Spell the names exactly as shown, because the script looks for them. Then close Project Settings.

## 4. Add the pictures and sounds

1. On this repository's GitHub page, click **Code > Download ZIP**, then unzip it. The `assets` folder is inside.
2. Copy that folder into your own project's folder, beside `project.godot`.
3. Go back to Godot. It imports the files, and `assets` appears in the **FileSystem** panel.
4. In the FileSystem panel, right-click `res://` and use **Create New > Folder...** to make four more folders: `player`, `levels`, `crystal` and `enemy`.

| File in `assets` | What it is |
| --- | --- |
| `robot_sheet.png` | All the robot's movements, in frames of 48×48 |
| `enemy.png` | The enemy walking, 4 frames of 16×16 |
| `tiles/tileset.png` | Ground, platforms and decorations, in tiles of 16×16 |
| `background/` | Sky, city and hills, each 480×270 |
| `props/crystal.png` | The crystal |
| `sounds/` | `jump`, `crystal`, `fly` and `death` |

The other pictures in `props` aren't used on their own. The same objects are in the tileset.

## 5. Build the robot

### 5.1 Make the scene

1. Right-click the `player` folder and choose **Create New > Scene...**
2. Set the root type to **CharacterBody2D**, Godot's node for characters moved by a script.
3. Set the scene name to `robot` and the root name to `Robot`, then click **OK**.

### 5.2 Add the nodes

Select **Robot** and click **+** above the node tree to add each node. Select **HUD** first when you add the two nodes inside it. Double-click a node to rename it.

```text
Robot              CharacterBody2D
├─ CollisionShape2D    CollisionShape2D
├─ AnimatedSprite2D    AnimatedSprite2D
├─ Camera2D            Camera2D
├─ HUD                 CanvasLayer
│  ├─ EnergyBar        ProgressBar
│  └─ LevelComplete    Label
├─ JumpSound           AudioStreamPlayer
├─ CrystalSound        AudioStreamPlayer
├─ FlySound            AudioStreamPlayer
└─ DeathSound          AudioStreamPlayer
```

**The names must match exactly**, because the script finds the nodes by name.

### 5.3 Add the animations

1. Select **AnimatedSprite2D**. In the Inspector, click the box beside **Sprite Frames** and choose **New SpriteFrames**. Click it again to open the SpriteFrames panel at the bottom.
2. Rename the `default` animation to `idle`.
3. Click the grid icon, **Add frames from sprite sheet**, and open `assets/robot_sheet.png`.
4. Set **Horizontal** to `8` and **Vertical** to `7`. The size should now say 48 px by 48 px.
5. Click the first six frames of the top row, from left to right, then click **Add 6 Frame(s)**.

   ![Choosing the idle frames](docs/screenshots/select-frames.png)

6. Add the other animations in the same way. Click the first icon in the panel to add a new one each time.

Rows are counted from 0, as in the picture below the table.

| Animation | Row | Frames | Speed (FPS) | Looping |
| --- | --- | --- | --- | --- |
| `idle` | 0 | 6 | 5 | On |
| `walk` | 1 | 8 | 10 | On |
| `run` | 2 | 8 | 12 | On |
| `jump` | 3 | 4 | 8 | Off |
| `fly` | 4 | 6 | 10 | On |
| `land` | 5 | 5 | 12 | Off |

![The robot sheet, with rows and columns numbered](docs/screenshots/robot-sheet-grid.png)

Row 6 isn't used in this game. The looping button is the pair of circling arrows beside the speed.

**`land` must not loop.** The script waits for it to finish before going back to `idle`.

7. Select `idle` and click the **Autoplay on Load** button, just left of the looping button.

![The finished animations](docs/screenshots/robot-animations.png)

### 5.4 Set the collision shape

This is the solid part of the robot.

1. Select **CollisionShape2D**. Beside **Shape**, choose **New RectangleShape2D**.
2. Click the rectangle to open it and set **Size** to x `24`, y `39`.
3. Under **Transform**, set **Position** to x `-2`, y `1.5`.

![The collision shape over the robot](docs/screenshots/robot-collision.png)

### 5.5 Set the camera

Select **Camera2D** and open **Limit**. These numbers stop the camera from showing anything outside the level.

| Limit | Value |
| --- | --- |
| Left | `0` |
| Top | `0` |
| Right | `1440` |
| Bottom | `270` |

### 5.6 Set up the energy bar

Select **EnergyBar** and work in this order. The bar won't shrink to its final height until the percentage text is off.

1. Turn off **Show Percentage**.
2. Under **Theme Overrides > Styles**, choose **New StyleBoxFlat** for **Background**. Click it and set **BG Color** to `1c1a33`.
3. Do the same for **Fill**, with the colour `6fd8ff`.
4. Under **Layout > Transform**, set **Size** to x `100`, y `10` and **Position** to x `8`, y `8`.

![The energy bar's settings](docs/screenshots/energy-bar.png)

### 5.7 Set up the "Level Complete!" message

Select **LevelComplete**.

1. Set **Text** to `Level Complete!`
2. Set both **Horizontal Alignment** and **Vertical Alignment** to **Center**.
3. Under **Layout**, set **Anchors Preset** to **Full Rect**.
4. Under **Theme Overrides > Font Sizes**, set **Font Size** to `32`.
5. Click the eye beside **LevelComplete** in the node tree to hide it. The script shows it at the end.

### 5.8 Add the sounds

Drag each file from `assets/sounds` onto the **Stream** box of its node.

| Node | File |
| --- | --- |
| JumpSound | `jump.wav` |
| CrystalSound | `crystal.wav` |
| FlySound | `fly.wav` |
| DeathSound | `death.wav` |

Save with **Ctrl + S**.

## 6. Write the robot's script

Select **Robot**, click the attach script button above the node tree, and save it as `res://player/robot.gd`. Replace everything in it with this:

```gdscript
extends CharacterBody2D

const WALK_SPEED := 100.0
const RUN_SPEED := 200.0
const FLY_SPEED := 250.0
const FLY_RISE_SPEED := 150.0
const FLY_HEIGHT := 100.0
const JUMP_VELOCITY := -300.0
const FALL_LIMIT := 320.0

const MAX_ENERGY := 100.0
const START_ENERGY := 50.0
const CRYSTAL_ENERGY := 25.0
const JUMP_COST := 5.0
const RUN_COST := 5.0  # per second
const FLY_COST := 25.0  # per second
const RECHARGE_RATE := 5.0  # per second, standing still
const RECHARGE_LIMIT := 30.0
const LEVEL_END := 1410.0

var hover_y := 0.0
var flying := false
var landing := false
var dead := false
var crystals := 0
var energy := START_ENERGY

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var energy_bar: ProgressBar = $HUD/EnergyBar
@onready var jump_sound: AudioStreamPlayer = $JumpSound
@onready var crystal_sound: AudioStreamPlayer = $CrystalSound
@onready var fly_sound: AudioStreamPlayer = $FlySound
@onready var death_sound: AudioStreamPlayer = $DeathSound
@onready var complete_label: Label = $HUD/LevelComplete

func _ready() -> void:
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.play("idle")
	energy_bar.max_value = MAX_ENERGY
	energy_bar.value = energy


func _physics_process(delta: float) -> void:
	if dead:
		return
	if global_position.y > FALL_LIMIT:
		die()
		return
	if global_position.x > LEVEL_END and is_on_floor():
		complete_level()
		return

	var direction := Input.get_axis("move_left", "move_right")
	var running := Input.is_action_pressed("run") and direction != 0 and energy > 0
	var was_on_floor := is_on_floor()

	# Start flying on press, stop on release or when energy runs out
	if Input.is_action_just_pressed("fly") and energy > 0:
		flying = true
		hover_y = global_position.y - FLY_HEIGHT
		fly_sound.play()
	elif flying and (not Input.is_action_pressed("fly") or energy <= 0):
		flying = false
		velocity.y = 0.0
		fly_sound.stop()

	# Vertical movement
	if flying:
		velocity.y = clampf((hover_y - global_position.y) / delta, -FLY_RISE_SPEED, FLY_RISE_SPEED)
	elif not is_on_floor():
		velocity += get_gravity() * delta
	elif Input.is_action_just_pressed("jump") and energy >= JUMP_COST:
		velocity.y = JUMP_VELOCITY
		change_energy(-JUMP_COST)
		jump_sound.play()

	# Horizontal movement
	var speed := WALK_SPEED
	if flying:
		speed = FLY_SPEED
	elif running:
		speed = RUN_SPEED
	velocity.x = direction * speed

	move_and_slide()
	global_position.x = clampf(global_position.x, 12.0, 1428.0)

	# Energy use
	if flying:
		change_energy(-FLY_COST * delta)
	elif running:
		change_energy(-RUN_COST * delta)
	elif is_on_floor() and direction == 0 and energy < RECHARGE_LIMIT:
		change_energy(minf(RECHARGE_RATE * delta, RECHARGE_LIMIT - energy))

	# Landing
	if is_on_floor() and not was_on_floor:
		landing = true
	if flying or direction != 0 or not is_on_floor():
		landing = false

	update_animation(direction, running)


func update_animation(direction: float, running: bool) -> void:
	if direction != 0:
		sprite.flip_h = direction < 0

	if flying:
		change_animation("fly")
	elif not is_on_floor():
		change_animation("jump")
	elif direction != 0:
		change_animation("run" if running else "walk")
	elif landing:
		change_animation("land")
	else:
		change_animation("idle")


func change_animation(anim: StringName) -> void:
	if sprite.animation != anim:
		sprite.play(anim)


func change_energy(amount: float) -> void:
	energy = clampf(energy + amount, 0.0, MAX_ENERGY)
	energy_bar.value = energy


func collect_crystal() -> void:
	crystals += 1
	change_energy(CRYSTAL_ENERGY)
	crystal_sound.play()


func die() -> void:
	if dead:
		return
	dead = true
	fly_sound.stop()
	death_sound.play()
	sprite.pause()
	sprite.modulate = Color(1.0, 0.4, 0.4)  # flash red
	await get_tree().create_timer(0.7).timeout
	get_tree().reload_current_scene()


func _on_animation_finished() -> void:
	if sprite.animation == "land":
		landing = false

func complete_level() -> void:
	fly_sound.stop()
	complete_label.show()
	get_tree().paused = true
	await get_tree().create_timer(3.0).timeout
	get_tree().quit()
```

What the main parts do:

- **The numbers at the top** control how the game feels. Change them to make the robot faster, jump higher or use less energy.
- **`_physics_process`** runs 60 times a second. It checks for a fall or a win, reads the keys, moves the robot, then updates the energy.
- **Flying** starts when F is pressed and stops when it's released or the energy runs out. `hover_y` is the height the robot rises to.
- **`update_animation`** picks the animation that matches what the robot is doing.
- **`collect_crystal` and `die`** are called by the crystals and enemies, which you add later.
- **`complete_level`** pauses the game, shows the message, waits three seconds and closes the game.

`FALL_LIMIT` and `LEVEL_END` are positions in this level. Change them if you make a level of a different size.

## 7. Build the level

Right-click the `levels` folder and choose **Create New > Scene...** Use **Node2D** as the root type, `level1` as the scene name and `Level1` as the root name.

### 7.1 Add the background

The background has three layers that move at different speeds, which makes it look deep.

1. Add three **Parallax2D** nodes to Level1, in this order: `Sky`, `City`, `Hills`.
2. Give each one a **Sprite2D** child.
3. Drag the layer's picture onto the sprite's **Texture**. Under **Offset**, turn off **Centered**.
4. Set each Parallax2D as shown here.

| Node | Picture | Scroll Scale | Repeat Size | Repeat Times |
| --- | --- | --- | --- | --- |
| Sky | `1_sky.png` | x `0`, y `0` | x `0`, y `0` | `1` |
| City | `2_city.png` | x `0.3`, y `1` | x `480`, y `0` | `3` |
| Hills | `3_hills.png` | x `0.6`, y `1` | x `480`, y `0` | `3` |

If changing x also changes y, click the chain icon beside **Scroll Scale** to unlink them.

![The City layer's settings](docs/screenshots/parallax.png)

### 7.2 Make the tileset

1. Add a **TileMapLayer** node to Level1, below Hills.
2. In the Inspector, beside **Tile Set**, choose **New TileSet**. Click it to open it, and check that **Tile Size** is 16 by 16.
3. Open **Physics Layers** and click **Add Element**. This lets tiles be solid.
4. Open the **TileSet** panel at the bottom. Drag `assets/tiles/tileset.png` into its list on the left, and click **Yes** when Godot offers to create the tiles.

Now make the solid tiles solid:

1. In the TileSet panel, click **Paint**. Under **Paint Properties**, choose **Physics Layer 0**.
2. The preview should show a filled square. Click or drag over every tile that should be solid.

Solid tiles turn blue. Make these 23 tiles solid and leave the other 9 alone:

- All 16 tiles in columns 0 to 3
- All 4 tiles in columns 4 to 7 of row 0
- The two crates, at columns 4 and 5 of row 1
- The pipe, at column 7 of row 3

![The solid tiles, shown in blue](docs/screenshots/tileset-physics.png)

### 7.3 Paint the level

Select **TileMapLayer** and open the **TileMap** panel at the bottom. Click a tile, then click in the level to place it. The panel also has line, rectangle and eraser tools. Use the rectangle tool for the large areas of ground.

![Painting with the TileMap panel](docs/screenshots/tilemap-paint.png)

The level is 90 columns wide. The numbers in these pictures are the tile positions, which Godot also shows as you move the mouse over the level. Column 0 and row 0 start at the red and green lines.

![Columns 0 to 29](docs/screenshots/level-map-1.png)

![Columns 30 to 59](docs/screenshots/level-map-2.png)

![Columns 60 to 89](docs/screenshots/level-map-3.png)

The robot, crystals and enemies in those pictures aren't tiles. You add them later. The pictures start at row 5, but the first tiles are in row 9.

The maps below show the same thing as text, so you can check every tile. A dot means empty.

**Columns 0 to 29**

```text
        000000000011111111112222222222
column  012345678901234567890123456789
row  9  ..............................
row 10  ..............................
row 11  .............................b
row 12  ...............k.............A
row 13  ....gsbulfgkbukk.rg.....fl.gkD
row 14  BBBBBBBBBBBBBBBBBBBC...ABBBBBE
row 15  EEEEEEEEEEEEEEEEEEEF...DEEEEEE
row 16  GGGGGGGGGGGGGGGGGGGF...DGGGGGG
```

**Columns 30 to 59**

```text
        333333333344444444445555555555
column  012345678901234567890123456789
row  9  ........................123...
row 10  ...................456........
row 11  u.fg..........................
row 12  BBBBC............k............
row 13  EEEEFrs.......l.kkbugf.nnn.s..
row 14  EEEEEBBC.....ABBBBBBBBBBBBBBC.
row 15  EEEEEEEF.....DEEEEEEEEEEEEEEF.
row 16  GGGGGGGF.....DGGGGGGGGGGGGGGF.
```

**Columns 60 to 89**

```text
        666666666677777777778888888888
column  012345678901234567890123456789
row  9  ..............................
row 10  ..............................
row 11  .................123....lfmrl.
row 12  ..............m........ABBBBBB
row 13  ..........glf.pbug.r.s.DEEEEEE
row 14  .........ABBBBBBBBBBBBBEEEEEEE
row 15  .........DEEEEEEEEEEEEEEEEEEEG
row 16  .........DGGGGGGGGGGGGGGGGGGGG
```

This table shows where each letter is in the tileset picture.

| Letter | Tile | Column, row |
| --- | --- | --- |
| `A` `B` `C` | Grass: left edge, middle, right edge | 0,0 · 1,0 · 2,0 |
| `D` `E` `F` | Earth: left edge, middle, right edge | 0,1 · 1,1 · 2,1 |
| `G` | Plain earth | 7,0 |
| `1` `2` `3` | Floating island: left, middle, right | 0,3 · 1,3 · 2,3 |
| `4` `5` `6` | Metal platform: left, middle, right | 4,0 · 5,0 · 6,0 |
| `k` | Wooden crate | 4,1 |
| `m` | Metal block | 5,1 |
| `p` | Pipe | 7,3 |
| `s` | Sign | 6,1 |
| `l` | Lamp | 7,1 |
| `g` | Grass tuft | 4,2 |
| `f` | Flowers | 5,2 |
| `r` | Rock | 6,2 |
| `b` `u` | Bush: left half, right half | 4,3 · 5,3 |
| `n` | Fence | 6,3 |

![The tileset, with columns and rows numbered](docs/screenshots/tileset-grid.png)

### 7.4 Place the robot

1. Select **Level1** and click the chain icon above the node tree, **Instantiate Child Scene**. Choose `robot.tscn`.
2. Set its **Position** to x `27`, y `45`. The robot drops onto the ground when the game starts.

Save the scene.

## 8. Make the main scene and play

1. Right-click `res://` and create a scene with **Node2D** as its root type, `main` as its scene name and `Main` as its root name.
2. Select **Main**, click the chain icon and add `level1.tscn`.
3. Leave its **Position** at x `0`, y `0`, then save.
4. In **Project Settings > Application > Run**, set **Main Scene** to `main.tscn`.
5. Click the play button at the top right.

![The main scene](docs/screenshots/main.png)

In the original game the level sits at x `1`, y `-1`, as in this picture. That leaves a thin line at the left and bottom of the window, so use 0, 0 instead.

**Check before you go on:** the robot can walk, run, jump and fly, and the energy bar goes down. Falling into a gap restarts the level.

![The start of the finished level](docs/screenshots/game-start.png)

## 9. Add the crystals

### 9.1 Make the crystal

1. In the `crystal` folder, create a scene with **Area2D** as its root type, `crystal` as its scene name and `Crystal` as its root name. An Area2D notices when something touches it but isn't solid.
2. Add a **Sprite2D** and set its **Texture** to `assets/props/crystal.png`.
3. Add a **CollisionShape2D** with a **New RectangleShape2D**. Set its **Size** to x `11`, y `15` and its **Position** to x `-1.5`, y `0.5`.

![The crystal scene](docs/screenshots/crystal.png)

4. Select **Crystal**, attach a script saved as `res://crystal/crystal.gd`, and replace everything in it with this:

```gdscript
extends Area2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("collect_crystal"):
		body.collect_crystal()
		queue_free()
```

When the robot touches the crystal, the crystal gives it energy and disappears. Save the scene.

### 9.2 Place eight of them

Open `level1.tscn`, select **Level1** and add `crystal.tscn` with the chain icon. Press **Ctrl + D** to duplicate it until you have eight, then set each **Position**.

| Crystal | x | y | Where it is |
| --- | --- | --- | --- |
| Crystal | `249` | `184` | On the stacked crates |
| Crystal2 | `505` | `185` | On the first hill |
| Crystal3 | `888` | `137` | On the high floating island |
| Crystal4 | `1081` | `105` | Over the wide gap |
| Crystal5 | `1038` | `105` | Over the wide gap |
| Crystal6 | `994` | `106` | Over the wide gap |
| Crystal7 | `1258` | `169` | On the low floating island |
| Crystal8 | `1386` | `168` | On the metal block near the end |

## 10. Add the enemies

### 10.1 Make the enemy

1. In the `enemy` folder, create a scene with **Area2D** as its root type, `enemy` as its scene name and `Enemy` as its root name.
2. Add an **AnimatedSprite2D** with a **New SpriteFrames**. Rename `default` to `walk`.
3. Add frames from `assets/enemy.png` with **Horizontal** `4` and **Vertical** `1`. Choose all four, set the speed to `8` FPS and leave looping on.
4. Add a **CollisionShape2D** with a **New RectangleShape2D**. Set its **Size** to x `12`, y `11` and its **Position** to x `0`, y `2`.

![The enemy scene](docs/screenshots/enemy.png)

5. Select **Enemy**, attach a script saved as `res://enemy/enemy.gd`, and replace everything in it with this:

```gdscript
extends Area2D

const SPEED := 40.0

@export var patrol_distance := 48.0  # how far it walks each side of its start

var direction := 1.0

@onready var start_x := position.x
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	sprite.play("walk")


func _physics_process(delta: float) -> void:
	position.x += direction * SPEED * delta
	var offset := position.x - start_x
	if absf(offset) >= patrol_distance:
		direction = -signf(offset)
	sprite.flip_h = direction < 0


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die"):
		body.die()
```

The enemy walks back and forth around the place you put it. It doesn't notice walls or edges, so leave it enough room on both sides. Save the scene.

### 10.2 Place two of them

Add `enemy.tscn` to **Level1** twice. **Patrol Distance** is in the Inspector, because the script marks it with `@export`.

| Enemy | x | y | Patrol Distance |
| --- | --- | --- | --- |
| Enemy | `848` | `216` | `48` |
| Enemy2 | `1264` | `216` | `40` |

Save the scene.

## 11. Play it through

![Touching an enemy](docs/screenshots/game-death.png)

Play the whole level and check these things:

1. **The first crystal** is on the stacked crates. The energy bar grows when you take it.
2. **The second gap** is too wide for a walking jump from its edge. Hold R and the right arrow, then press Space.
3. **An enemy** turns the robot red and restarts the level. Jump over it.
4. **The wide gap** is too far to jump. Stand near the edge and hold F until the robot stops rising, then hold the right arrow too. You pick up three crystals on the way.
5. **The far right** shows "Level Complete!", then the game closes.

![The end of the level](docs/screenshots/game-complete.png)

## 12. If something goes wrong

| What you see | What to check |
| --- | --- |
| The game stops with an error about a "null instance" | A node's name doesn't match step 5.2. `EnergyBar` and `LevelComplete` must be inside `HUD`. |
| An error says an input action doesn't exist | A name in the Input Map doesn't match step 3. |
| The robot falls through the ground | The ground tiles aren't solid. Go back to step 7.2. |
| The pictures are blurry | Default Texture Filter isn't set to Nearest. |
| The robot stays in its landing pose | `land` is set to loop. |
| The background covers the ground | In the node tree, Sky, City and Hills must be above TileMapLayer. |
| Crystals or enemies do nothing | Their script is missing, or isn't on the root node. |

## 13. Ideas for making it your own

- **Show the crystal count.** The script already counts them in `crystals`, but nothing displays the number yet.
- **Load another level** in `complete_level`, instead of closing the game with `get_tree().quit()`.
- **Add more enemies**, each with its own Patrol Distance.
- **Change the feel** with the numbers at the top of `robot.gd`.
