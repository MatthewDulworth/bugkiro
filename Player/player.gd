extends CharacterBody2D


# -----------------------------------------------
# Move State
# -----------------------------------------------
@export_category("Move")
@export var max_speed: float = 800
@export var ground_accel: float = 4_000
@export var ground_deccel: float = 6_000
@export var turn_mult: float = 3


# -----------------------------------------------
# Jump State
# -----------------------------------------------
@export_category("Jump")
@export var max_jump_height: float = 512
@export var min_jump_height: float = 128
@export var time_to_apex: float = 0.5

@export var fall_mult: float = 1
@export var max_fall_speed: float = 2_000

@export var coyote_time: float = 0.2
@export var jump_buffer_time: float = 0.4

@onready var _gravity = 2 * max_jump_height / (time_to_apex * time_to_apex)
@onready var _jump_velocity = _gravity * time_to_apex
@onready var _release_gravity = _jump_velocity * _jump_velocity / (2 * min_jump_height)

var _jump_released = false

@onready var _jump_buffer_timer := _add_physics_timer()
@onready var _coyote_timer := _add_physics_timer()

# -----------------------------------------------
# Combat State
# -----------------------------------------------
@export_category("Combat")
@export var deflect_time: float = 0.5
@export var attack_damage: float = 10
@export var vitality: Vitality

var deflecting_in_dir := 0


# -----------------------------------------------
# Physics
# -----------------------------------------------
func _physics_process(delta: float) -> void:
	_handle_move(delta)
	_handle_jump(delta)
	move_and_slide()

# -----------------------------------------------
# Move
# -----------------------------------------------
func _handle_move(delta: float) -> void:
	var dir = Input.get_axis("ui_left", "ui_right")
	var target_speed = dir * max_speed
	var accel = ground_accel if dir else ground_deccel
	
	var turning = dir != 0 and velocity.x != 0 and sign(dir) != sign(velocity.x)
	if turning:
		accel *= turn_mult
	
	velocity.x = move_toward(velocity.x, target_speed, accel * delta)


# -----------------------------------------------
# Jump
# -----------------------------------------------
func _handle_jump(delta: float) -> void:
	if Input.is_action_just_pressed("ui_accept"):
		_jump_buffer_timer.start(jump_buffer_time)
		_jump_released = false
	
	if Input.is_action_just_released("ui_accept"):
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
		var grav = _gravity if not _jump_released or velocity.y >= 0 else _release_gravity
		velocity.y = move_toward(velocity.y, max_fall_speed, grav * delta)


# -----------------------------------------------
# Helpers
# -----------------------------------------------
func _add_physics_timer() -> Timer:
	var timer = Timer.new()
	timer.one_shot = true
	timer.process_callback = Timer.TIMER_PROCESS_PHYSICS
	add_child(timer)
	return timer
