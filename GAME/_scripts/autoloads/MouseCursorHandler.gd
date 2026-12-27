extends Node

const CURSOR_ARROW: Resource = preload("uid://odt5f56xtf1y")
const CURSOR_POINTING_HAND: Resource = preload("uid://c083cplog5l5m")


enum MOUSE_CURSOR { ARROW, DRAGGING, MVMT_PLOTTING, AIMING }

enum AIMING_TYPE { EMPTY_SPACE, TARGETABLE, UNTARGETABLE }

var __current_cursor_dragging: bool = false

var __hover_query: PhysicsPointQueryParameters2D

func _ready() -> void:
	__hover_query = PhysicsPointQueryParameters2D.new()
	__hover_query.collide_with_areas = true
	__hover_query.collision_mask = 1
	
	SignalManager.on_game_state_changed.connect(_on_game_state_changed)
	SignalManager.on_object_selected.connect(_on_object_selected)
	
	# replace default arrow cursor
	Input.set_custom_mouse_cursor(CURSOR_ARROW, Input.CURSOR_ARROW, Vector2(0,0))
	Input.set_custom_mouse_cursor(CURSOR_POINTING_HAND, Input.CURSOR_POINTING_HAND, Vector2(14, 1))


func reset_cursor() -> void:
	# if right mouse held down, continue to drag
	if __current_cursor_dragging:
		return
	
	# check if mouse is hovering something
	var hovered_node: Node2D = __get_hovered_node()
	if is_instance_valid(hovered_node):
		# hovering something that is not selected
		if hovered_node != GameStateManager.selected_object:
			toggle_hovering(true)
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
	else:
		reset_cursor()


func toggle_hovering(is_hovering: bool, my_aiming: AIMING_TYPE = AIMING_TYPE.EMPTY_SPACE) -> void:
	# when dragging, ignore hover changes
	if __current_cursor_dragging:
		return
	elif is_hovering == false:
		__update_based_on_current_game_state()
		return
	
	match GameStateManager.current_game_state:
		GameStateManager.GAME_STATE.PLAYER_AIMING:
			match my_aiming:
				AIMING_TYPE.EMPTY_SPACE:
					# TODO White crosshairs
					Input.set_default_cursor_shape(Input.CURSOR_CROSS)
				AIMING_TYPE.UNTARGETABLE:
					# TODO ban symbol in yellow
					Input.set_default_cursor_shape(Input.CURSOR_CROSS)
				AIMING_TYPE.TARGETABLE:
					# TODO red crosshairs
					Input.set_default_cursor_shape(Input.CURSOR_CROSS)
		
		GameStateManager.GAME_STATE.PLAYER_IDLE, GameStateManager.GAME_STATE.PLAYER_ACTOR_ACTIVATED:
			Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)


func __update_based_on_current_game_state() -> void:
	match GameStateManager.current_game_state:
		GameStateManager.GAME_STATE.PLAYER_AIMING:
			Input.set_default_cursor_shape(Input.CURSOR_CROSS)
		
		GameStateManager.GAME_STATE.PLAYER_PLOTTING_MOVEMENT:
				Input.set_default_cursor_shape(Input.CURSOR_CROSS)
		
		_:
			Input.set_default_cursor_shape(Input.CURSOR_ARROW)
			


func __get_hovered_node() -> Node2D:
	# if hovering something and it's not selected, hover
	__hover_query.position = get_viewport().get_camera_2d().get_global_mouse_position()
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
