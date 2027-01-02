class_name Player
extends CharacterBody2D

# -----------------------------------------------
# Nodes
# -----------------------------------------------
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var deflect_sprite: Sprite2D = $DeflectSprite
@onready var deflect_indicator: Sprite2D = $IndicatorArrow
@onready var sprite_flipper: Node2D = $Flipper
@onready var sprite: Sprite2D = $Flipper/Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var vitality: Vitality = $Vitality
@onready var camera_follow_point = $CameraFollow

# -----------------------------------------------
# Move State
# -----------------------------------------------
@export_category("Move")
@export var max_speed: float = 1_000
@export var ground_accel: float = 20_000
@export var ground_deccel: float = 24_000
@export var turn_mult: float = 1.5
@export_enum("Left:-1", "Right:1") var facing: int = 1

@export var curl_air_max_speed: float = 500
@export var curl_air_accel: float = 5_000
@export var curl_air_deccel: float = 6_000

# -----------------------------------------------
# Jump State
# -----------------------------------------------
@export_category("Jump")
@export var max_jump_height: float = 440
@export var min_jump_height: float = 96
@export var time_to_apex: float = 0.38

@export var fall_mult: float = 1.2
@export var max_fall_speed: float = 2_000

@export var coyote_time: float = 0.08
@export var jump_buffer_time: float = 0.1

@onready var _gravity = 2 * max_jump_height / (time_to_apex * time_to_apex)
@onready var _jump_velocity = _gravity * time_to_apex
@onready var _release_gravity = _jump_velocity * _jump_velocity / (2 * min_jump_height)

var _jump_released = false

@onready var _jump_buffer_timer := _add_physics_timer()
@onready var _coyote_timer := _add_physics_timer()

# -----------------------------------------------
# Curl State
# -----------------------------------------------
var _curled := false
var _rolling := false
var _roll_dir := 1

@export var base_roll_speed: float = 3_000

var _flash_tween: Tween

# -----------------------------------------------
# Combat State
# -----------------------------------------------
@export_category("Combat")
@export var deflect_active: float = 0.25
@export var deflect_cooldown: float = 0.25
@export var attack_damage: float = 10
@export var deflect_posture_damage: float = 10
@export var show_deflect_dir: bool = true

var _deflect_dir: Vector2 = Vector2.ZERO


# -----------------------------------------------
# Camera
# -----------------------------------------------
@onready var _deflect_cooldown_timer = _add_physics_timer()
@onready var _deflect_timer = _add_physics_timer(func(): _deflect_cooldown_timer.start(deflect_cooldown))

@export_category("Camera")
@export var look_ahead: float = 140
@export var look_ahead_speed: float = 600  # px/sec

func _update_look_ahead(delta: float) -> void:
	camera_follow_point.position.x = move_toward(
		camera_follow_point.position.x,
		facing * look_ahead,
		look_ahead_speed * delta
	)
	
# ------------------------------------------------------------------------------
# Ready
# ------------------------------------------------------------------------------
func _ready() -> void:
	sprite_flipper.scale.x = facing
	var camera = get_parent().get_node_or_null("Camera")
	if camera:
		camera_follow_point.position.x = facing * look_ahead
		camera_follow_point.remote_path = camera_follow_point.get_path_to(camera)
		camera.reset_smoothing()

# -----------------------------------------------
# Timers
# -----------------------------------------------
func _add_physics_timer(callback: Callable = Callable()) -> Timer:
	var timer = Timer.new()
	timer.one_shot = true
	timer.process_callback = Timer.TIMER_PROCESS_PHYSICS
	
	if callback.is_valid():
		timer.timeout.connect(callback)

	add_child(timer)
	return timer

# ------------------------------------------------------------------------------
# Input
# ------------------------------------------------------------------------------
const Dirs: Array[StringName] = [&"move_left", &"move_right", &"move_up", &"move_down"]
var _HELD_DIRECTIONS: Array[StringName] = []

const DirToVector := {
	&"move_left": Vector2.LEFT,
	&"move_right": Vector2.RIGHT,
	&"move_up": Vector2.UP,
	&"move_down": Vector2.DOWN,
}

func _current_deflect_dir() -> Vector2:
	if _HELD_DIRECTIONS.size() <= 0:
		return Vector2.ZERO
	else:
		return DirToVector[_HELD_DIRECTIONS[-1]]

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		for dir in Dirs:
			if event.is_action_pressed(dir):
				_HELD_DIRECTIONS.erase(dir)
				_HELD_DIRECTIONS.push_back(dir)
			elif event.is_action_released(dir):
				_HELD_DIRECTIONS.erase(dir)

# ------------------------------------------------------------------------------
# Process
# ------------------------------------------------------------------------------
func _process(_delta: float) -> void:
	_update_deflect_indicator()
	
	
