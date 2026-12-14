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
@export var jump_height: float = 600
@export var time_to_apex: float = 0.5

@export var fall_mult: float = 1
@export var max_fall_speed: float = 1_000
@export var variable_jump_mult: float = 0.4

@export var coyote_time: float = 0.2
@export var jump_buffer_time: float = 0.4

@onready var gravity = 2 * jump_height / (time_to_apex * time_to_apex)
@onready var jump_velocity = gravity * time_to_apex

# -----------------------------------------------
# Combat State
# -----------------------------------------------
@export_category("Combat")
@export var deflect_time: float = 0.5
@export var attack_damage: float = 1
@export var vitality: Vitality

# -----------------------------------------------
# Process
# -----------------------------------------------
func _process(delta: float) -> void:
	pass

# -----------------------------------------------
# Physics
# -----------------------------------------------
func _physics_process(delta: float) -> void:
	
	# Horizontal movement
	var dir = Input.get_axis("ui_left", "ui_right")
	var target_speed = dir * max_speed
	var accel = ground_accel if dir else ground_deccel
	var turning = dir != 0 and velocity.x != 0 and sign(dir) != sign(velocity.x)
	if turning:
		accel *= turn_mult
	velocity.x = move_toward(velocity.x, target_speed, accel * delta)
	
	move_and_slide()
