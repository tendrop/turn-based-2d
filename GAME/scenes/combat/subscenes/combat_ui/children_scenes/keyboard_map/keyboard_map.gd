extends PanelContainer
class_name KeyboardMap

var header_box: StyleBoxFlat 
var default_color: Color = Statics.ColorDict[Statics.COLORS.GRAY_85]


func _ready() -> void:
	# start with idle text
	%KeyboardSetupLabel.text = "Determine Action (%d of %d)" % [
		GameStateManager.current_action_number,
		GameStateManager.max_actions
	]
	SignalManager.on_game_state_changed.connect(_on_game_state_changed)
	SignalManager.on_action_count_changed.connect(_on_action_count_changed)
	SignalManager.on_actor_activated.connect(_on_actor_activated)
	header_box = %HeaderPanel.get_theme_stylebox("panel")


func _on_action_count_changed(current_actions: int, max_actions: int) -> void:
	if GameStateManager.current_game_state == GameStateManager.GAME_STATE.PLAYER_IDLE:
		%KeyboardSetupLabel.text = "Determine Action (%d of %d)" % [
			current_actions,
			max_actions
		]


func _on_actor_activated(a: Actor) -> void:
	if a != null and GameStateManager.current_game_state == GameStateManager.GAME_STATE.PLAYER_ACTOR_ACTIVATED:
		%KeyboardSetupLabel.text = "%s: Select Actor Task (%d of 2)" % [
				a.display_name,
				GameStateManager.current_player_task_count
			]


func _on_game_state_changed(new_state: GameStateManager.GAME_STATE) -> void:
	header_box.bg_color = default_color
	%KeyboardSetupLabel.self_modulate = Color.WHITE
	match new_state:
		GameStateManager.GAME_STATE.PLAYER_MOVING, \
		GameStateManager.GAME_STATE.ENEMY_TURN, \
		GameStateManager.GAME_STATE.PLAYER_ATTACKING:
			self.visible = false
			
		GameStateManager.GAME_STATE.PLAYER_IDLE:
			%KeyboardSetupLabel.text = "Determine Action (%d of %d)" % [
				GameStateManager.current_action_number,
				GameStateManager.max_actions
			]
			self.visible = true
			
		GameStateManager.GAME_STATE.PLAYER_ACTOR_ACTIVATED:
			%KeyboardSetupLabel.text = "%s: Select Actor Task (%d of 2)" % [
				GameStateManager.activated_actor.display_name,
				GameStateManager.current_player_task_count
			]
			__activation_header_colors()
			self.visible = true
			
		GameStateManager.GAME_STATE.PLAYER_PLOTTING_MOVEMENT:
			%KeyboardSetupLabel.text = "Plot Movement Path"
			__activation_header_colors()
			self.visible = true
		
		GameStateManager.GAME_STATE.PLAYER_AIMING:
			%KeyboardSetupLabel.text = "Select Target"
			__activation_header_colors()
			self.visible = true
		
		_:
			%KeyboardSetupLabel.text = GameStateManager.GAME_STATE.keys()[new_state]
			self.visible = true


func __activation_header_colors() -> void:
	header_box.bg_color = Statics.ColorDict[Statics.COLORS.INDIGLO]
	%KeyboardSetupLabel.self_modulate = Color.BLACK
