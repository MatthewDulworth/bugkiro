extends CharacterBody2D

# -----------------------------------------------
# Nodes
# -----------------------------------------------
@onready var vitality: Vitality = $Vitality
@onready var sprite_flipper: Node2D = $Flipper
@onready var sprite: Sprite2D = $Flipper/Sprite2D
@onready var detector: Detector = $Detector

# -----------------------------------------------
# State
# -----------------------------------------------
@export_enum("Left:-1", "Right:1") var facing: int = 1
@export var attack_damage: float = 10
@export var stance_damage: float = 10
@export var detection_radius: float = 300

# ------------------------------------------------------------------------------
# Ready
# ------------------------------------------------------------------------------
func _ready() -> void:
	detector.collision.shape = detector.collision.shape.duplicate()
	detector.collision.shape.radius = detection_radius
	sprite_flipper.scale.x = facing
	detector.player_found.connect(_on_player_found)

func _on_player_found(player: Player) -> void:
	print(player.position)

# ------------------------------------------------------------------------------
# Process
# ------------------------------------------------------------------------------
func _process(_delta: float) -> void:
	pass

# ------------------------------------------------------------------------------
# Physics
# ------------------------------------------------------------------------------
func _physics_process(_delta: float) -> void:
	#move_and_slide()
	pass
	
