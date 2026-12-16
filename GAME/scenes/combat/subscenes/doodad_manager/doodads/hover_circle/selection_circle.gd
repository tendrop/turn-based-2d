extends Sprite2D
class_name SelectionCircle


func _ready() -> void:
	#SignalManager.on_game_state_changed.connect(_on_game_state_changed)
	#SignalManager.on_object_selected.connect(_on_object_selected)
	#SignalManager.on_object_selection_cleared.connect(_on_object_selection_cleared)
	pass


func _on_object_selected(n: Node2D) -> void:
	if n:
		self.visible = true
		self.set_deferred("global_position", n.global_position)
	else:
		self.visible = false


func _on_object_selection_cleared() -> void:
	self.visible = false


func _on_game_state_changed(new_state: GameStateManager.GAME_STATE) -> void:
	match new_state:
		GameStateManager.GAME_STATE.PLAYER_AIMING:
			self.self_modulate = Statics.ColorDict[Statics.COLORS.RED]
		_:
			self.self_modulate = Color.WHITE
		
