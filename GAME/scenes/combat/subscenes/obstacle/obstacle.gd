extends Node2D
class_name Obstacle

signal on_health_changed(whoami: Obstacle, current_health: int, max_health: int)

var __is_hovered: bool = false

var display_name: String = "Obstacle"

var max_health: int = 20

var ___current_health: int = 0
var current_health: int:
	get:
		return ___current_health
	set(value):
		var prev_health: int = ___current_health
		___current_health = clampi(value, 0, max_health)
		on_health_changed.emit(self, ___current_health, max_health)
		
		# floating combat text
		if prev_health == ___current_health:
			SignalManager.do_make_floating_combat_text.emit(
				self.global_position,
				"0", 
				Statics.COLORS.YELLOW)
		elif prev_health > ___current_health:
			SignalManager.do_make_floating_combat_text.emit(
				self.global_position,
				"%d" % (___current_health - prev_health),
				Statics.COLORS.RED
			)
		else:
			SignalManager.do_make_floating_combat_text.emit(
				self.global_position,
				"+%d" % (___current_health - prev_health),
				Statics.COLORS.WHITE
			)
		
		if ___current_health == 0:
			__die()
		else:
			$HpLabel.text = "%d" % ___current_health


func _ready() -> void:
	___current_health = max_health
	SignalManager.on_object_selected.connect(_on_object_selected)

func __die() -> void:
	push_error("obstacle.__die() not implemented")


func _on_object_selected(n: Node2D) -> void:
	if n == self:
		$Sprite2D.self_modulate = Color.WHITE
	else:
		$Sprite2D.self_modulate = Statics.ColorDict[Statics.COLORS.BLUE]


func _on_static_body_2d_mouse_entered() -> void:
	if Statics.mouse_actions_enabled():
		__is_hovered = true
		if GameStateManager.selected_object != self:
			Statics.handle_mouse_cursor(Input.CURSOR_POINTING_HAND)


func _on_static_body_2d_mouse_exited() -> void:
	if Statics.mouse_actions_enabled():
		__is_hovered = false
		Statics.handle_mouse_cursor(Input.CURSOR_ARROW)


func _on_static_body_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if Statics.mouse_actions_enabled():
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			GameStateManager.try_select_object(self)
