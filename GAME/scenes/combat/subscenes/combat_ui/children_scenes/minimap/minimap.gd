extends PanelContainer

const MINIMAP_MARKER_SCENE: Resource = preload("uid://dn1jug7gcu80j")

func _ready() -> void:
	SignalManager.on_new_game_started.connect(_on_new_game_started)
	SignalManager.on_add_minimap_marker.connect(_on_add_minimap_marker)
	#SignalManager.on_force_remove_minimap_marker.connect(_on_remove_minimap_marker)


func _on_new_game_started() -> void:
	for a: Actor in get_tree().get_nodes_in_group("player_actors"):
		_on_add_minimap_marker(a, Statics.MINIMAP_MARKER_TYPE.PLAYER_ACTOR)
	for m: Mob in get_tree().get_nodes_in_group("enemy_mobs"):
		_on_add_minimap_marker(m, Statics.MINIMAP_MARKER_TYPE.ENEMY_MOB)
	for o: Obstacle in get_tree().get_nodes_in_group("obstacle"):
		_on_add_minimap_marker(o, Statics.MINIMAP_MARKER_TYPE.OBSTACLE)


func _on_add_minimap_marker(node: Node2D, my_type: Statics.MINIMAP_MARKER_TYPE) -> void:
	var marker: MinimapMarker = MINIMAP_MARKER_SCENE.instantiate()
	marker.set_type(my_type)
	marker.host_node = node
	%Markers.add_child(marker)
	marker.update_position()


func _on_remove_minimap_marker() -> void:
	pass
