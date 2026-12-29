extends Node2D


var __valid_targets: Array[Node2D] = []


func _ready() -> void:
	SignalManager.on_game_state_changed.connect(_on_game_state_changed)
	SignalManager.do_select_next_aiming_target.connect(_on_select_next_aiming_target)
	SignalManager.do_refresh_potential_targets.connect(_do_refresh_potential_targets)
	SignalManager.on_object_selected.connect(_on_object_selected)


func _on_object_selected(n: Node2D) -> void:
	if GameStateManager.current_game_state == GameStateManager.GAME_STATE.PLAYER_IDLE:
		if n is Actor:
			__reset_valid_targets(n)
		else:
			for m: Node2D in __valid_targets:
				m.toggle_is_targetable(false)
			__valid_targets = []


func _on_game_state_changed(new_state: GameStateManager.GAME_STATE) -> void:
	if new_state == GameStateManager.GAME_STATE.PLAYER_AIMING:
		if not GameStateManager.activated_actor:
			push_error("PlayerAiming started without an activated actor")
		else:
			#MouseCursorHandler.update_default(MouseCursorHandler.MOUSE_CURSOR.AIMING)
			__reset_valid_targets(GameStateManager.activated_actor)
			
			if __valid_targets.size() == 0:
				SignalManager.do_print_message_to_log.emit("No valid targets within range", Statics.MSG_TYPE.ERROR)
				return


func _on_select_next_aiming_target() -> void:
	if __valid_targets.size() == 0: return
	
	var selected_index: int = -1
	if is_instance_valid(GameStateManager.selected_object) and GameStateManager.selected_object is Mob:
		selected_index = __valid_targets.find(GameStateManager.selected_object)
	
	if selected_index == -1:
		GameStateManager.try_select_object(__valid_targets[0])
	else:
		selected_index += 1
		if selected_index > __valid_targets.size() - 1:
			selected_index = 0
		GameStateManager.try_select_object(__valid_targets[selected_index])


func _do_refresh_potential_targets(a: Actor) -> void:
	if is_instance_valid(a):
		__reset_valid_targets(a)
	else:
		for n: Node2D in __valid_targets:
			if is_instance_valid(n):
				n.toggle_is_targetable(false)
		SignalManager.on_potential_targets_refesh_finished.emit()


func __reset_valid_targets(actor_override: Actor) -> void:
	self.__valid_targets = []
	var my_actor: Actor
	if is_instance_valid(actor_override):
		my_actor = actor_override
	elif is_instance_valid(GameStateManager.activated_actor):
		my_actor = actor_override
	else:
		push_error("no actor for player_aiming.__reset_valid_targets()")
		return
	
	var max_distance: float = (my_actor.max_attack_range + 0.5) * Statics.PIXELS_TO_UNITS_CONVERSION
	#var player_pos: Vector2 = my_actor.global_position
	#var player_facing: Statics.FACING = my_actor.current_facing()
	var all_targets: Array[Node] = get_tree().get_nodes_in_group("player_can_target")
	
	for n: Node in all_targets:
		if n is Mob or n is Obstacle:
			if Statics.target_is_targetable(my_actor, n, max_distance, $LosChecker):
				__valid_targets.append(n)
				n.toggle_is_targetable(true)
			else:
				n.toggle_is_targetable(false)
			
			#var dist: float = player_pos.distance_to(n.global_position)
			##print("%s facing correct: %s" % [n.display_name, ___actor_is_facing_target(player_pos, player_facing, n.global_position)])
			##print("%s has line of sight: %s" % [n.display_name, ___actor_has_line_of_sight(n, player_pos)])
			#if dist <= max_distance \
			#and ___actor_is_facing_target(player_pos, player_facing, n.global_position) \
			#and ___actor_has_line_of_sight(n, player_pos):
				#__valid_targets.append(n)
				#n.toggle_is_targetable(true)
			#else:
				#n.toggle_is_targetable(false)
		else:
			push_error("Unknown node class in group 'player_can_target': %s" % n)
	
	SignalManager.on_potential_targets_refesh_finished.emit()


#func ___actor_is_facing_target(actor_pos: Vector2, actor_facing: Statics.FACING, target_pos: Vector2) -> bool:
	##print("facing is %s" % Statics.FACING.keys()[actor_facing])
	#var direction: Vector2 = target_pos - actor_pos
	#var target_side: Statics.FACING = Statics.FACING.LEFT
	#if direction.x >= 0:
		#target_side = Statics.FACING.RIGHT
	#
	#return actor_facing == target_side
#
#
#func ___actor_has_line_of_sight(target: Node2D, actor_pos: Vector2) -> bool:
	#$LosChecker.global_position = actor_pos
	#$LosChecker.target_position = target.global_position - $LosChecker.global_position
	#if target is Mob:
		#$LosChecker.add_exception(target)
	#elif target is Obstacle:
		#$LosChecker.add_exception(target.pass_my_collision_body())
	#else:
		#push_error("unknown target type in player_aiming.___actor_has_line_of_sight")
	#
	#$LosChecker.force_raycast_update()
	#
	#if $LosChecker.is_colliding():
		#$LosChecker.clear_exceptions()
		#return false
	#else:
		#$LosChecker.clear_exceptions()
		#return true
