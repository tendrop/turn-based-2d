extends Node
class_name KeyHandler


func _unhandled_input(event: InputEvent) -> void:

	if event.is_action_pressed("ui_focus_next"):
		match GameStateManager.current_game_state:
			GameStateManager.GAME_STATE.PLAYER_IDLE:
				SignalManager.do_select_next_player_actor.emit()
				get_viewport().set_input_as_handled()
			GameStateManager.GAME_STATE.PLAYER_ACTOR_ACTIVATED:
				if GameStateManager.current_player_task_count != GameStateManager.PLAYER_TASK_COUNT.SECOND:
					SignalManager.do_select_next_player_actor.emit()
					get_viewport().set_input_as_handled()
			GameStateManager.GAME_STATE.PLAYER_AIMING:
				SignalManager.do_select_next_aiming_target.emit()
				get_viewport().set_input_as_handled()
	
	elif event is InputEventMouseButton and event.pressed:
		#get_viewport().gui_release_focus()
		match (event as InputEventMouseButton).button_index:
			MOUSE_BUTTON_LEFT:
				match GameStateManager.current_game_state:
					GameStateManager.GAME_STATE.PLAYER_PLOTTING_MOVEMENT:
						get_viewport().gui_release_focus()
						SignalManager.on_world_left_clicked.emit()
