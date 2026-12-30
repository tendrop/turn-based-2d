extends KeyboardMapButton
class_name E_KeyboardMapButton

func _ready() -> void:
	super._ready()
	SignalManager.on_object_selected.connect(_on_object_selected)
	SignalManager.on_potential_targets_refesh_finished.connect(_on_potential_targets_refresh_finished)


func _on_game_state_changed(new_state: GameStateManager.GAME_STATE) -> void:
	match new_state:
		GameStateManager.GAME_STATE.PLAYER_ACTOR_ACTIVATED:
			%CurrentAction.text = "Attack"
			toggle_enabled(true)
		GameStateManager.GAME_STATE.PLAYER_AIMING:
			await get_tree().create_timer(0.2).timeout
			%CurrentAction.text = "Confirm\nAttack"
			toggle_enabled(
				is_instance_valid(GameStateManager.selected_object)
				and GameStateManager.selected_object.has_method("is_targetable")
				and GameStateManager.selected_object.is_targetable()
			)
		_:
			%CurrentAction.text = ""
			self.disabled = true


func _on_object_selected(n: Node2D) -> void:
	if n and GameStateManager.current_game_state == GameStateManager.GAME_STATE.PLAYER_AIMING:
		toggle_enabled(true)


func _on_potential_targets_refresh_finished() -> void:
	if GameStateManager.current_game_state == GameStateManager.GAME_STATE.PLAYER_AIMING:
		toggle_enabled(
			GameStateManager.selected_object is Mob
			and GameStateManager.selected_object.is_targetable()
		)


func _on_pressed() -> void:
	super._on_pressed()
	match GameStateManager.current_game_state:
		GameStateManager.GAME_STATE.PLAYER_ACTOR_ACTIVATED:
			GameStateManager.start_player_task(Statics.PLAYER_TASK.ATTACK)
		GameStateManager.GAME_STATE.PLAYER_AIMING:
			GameStateManager.try_start_player_attacking()
		_:
			push_error("%s was pressed but did not have an action assigned")
