@tool
extends StaticBody2D

@export var box_size: Vector2 = Vector2(64, 64):
	set(value):
		box_size = value.max(Vector2(1, 1))
		_sync_size()

@onready var color_rect: ColorRect = $ColorRect
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	if collision_shape.shape:
		collision_shape.shape = collision_shape.shape.duplicate()
	_sync_size()

func _sync_size() -> void:
	if not is_node_ready():
		return
	color_rect.position = Vector2.ZERO
	color_rect.size = box_size
	if collision_shape.shape is RectangleShape2D:
		collision_shape.shape.size = box_size
		collision_shape.position = box_size / 2.0
