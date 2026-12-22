class_name MouseCursorHandler

enum MOUSE_CURSOR { ARROW, DRAGGING, MVMT_PLOTTING, AIMING }


static func toggle_hovering(is_hovering: bool) -> void:
	# when dragging, ignore hover changes
	if GameStateManager.current_cursor_dragging:
		return
	
	match GameStateManager.current_game_state:
		GameStateManager.GAME_STATE.PLAYER_AIMING:
			if is_hovering:
				## TODO red
				Input.set_default_cursor_shape(Input.CURSOR_CROSS)
			else:
				Input.set_default_cursor_shape(Input.CURSOR_CROSS)
		
		GameStateManager.GAME_STATE.PLAYER_IDLE, GameStateManager.GAME_STATE.PLAYER_ACTOR_ACTIVATED:
			if is_hovering:
				Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
			else:
				Input.set_default_cursor_shape(Input.CURSOR_ARROW)


static func update_default(my_cursor: MOUSE_CURSOR) -> void:
	if my_cursor == MOUSE_CURSOR.DRAGGING:
		# always allow drag cursor from mouse right-click
		Input.set_default_cursor_shape(Input.CURSOR_DRAG)
		GameStateManager.current_cursor_dragging = true
		return

	GameStateManager.current_cursor_dragging = false
	
	match GameStateManager.current_game_state:
		GameStateManager.GAME_STATE.PLAYER_AIMING:
			# when aiming, only ever show crosshair cursor
			if my_cursor == MOUSE_CURSOR.AIMING:
				Input.set_default_cursor_shape(Input.CURSOR_CROSS)
		
		GameStateManager.GAME_STATE.PLAYER_PLOTTING_MOVEMENT:
			if my_cursor == MOUSE_CURSOR.MVMT_PLOTTING:
				Input.set_default_cursor_shape(Input.CURSOR_CROSS)
		
		_:
			if my_cursor == MOUSE_CURSOR.ARROW:
				Input.set_default_cursor_shape(Input.CURSOR_ARROW)
