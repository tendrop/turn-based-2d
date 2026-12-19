extends Node

enum GAME_STATE {
	PLAYER_IDLE,  ## it's player's turn and they're not doing anything
	PLAYER_ACTOR_ACTIVATED, ## PlayerExecutionPanel is shown to player so they can have an actor doing something
	PLAYER_PLOTTING_MOVEMENT, ## it's player's turn and they're plotting out movement
	PLAYER_MOVING, ## player movement animation is running
	PLAYER_AIMING, ## player turn and they are picking an attack target
	PLAYER_ATTACKING, ## player has selected a target and firing animation is running
	ENEMY_TURN
}

enum PLAYER_TASK_COUNT {
	NOT_ACTIVATED,
	FIRST,
	SECOND
}
var current_player_task_count: PLAYER_TASK_COUNT = PLAYER_TASK_COUNT.NOT_ACTIVATED

## changed when ENEMY_TURN is over
var ___current_cycle: int = 1
var current_cycle: int:
	get:
		return ___current_cycle
	set(value):
		___current_cycle = value
		SignalManager.on_cycle_count_changed.emit(value)

## EMENY ACTIONS
var total_enemy_actions: int = 2


## PLAYER ACTIONS
var max_actions: int = 2
var ___current_action_number: int = 1
var current_action_number: int:
	get:
		return ___current_action_number
	set(value):
		___current_action_number = value
		SignalManager.on_action_count_changed.emit(value, max_actions)
		if ___current_action_number > max_actions:
			current_player_task_count = PLAYER_TASK_COUNT.NOT_ACTIVATED
			current_game_state = GAME_STATE.ENEMY_TURN
		elif is_instance_valid(activated_actor):
			current_player_task_count = PLAYER_TASK_COUNT.NOT_ACTIVATED
			current_game_state = GAME_STATE.PLAYER_ACTOR_ACTIVATED
		else:
			current_game_state = GAME_STATE.PLAYER_IDLE


var previous_game_state: GAME_STATE = GAME_STATE.PLAYER_IDLE

var ___current_game_state: GAME_STATE = GAME_STATE.PLAYER_IDLE
var current_game_state: GAME_STATE:
	get:
		return ___current_game_state
	set(new_state):
		if new_state == ___current_game_state:
			return
		else:
			print("Changing GameState from '%s' to '%s'" % [ \
				GAME_STATE.keys()[___current_game_state],
				GAME_STATE.keys()[new_state] \
				])
			
			# EXIT tasks for current state
			match ___current_game_state:
				GAME_STATE.ENEMY_TURN:
					___current_action_number = 1
					SignalManager.on_action_count_changed.emit(1, max_actions)
					current_cycle += 1
			
			
			# ENTER tasks for new state
			match new_state:
				GAME_STATE.PLAYER_IDLE:
					__active_player_task = Statics.PLAYER_TASK.NONE
					current_player_task_count = PLAYER_TASK_COUNT.NOT_ACTIVATED
			
				GAME_STATE.PLAYER_ACTOR_ACTIVATED:
					match current_player_task_count:
						PLAYER_TASK_COUNT.NOT_ACTIVATED:
							current_player_task_count = PLAYER_TASK_COUNT.FIRST
						PLAYER_TASK_COUNT.FIRST:
							current_player_task_count = PLAYER_TASK_COUNT.SECOND
			
			previous_game_state = ___current_game_state
			___current_game_state = new_state
			SignalManager.on_game_state_changed.emit(new_state)


var __active_player_task: Statics.PLAYER_TASK = Statics.PLAYER_TASK.NONE
### 0: player not activated // 1: player initial activation, no task done yet
### 2: first task complete, ready for second
#var player_task_count: int = 0

var __activated_actor: Actor = null
var activated_actor: Actor:
	get:
		return __activated_actor
	set(value):
		push_error("activated_actor can only be assigned by GameStateManager in try_select_object()")


var __selected_object: Node2D = null
var selected_object: Node2D:
	get:
		return __selected_object
	set(value):
		push_error("use try_select_object() instead of assigning selected_object directly")


func _ready() -> void:
	SignalManager.on_return_query_can_move.connect(_on_return_query_can_move)
	current_action_number = 1


