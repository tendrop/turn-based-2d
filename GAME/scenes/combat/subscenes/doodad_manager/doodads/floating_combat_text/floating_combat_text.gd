extends Node2D
class_name FloatingCombatText


var active: bool = false


func show_label(global_pos: Vector2, my_text: String, my_color: Statics.COLORS) -> void:
	self.active = true
	self.visible = true
	$Label.text = my_text
	$Label.add_theme_color_override("font_color", Statics.ColorDict[my_color])
	self.global_position = global_pos
	$AnimationPlayer.play("show_label")


## called at end of "show_label" animation
func animation_finished() -> void:
	self.visible = false
	self.active = false
