extends Node2D
class_name Obstacle

enum SPRITE_COLORING { HOVER, IDLE, SELECTED, TARGETED }

signal on_health_changed(whoami: Obstacle, current_health: int, max_health: int)

var ___is_hovered: bool = false
var is_hovered: bool:
	get:
		return ___is_hovered
	set(value):
		___is_hovered = value
		MouseCursorHandler.toggle_hovering(value, self)

var display_name: String = "Obstacle"

var max_health: int = 25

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
	$HpLabel.text = "%d" % max_health
	SignalManager.on_object_selected.connect(_on_object_selected)
	SignalManager.on_game_state_changed.connect(_on_game_state_changed)
	__color_sprite(SPRITE_COLORING.IDLE)


func is_targetable() -> bool:
	return __is_targetable


func toggle_is_targetable(can_target: bool) -> void:
	__is_targetable = can_target
	if GameStateManager.current_game_state != GameStateManager.GAME_STATE.PLAYER_AIMING:
		%TargettingCrosshairs.visible = false
		return
	
	#print("changing b/c targetable toggle")
	%TargettingCrosshairs.visible = can_target
	if GameStateManager.selected_object == self:
		if can_target and GameStateManager.current_game_state == GameStateManager.GAME_STATE.PLAYER_AIMING:
			__color_sprite(SPRITE_COLORING.TARGETED)
		else:
			__color_sprite(SPRITE_COLORING.SELECTED)
	elif is_hovered:
		__color_sprite(SPRITE_COLORING.HOVER)
	else:
		__color_sprite(SPRITE_COLORING.IDLE)


func pass_my_collision_body() -> StaticBody2D:
	return %StaticBody2D


func get_side_global_position(my_side: Statics.FACING) -> Vector2:
	if my_side == Statics.FACING.LEFT:
		return %LeftSideMarker.global_position
	else:
		return %RightSideMarker.global_position


func __die() -> void:
	if GameStateManager.selected_object == self:
		GameStateManager.try_select_object(null)
	SignalManager.do_make_large_explosion.emit(self.global_position, Statics.COLORS.BLUE)
	$AnimationPlayer.play("death")


func __death_animation_finished() -> void:
	SignalManager.do_print_message_to_log.emit("%s was destroyed" % self.display_name, Statics.MSG_TYPE.INFO)
	queue_free()

func _on_game_state_changed(new_state: GameStateManager.GAME_STATE) -> void:
	#print("changing b/c of game_state")
	var display_crosshairs: bool = (new_state == GameStateManager.GAME_STATE.PLAYER_AIMING)
	if display_crosshairs and is_targetable():
		%TargettingCrosshairs.visible = true
		if GameStateManager.selected_object == self:
			__color_sprite(SPRITE_COLORING.TARGETED)
		elif is_hovered:
			__color_sprite(SPRITE_COLORING.HOVER)
		else:
			__color_sprite(SPRITE_COLORING.IDLE)
	else:
		%TargettingCrosshairs.visible = false
		

func _on_object_selected(n: Node2D) -> void:
	#print("changing b/c of obj selected")
	# change crosshair colors
	if n == self:
		if GameStateManager.current_game_state == GameStateManager.GAME_STATE.PLAYER_AIMING\
		and is_targetable():
			__color_sprite(SPRITE_COLORING.TARGETED)
		else:
			__color_sprite(SPRITE_COLORING.SELECTED)
	elif self.is_hovered:
		__color_sprite(SPRITE_COLORING.HOVER)
	else:
		__color_sprite(SPRITE_COLORING.IDLE)
		

func __color_sprite(my_color: SPRITE_COLORING) -> void:
	#print(" -- changed to %s" % SPRITE_COLORING.keys()[my_color])
	match my_color:
		SPRITE_COLORING.IDLE:
			%TargettingCrosshairs.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_66]
			$Sprite2D.self_modulate = Statics.ColorDict[Statics.COLORS.BLUE]
		SPRITE_COLORING.HOVER:
			%TargettingCrosshairs.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_50]
			$Sprite2D.self_modulate = Statics.ColorDict[Statics.COLORS.BLUE_HOVER]
		SPRITE_COLORING.SELECTED:
			$Sprite2D.self_modulate = Statics.ColorDict[Statics.COLORS.YELLOW]
		SPRITE_COLORING.TARGETED:
			%TargettingCrosshairs.self_modulate = Statics.ColorDict[Statics.COLORS.RED]
			$Sprite2D.self_modulate = Statics.ColorDict[Statics.COLORS.BLUE]


func _on_static_body_2d_mouse_entered() -> void:
	self.is_hovered = true
	if Statics.mouse_actions_enabled() or self.is_targetable():
		if GameStateManager.selected_object != self:
			#print("hover start")
			__color_sprite(SPRITE_COLORING.HOVER)


func _on_static_body_2d_mouse_exited() -> void:
	self.is_hovered = false
	if Statics.mouse_actions_enabled() or self.is_targetable():
		if GameStateManager.selected_object != self:
			#print("hover stop")
			__color_sprite(SPRITE_COLORING.IDLE)


func _on_static_body_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if Statics.mouse_actions_enabled() or self.is_targetable():
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			GameStateManager.try_select_object(self)
