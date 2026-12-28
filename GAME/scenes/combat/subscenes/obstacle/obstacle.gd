extends Node2D
class_name Obstacle

signal on_health_changed(whoami: Obstacle, current_health: int, max_health: int)

var ___is_hovered: bool = false
var is_hovered: bool:
	get:
		return ___is_hovered
	set(value):
		___is_hovered = value
		MouseCursorHandler.toggle_hovering(value, self)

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

var __is_targetable: bool = false

func _ready() -> void:
	___current_health = max_health
	SignalManager.on_object_selected.connect(_on_object_selected)
	SignalManager.on_game_state_changed.connect(_on_game_state_changed)

func is_targetable() -> bool:
	return __is_targetable


func toggle_is_targetable(can_target: bool) -> void:
	__is_targetable = can_target
	if GameStateManager.current_game_state != GameStateManager.GAME_STATE.PLAYER_AIMING:
		%TargettingCrosshairs.visible = false
		return
	
	%TargettingCrosshairs.visible = can_target
	if GameStateManager.selected_object == self:
		$Sprite2D.self_modulate = Color.WHITE
		if can_target and GameStateManager.current_game_state == GameStateManager.GAME_STATE.PLAYER_AIMING:
			print("%s is now red from toggle_is_targetable" % self.display_name)
			%TargettingCrosshairs.self_modulate = Statics.ColorDict[Statics.COLORS.RED]
			#%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.WHITE]
	#elif self.is_hovered:
		#%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_50]
	else:
		$Sprite2D.self_modulate = Statics.ColorDict[Statics.COLORS.BLUE]
		#%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_75]


func pass_my_collision_body() -> StaticBody2D:
	return %StaticBody2D


func __die() -> void:
	push_error("obstacle.__die() not implemented")


#func _on_object_selected(n: Node2D) -> void:
	#if n == self:
		#$Sprite2D.self_modulate = Color.WHITE
	#else:
		#$Sprite2D.self_modulate = Statics.ColorDict[Statics.COLORS.BLUE]


func _on_game_state_changed(new_state: GameStateManager.GAME_STATE) -> void:
	var display_crosshairs: bool = (new_state == GameStateManager.GAME_STATE.PLAYER_AIMING)
	if display_crosshairs and is_targetable():
		%TargettingCrosshairs.visible = true
		if is_hovered:
			%TargettingCrosshairs.self_modulate = Statics.ColorDict[Statics.COLORS.WHITE]
			$Sprite2D.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_33]
		else:
			%TargettingCrosshairs.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_50]
			$Sprite2D.self_modulate = Statics.ColorDict[Statics.COLORS.BLUE]
	else:
		%TargettingCrosshairs.visible = false
		

func _on_object_selected(n: Node2D) -> void:
	# change crosshair colors
	if n == self:
		if GameStateManager.current_game_state == GameStateManager.GAME_STATE.PLAYER_AIMING\
		and is_targetable():
			print("objsel -- %s is now red" % self.display_name)
			$Sprite2D.self_modulate = Color.WHITE
			%TargettingCrosshairs.self_modulate = Statics.ColorDict[Statics.COLORS.RED]
		else:
			print("objsel -- %s is now white" % self.display_name)
			$Sprite2D.self_modulate = Color.WHITE
			%TargettingCrosshairs.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_75]
	elif self.is_hovered:
		print("objsel -- %s is now medium gray" % self.display_name)
		%TargettingCrosshairs.self_modulate = Statics.ColorDict[Statics.COLORS.WHITE]
		$Sprite2D.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_33]
	else:
		print("ojbsel -- %s is now dark gray" % self.display_name)
		%TargettingCrosshairs.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_50]
		$Sprite2D.self_modulate = Statics.ColorDict[Statics.COLORS.BLUE]


func _on_static_body_2d_mouse_entered() -> void:
	self.is_hovered = true
	if Statics.mouse_actions_enabled() or self.is_targetable():
		if GameStateManager.selected_object != self:
			print("hover -- %s is now medium gray" % self.display_name)
			%TargettingCrosshairs.self_modulate = Statics.ColorDict[Statics.COLORS.WHITE]
			$Sprite2D.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_33]


func _on_static_body_2d_mouse_exited() -> void:
	self.is_hovered = false
	if Statics.mouse_actions_enabled() or self.is_targetable():
		if GameStateManager.selected_object != self:
			print("hover -- %s is now dark gray" % self.display_name)
			%TargettingCrosshairs.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_50]
			$Sprite2D.self_modulate = Statics.ColorDict[Statics.COLORS.BLUE]


func _on_static_body_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if Statics.mouse_actions_enabled() or self.is_targetable():
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			GameStateManager.try_select_object(self)
