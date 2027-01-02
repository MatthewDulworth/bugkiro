class_name Detector
extends Area2D

@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var raycast: RayCast2D = $RayCast2D
signal player_found(player: Player)
signal player_lost

var _player_in_range = false
var _player: Player
var _player_visible = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
func _on_body_entered(body: Node2D):
	if body is Player:
		_player_in_range = true
		_player = body

func _on_body_exited(body: Node2D):
	if body is Player:
		_player_in_range = false
		player_lost.emit()

func _physics_process(_delta: float) -> void:
	if _player_in_range:
		raycast.target_position = raycast.to_local(_player.global_position)
		
		if raycast.is_colliding() and raycast.get_collider() is Player:
			if not _player_visible:
				player_found.emit(_player)
			_player_visible = true
		else:
			if _player_visible:
				player_lost.emit()
			_player_visible = false
	else:
		if _player_visible:
				player_lost.emit()
		_player_visible = false
