extends Node
class_name EnemyTurnHandler


func _ready() -> void:
	SignalManager.on_game_state_changed.connect(_on_game_state_changed)


func _on_game_state_changed(new_state: GameStateManager.GAME_STATE) -> void:
	if new_state == GameStateManager.GAME_STATE.ENEMY_TURN:
		__start_enemy_turn(GameStateManager.total_enemy_actions)


func __start_enemy_turn(number_of_actions: int) -> void:
	print("ENEMY TURN START")
	await get_tree().create_timer(0.5).timeout
	
	var mobs: Array[Mob] = []
	
	for n: Node in get_tree().get_nodes_in_group("enemy_mobs"):
		if n is Mob and n.current_health > 0:
			mobs.append(n)
	
	if mobs.size() == 0:
		push_error("EnemyTurnHandler.__start_enemy_turn did not find any enemies")
		return
	
	for i_loop: int in range(number_of_actions):
		SignalManager.on_action_count_changed.emit(i_loop + 1, number_of_actions)
		## remove dead mobs
		for i_mob: int in range(mobs.size()):
			if not is_instance_valid(mobs[i_mob]):
				mobs.remove_at(i_mob)
		
		if mobs.size() == 0:
			push_warning("All mobs are gone")
			enemy_turn_complete()
			return
		
		## randomly pick an enemy mob (for now)
		var mob: Mob = mobs.pick_random()
		
		var task_count: int = 1
		while task_count < 3:
			## pick a task (movement only for now)
			var task: Statics.ENEMY_TASK = Statics.ENEMY_TASK.MOVE
			var target: Node2D = null
			
			# TODO: if infiltrate, then add to task_count here
			match task:
				Statics.ENEMY_TASK.MOVE:
					target = get_tree().get_nodes_in_group("player_actors")[0]
			
			## tell mob to do the task
			SignalManager.do_print_message_to_log.emit(
				"[Enemy Action #%d]: %s Task #%d => %s" % [
					i_loop + 1, mob.display_name, task_count, Statics.ENEMY_TASK.keys()[task]
				], Statics.MSG_TYPE.INFO
			)

			mob.do_task(task, target)
			await mob.on_task_finished
			task_count += 1
	
	enemy_turn_complete()


func enemy_turn_complete() -> void:
	print("ENEMY TURN DONE")
	GameStateManager.enemy_turn_finished()
