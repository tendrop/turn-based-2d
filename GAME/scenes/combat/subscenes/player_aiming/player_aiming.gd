extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	SignalManager.on_game_state_changed.connect(_on_game_state_changed)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_game_state_changed(new_state: GameStateManager.GAME_STATE) -> void:
	if new_state == GameStateManager.GAME_STATE.PLAYER_AIMING:
		__initialize_aiming_mode()


func __initialize_aiming_mode() -> void:
	if not GameStateManager.activated_actor:
		push_error("PlayerAiming started without an activated actor")
		return
	
	var valid_targets: Array[Mob] = ___get_valid_targets()
	
	if valid_targets.size() == 0:
		SignalManager.on_print_message_to_log.emit("No valid targets within range", Statics.MSG_TYPE.ERROR)
		return
	
	for mob: Mob in valid_targets:
		# TODO: check line-of-sight
		# if has line-of-sight, make targetable and draw gray line to it
		# if no LoS, then draw gray line to target and put exclamation point at blocker
		push_warning("make '%s' targettable" % mob.display_name)


func ___get_valid_targets() -> Array[Mob]:
	var valid_targets: Array[Mob] = []
	var max_distance: float = (GameStateManager.activated_actor.max_attack_range + 0.5) * Statics.PIXELS_TO_UNITS_CONVERSION
	var player_pos: Vector2 = GameStateManager.activated_actor.global_position
	var all_targets: Array[Node] = get_tree().get_nodes_in_group("enemy_mobs")
	
	for n: Node in all_targets:
		if n is Mob:
			var dist: float = player_pos.distance_to(n.global_position)
			if dist <= max_distance:
				valid_targets.append(n)
	
	return valid_targets
