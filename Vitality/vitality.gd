class_name Vitality
extends Node

@export var max_health: float = 100
@export var max_posture: float = 100

@export var posture_regen: float = 100
@export var posture_regen_cooldown: float = 5
@export var posture_regen_floor: float = 0

@onready var health: float = max_health
@onready var posture: float = max_posture

var _posture_regen_timer: Timer

signal death
signal health_damaged

signal posture_break
signal posture_damaged

# -----------------------------------------------
# Posture Regen
# -----------------------------------------------
func _ready() -> void:
	set_process(false)
	_posture_regen_timer = Timer.new()
	add_child(_posture_regen_timer)
	_posture_regen_timer.timeout.connect(_start_regen)
	
func _process(delta: float) -> void:
	var percent_health = health / max_health
	var regen_mult = percent_health
	if percent_health < 0.25: regen_mult = posture_regen_floor
	if percent_health > 0.75: regen_mult = 1
	
	posture += posture_regen * regen_mult * delta
	posture = min(max_posture, posture)
	
func _start_regen() -> void:
	set_process(true)
	
	
func _unhandled_input(event: InputEvent) -> void:
	print(event.is_released())

# -----------------------------------------------
# Take Damage
# -----------------------------------------------
func take_damage(health_damage: float, posture_damage: float) -> void:
	if (health > 0):
		health = max(0, health - health_damage) 
		health_damaged.emit()
		
		if health == 0: 
			death.emit()
			return
	
	if (posture > 0):
		posture = max(0, health - posture_damage) 
		posture_damaged.emit()
		
		set_process(false)
		_posture_regen_timer.start(posture_regen_cooldown)
		
		if posture == 0: 
			posture_break.emit()

# -----------------------------------------------
# Heal
# -----------------------------------------------
func heal_health(amount: float) -> void:
	if (health < max_health):
		health = min(health + amount, max_health)

func heal_posture(amount: float) -> void:
	if (posture < max_health):
		posture = min(posture + amount, max_posture)
