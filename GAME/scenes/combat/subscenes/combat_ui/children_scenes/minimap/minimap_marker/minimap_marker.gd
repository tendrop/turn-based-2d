extends Node2D
class_name MinimapMarker

const SQUARE_MINIMAP_MARKER = preload("uid://dcm28gqbymvq2")
const CIRCLE_MINIMAP_MARKER = preload("uid://dg1607td1ng40")

var host_node: Node2D = null
var __marker_type: Statics.MINIMAP_MARKER_TYPE = Statics.MINIMAP_MARKER_TYPE.PLAYER_ACTOR

func set_type(my_type: Statics.MINIMAP_MARKER_TYPE) -> void:
	__marker_type = my_type
	match my_type:
		Statics.MINIMAP_MARKER_TYPE.PLAYER_ACTOR:
			self.texture = CIRCLE_MINIMAP_MARKER
		Statics.MINIMAP_MARKER_TYPE.ENEMY_MOB:
			self.texture = CIRCLE_MINIMAP_MARKER
		Statics.MINIMAP_MARKER_TYPE.OBSTACLE:
			self.texture = SQUARE_MINIMAP_MARKER
	
	self.reset_color()


func reset_color(force_selcted: bool = false) -> void:
	if force_selcted:
		self.self_modulate = Statics.ColorDict[Statics.COLORS.PLAYER_SELECT]
	else:
		match __marker_type:
			Statics.MINIMAP_MARKER_TYPE.PLAYER_ACTOR:
				self.self_modulate = Statics.ColorDict[Statics.COLORS.INDIGLO]
			Statics.MINIMAP_MARKER_TYPE.ENEMY_MOB:
				self.self_modulate = Statics.ColorDict[Statics.COLORS.ORANGE]
			Statics.MINIMAP_MARKER_TYPE.OBSTACLE:
				self.self_modulate = Statics.ColorDict[Statics.COLORS.BLUE]

func update_position() -> void:
	if is_instance_valid(host_node):
		#print("%s at %s" % [host_node.display_name, host_node.global_position])
		#print("  --- converts to %s" % (host_node.global_position / Statics.PIXELS_TO_UNITS_CONVERSION))
		self.global_position = (host_node.global_position / Statics.PIXELS_TO_UNITS_CONVERSION) * Statics.MINIMAP_ZOOMING_FACTOR
	else:
		queue_free()
