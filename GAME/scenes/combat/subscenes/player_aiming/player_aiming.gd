extends Node2D

#const LOS_BLOCKER_SPRITE: Resource = preload("uid://ojxdqcp25wn8")
#var __used_blocker_sprites: Array[Sprite2D] = []

var __valid_targets: Array[Mob] = []


func _ready() -> void:
	SignalManager.on_game_state_changed.connect(_on_game_state_changed)
	SignalManager.on_select_next_aiming_target.connect(_on_select_next_aiming_target)
	SignalManager.do_refresh_potential_targets.connect(_do_refresh_potential_targets)
	SignalManager.on_object_selectedo.connect(_on_object_selected)


#func _draw() -> void:
	#if not GameStateManager.activated_actor or __valid_targets.size() == 0:
		#return
	#
	#var actor_pos: Vector2 = GameStateManager.activated_actor.position
	#
	## find valid targets that also currently have LoS
	#var true_valid_targets: Array[Mob] = []
	#
	#for mob: Mob in __valid_targets:
		#if __actor_has_line_of_sight(mob, actor_pos):
			#mob.toggle_is_targetable(true)
			#__draw_new_line(actor_pos, mob.position, true)
			#true_valid_targets.append(mob)
	#
	#__valid_targets = true_valid_targets
	#if __valid_targets.size() == 0:
		#SignalManager.on_print_message_to_log.emit("No targets in line-of-sight", Statics.MSG_TYPE.ERROR)




#func __add_los_blocker_sprite(global_pos: Vector2) -> void:
	#var sprite: Sprite2D = LOS_BLOCKER_SPRITE.instantiate()
	#sprite.global_position = global_pos
	#__used_blocker_sprites.append(sprite)
	#add_child(sprite)


#func __draw_new_line(start_pos: Vector2, end_pos: Vector2, offset_line_end: bool) -> void:
	#var direction: Vector2 = end_pos - start_pos
	#if direction.length() > 0:
		#direction = direction.normalized()
		#var line_start: Vector2 = start_pos + (direction * 23)
		#
		#var line_end: Vector2
		#var line_color: Color
		#if offset_line_end:
			#line_end = end_pos - (direction * 23)
			#line_color = Statics.ColorDict[Statics.COLORS.GRAY_50]
		#else:
			#line_end = end_pos
			#line_color = Statics.ColorDict[Statics.COLORS.GRAY_75]
#
		#draw_line(
			#line_start,
			#line_end,
			#line_color,
			#1.0,
			#true
		#)

func _on_object_selected(n: Node2D) -> void:
	if GameStateManager.current_game_state == GameStateManager.GAME_STATE.PLAYER_IDLE:
		if n is Actor:
			__reset_valid_targets(n)
		else:
			for m: Mob in __valid_targets:
				m.toggle_is_targetable(false)
			__valid_targets = []


func _on_game_state_changed(new_state: GameStateManager.GAME_STATE) -> void:
	if new_state == GameStateManager.GAME_STATE.PLAYER_AIMING:
		if not GameStateManager.activated_actor:
			push_error("PlayerAiming started without an activated actor")
		else:
			Statics.handle_mouse_cursor(Input.CURSOR_CROSS)
			__reset_valid_targets(GameStateManager.activated_actor)
			
			if __valid_targets.size() == 0:
				SignalManager.on_print_message_to_log.emit("No valid targets within range", Statics.MSG_TYPE.ERROR)
				return
			
	#__initialize_aiming_mode()
	#else:
		##for m: Sprite2D in __used_blocker_sprites:
			##m.queue_free()
		##__used_blocker_sprites = []
		#for m in __valid_targets:
			#m.toggle_is_targetable(false)
		#__valid_targets = []
		##self.queue_redraw()


func _on_select_next_aiming_target() -> void:
	if __valid_targets.size() == 0: return
	
	var selected_index: int = __valid_targets.find(GameStateManager.selected_object)
	if selected_index == -1:
		SignalManager.on_object_selected.emit(__valid_targets[0])
	else:
		selected_index += 1
		if selected_index > __valid_targets.size() - 1:
			selected_index = 0
		SignalManager.on_object_selected.emit(__valid_targets[selected_index])


func _do_refresh_potential_targets(a: Actor) -> void:
	if is_instance_valid(a):
		__reset_valid_targets(a)
	else:
		for m: Mob in __valid_targets:
			m.toggle_is_targetable(false)
		SignalManager.on_potential_targets_refesh_finished.emit()

#func __initialize_aiming_mode() -> void:
	#if not GameStateManager.activated_actor:
		#push_error("PlayerAiming started without an activated actor")
		#return
	#
	#Statics.handle_mouse_cursor(Input.CURSOR_CROSS)
	#__reset_valid_targets()
	#
	#if __valid_targets.size() == 0:
		#SignalManager.on_print_message_to_log.emit("No valid targets within range", Statics.MSG_TYPE.ERROR)
		#return
	
	#for mob: Mob in __valid_targets:
		## TODO: check line-of-sight
		## if has line-of-sight, make targetable and draw gray line to it
		## if no LoS, then draw gray line to target and put exclamation point at blocker
		#push_warning("make '%s' targettable" % mob.display_name)
	
	# draw lead lines to each target
	#self.queue_redraw()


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
	var player_pos: Vector2 = my_actor.global_position
	var player_facing: Statics.FACING = my_actor.current_facing()
	var all_targets: Array[Node] = get_tree().get_nodes_in_group("enemy_mobs")
	
	for n: Node in all_targets:
		if n is Mob:
			var dist: float = player_pos.distance_to(n.global_position)
			if dist <= max_distance \
			and ___player_is_facing_mob(player_pos, player_facing, n.global_position) \
			and ___actor_has_line_of_sight(n, player_pos):
				__valid_targets.append(n)
				n.toggle_is_targetable(true)
			else:
				n.toggle_is_targetable(false)
	
	SignalManager.on_potential_targets_refesh_finished.emit()


func ___player_is_facing_mob(actor_pos: Vector2, actor_facing: Statics.FACING, mob_pos: Vector2) -> bool:
	#print("facing is %s" % Statics.FACING.keys()[actor_facing])
	var direction: Vector2 = mob_pos - actor_pos
	var mob_side: Statics.FACING = Statics.FACING.LEFT
	if direction.x >= 0:
		mob_side = Statics.FACING.RIGHT
	
	return actor_facing == mob_side


func ___actor_has_line_of_sight(mob: Mob, actor_pos: Vector2) -> bool:
	$LosChecker.global_position = actor_pos
	$LosChecker.target_position = mob.global_position - $LosChecker.global_position
	$LosChecker.add_exception(mob)
	$LosChecker.force_raycast_update()
	
	if $LosChecker.is_colliding():
		# draw a line to LoS blocker
		#var blocker_pos: Vector2 = $LosChecker.get_collision_point()
		#__draw_new_line(actor_pos, blocker_pos, false)
		#__add_los_blocker_sprite(blocker_pos)
		$LosChecker.clear_exceptions()
		return false
	else:
		$LosChecker.clear_exceptions()
		return true
