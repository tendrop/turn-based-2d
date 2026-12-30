extends Node2D
class_name EnemyTurnHandler


enum ENEMY_TASK {
	MOVE,
	ATTACK
}

func _ready() -> void:
	SignalManager.on_game_state_changed.connect(_on_game_state_changed)


func _on_game_state_changed(new_state: GameStateManager.GAME_STATE) -> void:
	if new_state == GameStateManager.GAME_STATE.ENEMY_TURN:
		__start_enemy_turn(GameStateManager.total_enemy_actions)


func __start_enemy_turn(number_of_actions: int) -> void:
	print("!! ENEMY TURN START !!")
	
	## TODO: remove this once it actually takes time to consider what to do
	#await get_tree().create_timer(0.5).timeout
	
	var mobs: Array[Mob] = []
	
	for n: Node in get_tree().get_nodes_in_group("enemy_mobs"):
		if n is Mob and n.current_health > 0:
			mobs.append(n)
	
	if mobs.size() == 0:
		push_error("EnemyTurnHandler.__start_enemy_turn did not find any enemies")
		return
	
	for i_action: int in range(number_of_actions):
		SignalManager.on_action_count_changed.emit(i_action + 1, number_of_actions)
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
		var actors: Array[Actor] = []
		for n: Node in get_tree().get_nodes_in_group("player_actors"):
			if n is Actor:
				actors.append(n)
		
		while task_count < 3:
			if not is_instance_valid(mob):
				print("  --> chosen_mob was invalidated/destroyed pre-task #%d" % task_count)
				break
			
			## pick a task (movement only for now)
			var my_task: EnemyTaskAndTarget = __choose_mob_task(i_action + 1, task_count, mob, actors)
			
			## tell mob to do the task
			SignalManager.do_print_message_to_log.emit(
				"[Enemy Action #%d]: %s Task #%d => %s" % [
					my_task.action_number, mob.display_name, task_count, Statics.ENEMY_TASK.keys()[my_task.task]
				], Statics.MSG_TYPE.INFO
			)

			mob.do_task(my_task)
			await mob.on_task_finished
			task_count += 1
	
	enemy_turn_complete()


func __choose_mob_task(i_action: int, i_task: int, m: Mob, actors: Array[Actor]) -> EnemyTaskAndTarget:
	var my_result: EnemyTaskAndTarget = EnemyTaskAndTarget.new(i_action, i_task, $LosChecker)
	## current implentation: if an actor is attackable, attack it. otherwise, move towards nearest actor
	if my_result.check_can_attack(m, actors):
		return my_result
	
	## default: doing move task
	my_result.setup_move(m, actors)
	
	return my_result




func enemy_turn_complete() -> void:
	print("ENEMY TURN DONE")
	GameStateManager.enemy_turn_finished()
