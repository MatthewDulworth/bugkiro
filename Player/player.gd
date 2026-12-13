extends CharacterBody2D

@export_category("Move")
@export var speed: float = 1_000
@export var max_speed: float = 1_000

@export_category("Jump")
@export var jump_height: float = 600
@export var time_to_apex: float = 2

@export var fall_mult: float = 1
@export var max_fall_speed: float = 2
@export var variable_jump_mult: float = 0.4

@export var coyote_time: float = 0.2
@export var jump_buffer_time: float = 0.4

@onready var gravity = 2 * jump_height / time_to_apex

@export_category("Deflect")
@export var 

func _process(delta: float) -> void:
	pass

func _physics_process(delta: float) -> void:
	
	move_and_slide()
