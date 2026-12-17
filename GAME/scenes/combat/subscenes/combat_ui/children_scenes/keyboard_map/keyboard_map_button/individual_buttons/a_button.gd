extends KeyboardMapButton
class_name A_KeyboardMapButton


func _ready() -> void:
	super._ready()
	SignalManager.on_object_selected.connect(_on_object_selected)
	%CurrentAction.text = "Switch\nFacing"
	toggle_enabled(false)


func _on_object_selected(n: Node2D) -> void:
	if n is Actor:
		toggle_enabled(true)
	else:
		toggle_enabled(false)


func _on_game_state_changed(_new_state: GameStateManager.GAME_STATE) -> void:
	return
	#match new_state:
		#_:
			#%CurrentAction.text = ""
			#self.disabled = true


func _on_pressed() -> void:
	super._on_pressed()
	if GameStateManager.selected_object is Actor:
		GameStateManager.selected_object.switch_facing()
	#match GameStateManager.current_game_state:
		#_:
			#push_error("%s was pressed but did not have an action assigned")
