class_name EnemyTaskAndTarget

var task: Statics.ENEMY_TASK = Statics.ENEMY_TASK.NOT_ASSIGNED
var target: Node2D = null

var action_number: int
var task_number: int

var __los_checker: RayCast2D

func _init(my_action_number: int, my_task_number: int, los_checker: RayCast2D) -> void:
	__los_checker = los_checker
	action_number = my_action_number
	task_number = my_task_number


func check_can_attack(m: Mob, actors: Array[Actor]) -> bool:
	var max_pixel_distance: float = (m.max_attack_range + 0.5) * Statics.PIXELS_TO_UNITS_CONVERSION
	for a: Actor in actors:
		if is_instance_valid(a) \
		and a.current_health > 0 \
		and Statics.target_is_targetable(m, a, max_pixel_distance, __los_checker, true):
			if not Statics.is_facing_target(m, a):
				m.switch_facing()
			task = Statics.ENEMY_TASK.ATTACK
			target = a
			return true
	
	return false


func setup_move(m: Mob, actors: Array[Actor]) -> void:
	var shortest_dist: float = INF
	var closest_actor: Actor = null
	
	for a: Actor in actors:
		if not is_instance_valid(a) or a.current_health < 1:
			continue
		var dist: float = m.global_position.distance_squared_to(a.global_position)
		if dist < shortest_dist:
			shortest_dist = dist
			closest_actor = a
	
	
	if closest_actor != null:
		task = Statics.ENEMY_TASK.MOVE
		target = closest_actor
	else:
		push_error("EnemyTaskAndTarget could not find an actor to move towards")
	
	return
