extends Node

const CURSOR_ARROW: Resource = preload("uid://odt5f56xtf1y")
const CURSOR_POINTING_HAND: Resource = preload("uid://c083cplog5l5m")
const CURSOR_BAN: Resource = preload("uid://bc6k0j1x8npoo")
const CURSOR_DRAG: Resource = preload("uid://clelacd357v2o")
const CURSOR_PLOT_MOVEMENT: Resource = preload("uid://5nab7ho6hc7q")


## overrides cursor_cross
const CURSOR_CROSSHAIRS_EMPTY_SPACE: Resource = preload("uid://bqq3dwswqmlfo")
## overrides cursor_bdiagsize
const CURSOR_CROSSHAIRS_TARGETABLE: Resource = preload("uid://dxpwqomqcrcgt")


enum MOUSE_CURSOR { ARROW, DRAGGING, MVMT_PLOTTING, AIMING }

var __current_cursor_dragging: bool = false

var __hover_query: PhysicsPointQueryParameters2D

var __possible_hovered_nodes: Array[Node2D] = []

func _ready() -> void:
	__hover_query = PhysicsPointQueryParameters2D.new()
	__hover_query.collide_with_areas = true
	__hover_query.collision_mask = 1
	
	SignalManager.on_game_state_changed.connect(_on_game_state_changed)
	SignalManager.on_object_selected.connect(_on_object_selected)
	
	# replace default arrow cursor
	Input.set_custom_mouse_cursor(CURSOR_ARROW, Input.CURSOR_ARROW, Vector2(0,0))
	Input.set_custom_mouse_cursor(CURSOR_POINTING_HAND, Input.CURSOR_POINTING_HAND, Vector2(14, 1))
	Input.set_custom_mouse_cursor(CURSOR_CROSSHAIRS_EMPTY_SPACE, Input.CURSOR_CROSS, Vector2(16, 16))
	Input.set_custom_mouse_cursor(CURSOR_BAN, Input.CURSOR_FORBIDDEN, Vector2(16, 16))
	Input.set_custom_mouse_cursor(CURSOR_CROSSHAIRS_TARGETABLE, Input.CURSOR_BDIAGSIZE, Vector2(16, 16))
	Input.set_custom_mouse_cursor(CURSOR_DRAG, Input.CURSOR_DRAG, Vector2(16, 16))
	Input.set_custom_mouse_cursor(CURSOR_PLOT_MOVEMENT, Input.CURSOR_CAN_DROP, Vector2(16, 24))


func reset_cursor() -> void:
	# if right mouse held down, continue to drag
	if __current_cursor_dragging:
		return
	
	# check if mouse is hovering something
	var hovered_node: Node2D = __get_hovered_node()
	if is_instance_valid(hovered_node):
		# hovering something that is not selected
		if hovered_node != GameStateManager.selected_object:
			toggle_hovering(true, hovered_node)
			return
			
		elif GameStateManager.current_game_state == GameStateManager.GAME_STATE.PLAYER_AIMING:
			# hovering over targeted obj, keep red crosshairs
			if hovered_node is Actor:
				Input.set_default_cursor_shape(Input.CURSOR_FORBIDDEN)
			else:
				Input.set_default_cursor_shape(Input.CURSOR_BDIAGSIZE)
			return
	
	# else whatever state
	__update_based_on_current_game_state()


func _on_object_selected(_my_obj: Node2D) -> void:
	reset_cursor()


func _on_game_state_changed(_new_state: GameStateManager.GAME_STATE) -> void:
	reset_cursor()


func toggle_dragging(is_dragging: bool) -> void:
	__current_cursor_dragging = is_dragging
	if is_dragging:
		Input.set_default_cursor_shape(Input.CURSOR_DRAG)
		SignalManager.on_show_hover_label_changed.emit("")
	else:
		reset_cursor()


func toggle_hovering(is_hovering: bool, hovered_node: Node2D = null) -> void:
	# when dragging, ignore hover changes
	if __current_cursor_dragging:
		return
	elif is_hovering == false:
		var still_hovered: Array[Node2D] = []
		for n: Node2D in __possible_hovered_nodes:
			if is_instance_valid(n) and n != hovered_node:
				still_hovered.append(n)
		
		__possible_hovered_nodes = still_hovered
		if still_hovered.size() == 0:
			SignalManager.on_show_hover_label_changed.emit("")
			__update_based_on_current_game_state()
		return
	
	# only is_hovering true from now on
	if is_instance_valid(hovered_node):
		__possible_hovered_nodes.append(hovered_node)
	
	match GameStateManager.current_game_state:
		GameStateManager.GAME_STATE.PLAYER_AIMING:
			if not is_instance_valid(hovered_node):
				Input.set_default_cursor_shape(Input.CURSOR_CROSS)
			elif hovered_node is Actor:
				Input.set_default_cursor_shape(Input.CURSOR_FORBIDDEN)
			else:
				if hovered_node.has_method("is_targetable"):
					if hovered_node.is_targetable():
						# red crosshairs; can target
						Input.set_default_cursor_shape(Input.CURSOR_BDIAGSIZE)
					else:
						Input.set_default_cursor_shape(Input.CURSOR_FORBIDDEN)
				else:
					push_error(
						"toggle_hovering() called while aiming at node without is_targetable(): %s" %
						hovered_node.display_name)
		
		GameStateManager.GAME_STATE.PLAYER_PLOTTING_MOVEMENT:
			if hovered_node == GameStateManager.activated_actor:
				Input.set_default_cursor_shape(Input.CURSOR_FORBIDDEN)
		
		GameStateManager.GAME_STATE.PLAYER_IDLE, GameStateManager.GAME_STATE.PLAYER_ACTOR_ACTIVATED:
			if is_instance_valid(hovered_node):
				if GameStateManager.current_player_task_count == 2 \
				and hovered_node is Actor and hovered_node != GameStateManager.activated_actor:
					Input.set_default_cursor_shape(Input.CURSOR_FORBIDDEN)
				else:
					Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
					if "display_name" in hovered_node:
						SignalManager.on_show_hover_label_changed.emit(hovered_node.display_name)
					else:
						SignalManager.on_show_hover_label_changed.emit("")
			else:
				SignalManager.on_show_hover_label_changed.emit("")
			


func __update_based_on_current_game_state() -> void:
	match GameStateManager.current_game_state:
		GameStateManager.GAME_STATE.PLAYER_AIMING:
			Input.set_default_cursor_shape(Input.CURSOR_CROSS)
		
		GameStateManager.GAME_STATE.PLAYER_PLOTTING_MOVEMENT:
				Input.set_default_cursor_shape(Input.CURSOR_CAN_DROP)
		
		_:
			Input.set_default_cursor_shape(Input.CURSOR_ARROW)
			


func __get_hovered_node() -> Node2D:
	# if hovering something and it's not selected, hover
	__hover_query.position = Statics.find_global_mouse_position(get_viewport())
	var results := get_viewport().get_world_2d().direct_space_state.intersect_point(__hover_query)
	var hovered_node: Node2D = null
	for hit: Dictionary in results:
		var hit_node: Node2D = hit["collider"]
		if hit_node is Mob or hit_node is Actor:
			hovered_node = hit_node
		elif hit_node.owner is Obstacle:
			hovered_node = hit_node.owner
	#if hovered_node == null:
		#print(">> No Node Hovered")
	#else:
		#print(">> Node Hovered: %s" % hovered_node.display_name)
	return hovered_node
