extends CanvasLayer
class_name CombatUi

var __current_selected: Node2D

func _ready() -> void:
	SignalManager.on_object_selected.connect(_on_object_selected)
	SignalManager.on_game_state_changed.connect(_on_game_state_changed)
	SignalManager.on_action_count_changed.connect(_on_action_count_changed)
	SignalManager.on_show_hover_label_changed.connect(_on_show_hover_label_changed)


func _process(_delta: float) -> void:
	if %HoverLabelContainer.visible:
		%HoverLabelContainer.position = get_viewport().get_mouse_position() + Vector2(12, 26)  


func _on_show_hover_label_changed(msg: String) -> void:
	if msg == "":
		%HoverLabelContainer.visible = false
	else:
		%HoverLabel.text = msg
		%HoverLabelContainer.reset_size()
		%HoverLabelContainer.position = get_viewport().get_mouse_position() + Vector2(12, 26)
		%HoverLabelContainer.visible = true


func _on_game_state_changed(new_state: GameStateManager.GAME_STATE) -> void:
	match new_state:
		GameStateManager.GAME_STATE.ENEMY_TURN:
			%TurnBanner.text = "OPPOSITION RESPONSE"
			%TurnBanner.self_modulate = Statics.ColorDict[Statics.COLORS.RED]
			%TurnBanner.visible = true
			RenderingServer.set_default_clear_color(Color("#0f0000"))
			%TurnBannerTimer.start()
		GameStateManager.GAME_STATE.PLAYER_IDLE:
			if GameStateManager.previous_game_state == GameStateManager.GAME_STATE.ENEMY_TURN:
				%TurnBanner.text = "BEGIN CYCLE #%d" % GameStateManager.current_cycle
				%TurnBanner.self_modulate = Statics.ColorDict[Statics.COLORS.INDIGLO]
				%TurnBanner.visible = true
				RenderingServer.set_default_clear_color(Color("#000000"))
				%TurnBannerTimer.start()


func _on_action_count_changed(current_actions: int, max_actions: int) -> void:
	if GameStateManager.current_game_state != GameStateManager.GAME_STATE.ENEMY_TURN:
		%TurnBanner.text = "Begin Action #%d of %d" % [current_actions, max_actions]
		%TurnBanner.self_modulate = Color.WHITE
		%TurnBanner.visible = true
		RenderingServer.set_default_clear_color(Color("#000000"))
		%TurnBannerTimer.start()


func _on_object_selected(n: Node2D) -> void:
	if is_instance_valid(n):
		%SelectedName.text = n.display_name
		%SelectedIntegrity.text = "Integrity: %d/%d" % [n.current_health, n.max_health]
		%SelectedArmor.text = "A.R.M.O.R.: %d" % n.front_armor
		if is_instance_valid(__current_selected):
			__current_selected.on_health_changed.disconnect(_on_selection_health_changed)
		n.on_health_changed.connect(_on_selection_health_changed)
		__current_selected = n
		%SelectionInfoContainer.visible = true
	else:
		%SelectionInfoContainer.visible = false


func _on_turn_banner_timer_timeout() -> void:
	%TurnBanner.visible = false
	

func _on_selection_health_changed(n: Node2D, current_health: int, max_health: int) -> void:
	%SelectedIntegrity.text = "%d/%d" % [n.current_health, n.max_health]