func try_select_object(n: Node2D) -> void:
	__selected_object = n
	if is_instance_valid(n):
		print("selecting %s" % n.display_name)
	else:
		print("selecting null")
	
	SignalManager.on_object_selected.emit(n)
	
	if n is Actor:
		if current_game_state == GAME_STATE.PLAYER_IDLE \
		or (current_game_state == GAME_STATE.PLAYER_ACTOR_ACTIVATED 
		and current_player_task_count != PLAYER_TASK_COUNT.SECOND):
			__activated_actor = n
			print("activating %s"  % n.display_name)
			SignalManager.on_actor_activated.emit(n)
			current_game_state = GAME_STATE.PLAYER_ACTOR_ACTIVATED
	elif current_game_state == GAME_STATE.PLAYER_ACTOR_ACTIVATED \
	and current_player_task_count != PLAYER_TASK_COUNT.SECOND:
		# something other than actor being selected when in activated state;
		#  remove activated state
		__activated_actor = null
		SignalManager.on_actor_activated.emit(null)
		SignalManager.do_refresh_potential_targets.emit(null)
		current_game_state = GAME_STATE.PLAYER_IDLE


func deactivate_actor() -> void:
	__activated_actor = null
	try_select_object(null)
	current_game_state = GAME_STATE.PLAYER_IDLE

#func try_activate_actor(actor: Actor) -> void:
	#match current_game_state:
		#GAME_STATE.PLAYER_IDLE:
			#pass
		#GAME_STATE.PLAYER_ACTOR_ACTIVATED:
			#if current_player_task_count != PLAYER_TASK_COUNT.SECOND:
				#pass

#func try_activate_actor(actor: Actor) -> void:
	#if actor != selected_object: return
	#if current_game_state != GAME_STATE.PLAYER_IDLE: return
	#if current_player_task_count != PLAYER_TASK_COUNT.NOT_ACTIVATED: return
	#
	#if activated_actor:
		#activated_actor.remove_activation_circle()
	#activated_actor = actor
	#current_player_task_count = PLAYER_TASK_COUNT.FIRST
	#current_game_state = GAME_STATE.PLAYER_ACTOR_ACTIVATED
#
#
#func try_deactivate_actor() -> void:
	#if activated_actor \
	#and current_game_state == GAME_STATE.PLAYER_ACTOR_ACTIVATED \
	#and current_player_task_count != PLAYER_TASK_COUNT.SECOND:
		## cant deactivate on second task
		#SignalManager.on_object_selected.emit(activated_actor)
		#self.current_game_state = GAME_STATE.PLAYER_IDLE


func try_return_activated_actor_keymap() -> void:
	match current_game_state:
		GAME_STATE.PLAYER_PLOTTING_MOVEMENT, \
		GAME_STATE.PLAYER_AIMING:
			self.current_game_state = GAME_STATE.PLAYER_ACTOR_ACTIVATED
			# if target was selected, need to change back to white circle
			GameStateManager.try_select_object(selected_object)
		_:
			push_error("GameStateManager.try_return_activated_actor_keymap() found unknown GameState")


func try_start_player_move() -> void:
	SignalManager.do_query_can_move_check.emit()
func _on_return_query_can_move(can_move: bool) -> void:
	if can_move:
		current_game_state = GAME_STATE.PLAYER_MOVING
	else:
		SignalManager.do_print_message_to_log.emit(
			"Please add at least one destination point before initiating movement",
			Statics.MSG_TYPE.ERROR
		)


func try_start_player_attacking() -> void:
	if selected_object is Mob:
		current_game_state = GAME_STATE.PLAYER_ATTACKING
		activated_actor.do_attack(selected_object)
	else:
		SignalManager.do_print_message_to_log.emit("No target selected", Statics.MSG_TYPE.ERROR)


func start_player_task(task_type: Statics.PLAYER_TASK) -> void:
	__active_player_task = task_type

	match task_type:
		Statics.PLAYER_TASK.MOVE:
			GameStateManager.current_game_state = GameStateManager.GAME_STATE.PLAYER_PLOTTING_MOVEMENT
		Statics.PLAYER_TASK.ATTACK:
			GameStateManager.current_game_state = GameStateManager.GAME_STATE.PLAYER_AIMING


func handle_player_actor_task_complete() -> void:
	#  if player has another action, show player execution panel again. 
	if current_player_task_count == PLAYER_TASK_COUNT.SECOND:
		# increasing action number will change the game_state
		current_action_number += 1
		
	else:
		# single task done
		match __active_player_task:
			Statics.PLAYER_TASK.INFILTRATE:
				# no follow-up task allowed, return to IDLE
				#current_game_state = GAME_STATE.PLAYER_IDLE
				return
			
			#Statics.PLAYER_TASK.MOVE:
				#SignalManager.on_show_player_task_two.emit(activated_actor)
		
		current_player_task_count = PLAYER_TASK_COUNT.SECOND
		current_game_state = GAME_STATE.PLAYER_ACTOR_ACTIVATED


func enemy_turn_finished() -> void:
	current_game_state = GAME_STATE.PLAYER_IDLE
