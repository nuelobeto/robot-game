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
