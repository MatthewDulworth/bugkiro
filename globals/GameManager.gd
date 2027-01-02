extends Node

var player_node: Player

func _ready() -> void:
	get_tree().scene_changed.connect(_on_scene_changed)
	call_deferred("_on_scene_changed")

func _on_scene_changed() -> void:
	var player_nodes := get_tree().get_nodes_in_group("player")
	
	if player_nodes.size() != 1:
		print("No player found")
	elif player_nodes[0] is Player:
		player_node = player_nodes[0]
	else:
		print("Non-player node in players group")
