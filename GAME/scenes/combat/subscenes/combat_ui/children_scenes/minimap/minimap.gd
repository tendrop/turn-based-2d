extends PanelContainer
class_name Minimap

const MINIMAP_MARKER_SCENE: Resource = preload("uid://dn1jug7gcu80j")

var __hostToMarker: Dictionary[Node2D, MinimapMarker] = {}

var __movingNode: Node2D = null

func _ready() -> void:
	SignalManager.on_new_game_started.connect(_on_new_game_started)
	SignalManager.on_add_minimap_marker.connect(_on_add_minimap_marker)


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
	__hostToMarker[node] = marker
	if node.has_signal("on_movement_toggled"):
		node.on_movement_toggled.connect(_on_movement_toggled)
	node.on_health_changed.connect(_on_marker_health_changed)
	%Markers.add_child(marker)
	marker.update_position()


func _on_marker_health_changed(n: Node2D, current_health: int, _max_health: int) -> void:
	if current_health == 0:
		__hostToMarker[n].queue_free()
		__hostToMarker.erase(n)


func _on_movement_toggled(n: Node2D, is_moving: bool) -> void:
	if is_moving:
		__movingNode = n
		$UpdateTimer.start()
	else:
		$UpdateTimer.stop()
		if is_instance_valid(__movingNode):
			__hostToMarker[__movingNode].update_position()


func _on_update_timer_timeout() -> void:
	if is_instance_valid(__movingNode):
		__hostToMarker[__movingNode].update_position()
	else:
		$UpdateTimer.stop()
