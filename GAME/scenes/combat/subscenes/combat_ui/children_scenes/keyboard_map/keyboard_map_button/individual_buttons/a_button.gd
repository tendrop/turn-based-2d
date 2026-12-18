extends KeyboardMapButton
class_name A_KeyboardMapButton


func _ready() -> void:
	super._ready()
	SignalManager.on_object_selectedo.connect(_on_object_selected)
	%CurrentAction.text = "Switch\nFacing"
	toggle_enabled(false)


func _on_object_selected(n: Node2D) -> void:
	if n is Actor or is_instance_valid(GameStateManager.activated_actor):
		toggle_enabled(true)
	else:
		toggle_enabled(false)


func _on_game_state_changed(new_state: GameStateManager.GAME_STATE) -> void:
	match new_state:
		GameStateManager.GAME_STATE.PLAYER_IDLE:
			toggle_enabled(GameStateManager.selected_object is Actor)
		GameStateManager.GAME_STATE.PLAYER_ACTOR_ACTIVATED, \
		GameStateManager.GAME_STATE.PLAYER_PLOTTING_MOVEMENT:
			toggle_enabled(true)


func _on_pressed() -> void:
	super._on_pressed()
	if GameStateManager.activated_actor is Actor:
		GameStateManager.activated_actor.switch_facing()
	elif GameStateManager.selected_object is Actor:
		GameStateManager.selected_object.switch_facing()
	#match GameStateManager.current_game_state:
		#_:
			#push_error("%s was pressed but did not have an action assigned")
