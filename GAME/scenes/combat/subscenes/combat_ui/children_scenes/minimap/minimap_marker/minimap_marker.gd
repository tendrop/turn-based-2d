extends Node2D
class_name MinimapMarker


var host_node: Node2D = null


func set_type(my_type: Statics.MINIMAP_MARKER_TYPE) -> void:
	match my_type:
		Statics.MINIMAP_MARKER_TYPE.PLAYER_ACTOR:
			pass
		Statics.MINIMAP_MARKER_TYPE.ENEMY_MOB:
			pass
		Statics.MINIMAP_MARKER_TYPE.OBSTACLE:
			pass


func update_position() -> void:
	if is_instance_valid(host_node):
		self.global_position = host_node.global_position / Statics.MINIMAP_ZOOMING_FACTOR
	else:
		queue_free()
