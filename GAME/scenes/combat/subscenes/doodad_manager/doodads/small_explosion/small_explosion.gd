extends CPUParticles2D
class_name SmallExplosion

var active: bool = false


func explode(global_loc: Vector2, my_color: Statics.COLORS) -> void:
	self.active = true
	self.global_position = global_loc
	self.color = Statics.ColorDict[my_color]
	self.visible = true
	self.restart()
	self.emitting = true


func _on_finished() -> void:
	self.visible = false
	self.active = false