func _update_deflect_indicator() -> void:
	var dir = _current_deflect_dir()
	
	deflect_indicator.visible = dir != Vector2.ZERO
		
	deflect_indicator.position.x = 100 * dir.x
	deflect_indicator.position.y = -50 + (150 * dir.y)
	
	if dir != Vector2.ZERO:
		if abs(dir.x) > abs(dir.y):
			deflect_indicator.rotation_degrees = 180 if dir.x > 0 else 0
		else:
			deflect_indicator.rotation_degrees = -90 if dir.y > 0 else 90


# ------------------------------------------------------------------------------
# Physics
# ------------------------------------------------------------------------------
func _physics_process(delta: float) -> void:
	if not _curled and Input.is_action_just_pressed("curl"):
		animation_player.play("Curl")
		_curled = true
		_handle_deflect()

	elif Input.is_action_just_released("curl") and not _rolling:
		_curled = false
		animation_player.play("RESET")
	
	check_begin_or_end_roll()
	
	if _rolling:
		_handle_roll(delta)
	else:
		_handle_move(delta)

	_handle_jump(delta)
	_update_look_ahead(delta)
	move_and_slide()

# -----------------------------------------------
# Deflect
# -----------------------------------------------
func _handle_deflect():
	if not _rolling and _deflect_cooldown_timer.time_left == 0 and _deflect_timer.time_left == 0:
		_deflect_dir = _current_deflect_dir()
		_deflect_timer.start(deflect_active)
		#_show_deflect_effect()
		flash_white(deflect_active)
	
func _show_deflect_effect():
	sprite.modulate = Color(10, 10, 10)
	var tween = create_tween()
	tween.tween_interval(deflect_active / 3)
	tween.tween_property(sprite, "modulate", Color.WHITE, deflect_active * 2/3)

func flash_white(duration := 0.12) -> void:
	if _flash_tween:
		_flash_tween.kill()
	var mat := sprite.material as ShaderMaterial
	if mat == null:
		return
	mat.set_shader_parameter("flash_amount", 1.0)
	_flash_tween = create_tween()
	_flash_tween.tween_property(mat, "shader_parameter/flash_amount", 0.0, duration)

# -----------------------------------------------
# Roll
# -----------------------------------------------
func check_begin_or_end_roll():
	if not _rolling and _curled and is_on_floor() and get_floor_angle() > 0.05:
		_rolling = true
		var normal = get_floor_normal()
		if normal.x < 0:
			_roll_dir = -1
		elif normal.x > 0:
			_roll_dir = 1
		
	elif _rolling and is_on_wall():
		_rolling = false
		_curled = false
		animation_player.play("RESET")

func _handle_roll(delta: float):
	velocity.x = move_toward(velocity.x, _roll_dir * base_roll_speed, ground_accel * delta)

# -----------------------------------------------
# Move
# -----------------------------------------------
func _handle_move(delta: float) -> void:
	var dir := int(Input.get_axis("move_left", "move_right"))
	
	# Sprite facing direction
	if dir != 0 and facing != dir:
		facing = dir
		sprite_flipper.scale.x *= -1
	
	var max_s = max_speed
	var accel = ground_accel if dir else ground_deccel
	
	if _curled and is_on_floor():
		max_s = 0
	elif _curled and !is_on_floor():
		max_s = curl_air_max_speed
		accel = curl_air_accel if dir else curl_air_deccel
	
	var target_speed = dir * max_s
	var turning = dir != 0 and velocity.x != 0 and sign(dir) != sign(velocity.x)
	if turning:
		accel *= turn_mult
	
	velocity.x = move_toward(velocity.x, target_speed, accel * delta)

# -----------------------------------------------
# Jump
# -----------------------------------------------
func _handle_jump(delta: float) -> void:
	if Input.is_action_just_pressed("jump") and not _curled:
		_jump_buffer_timer.start(jump_buffer_time)
		_jump_released = false
	
	if Input.is_action_just_released("jump"):
		_jump_released = true
		
	if is_on_floor():
		_coyote_timer.start(coyote_time)
		
	var buffered_jump = is_on_floor() and _jump_buffer_timer.time_left > 0
	var coyote_jump = !is_on_floor() and _coyote_timer.time_left > 0 and _jump_buffer_timer.time_left > 0
	
	if buffered_jump or coyote_jump:
		velocity.y = -1 * _jump_velocity
		_jump_buffer_timer.stop()
		_coyote_timer.stop()
	
	if !is_on_floor():
		var grav: float
		if velocity.y > 0:
			grav = _gravity * fall_mult
		elif _jump_released:
			grav = _release_gravity
		else:
			grav = _gravity
		velocity.y = move_toward(velocity.y, max_fall_speed, grav * delta)
