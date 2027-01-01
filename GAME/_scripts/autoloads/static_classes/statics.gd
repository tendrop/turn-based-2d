class_name Statics

const PIXELS_TO_UNITS_CONVERSION: float = 150.0
const REACHED_DESTINATION_THRESHOLD: float = 5.0
const MOVEMENT_SPEED: float = 200.0
const UNIT_SCALE: float = 1.0
const MINIMAP_ZOOMING_FACTOR: float = 6.0

enum FACING { LEFT, RIGHT }

enum PROJECTILES {
	PLAYER_BALL,
	ENEMY_BALL
}

enum PLAYER_TASK {
	NONE,
	MOVE,
	INFILTRATE,
	ATTACK
}

enum ENEMY_TASK {
	NOT_ASSIGNED,
	MOVE,
	ATTACK
}

enum MSG_TYPE {
	INFO,
	ERROR
}

enum GROUPS {
	PLAYER_ACTORS,
	ENEMY_MOBS
}


enum COLORS {
	YELLOW,
	ORANGE,
	RED,
	PURPLE,
	BLUE,
	BLUE_HOVER,
	PLAYER_SELECT,
	INDIGLO,
	GRAY_85,
	GRAY_75,
	GRAY_66,
	GRAY_50,
	GRAY_33,
	GRAY_25,
	WHITE,
	WHITE_TRANSPARENT_50,
	WHITE_TRANSPARENT_75
}

const ColorDict: Dictionary[COLORS, Color] = {
	COLORS.YELLOW: Color("ffb000"),
	COLORS.ORANGE: Color("FE6100"),
	COLORS.RED: Color("DC267F"),
	COLORS.PURPLE: Color("785EF0"),
	COLORS.BLUE: Color("648FFF"),
	COLORS.BLUE_HOVER: Color("#92b1ff"), # 30% lightened
	COLORS.INDIGLO: Color("00ffb0"),
	COLORS.PLAYER_SELECT: Color("FFF01F"), # alt: FFFF33, B4FF00, D8FF7A, C6FF3D
	COLORS.GRAY_85: Color("262626"),
	COLORS.GRAY_75: Color("404040"),
	COLORS.GRAY_66: Color("545454"),
	COLORS.GRAY_50: Color("808080"),
	COLORS.GRAY_33: Color("A8A8A8"),
	COLORS.GRAY_25: Color("C0C0C0"),
	COLORS.WHITE: Color("FFFFFF"),
	COLORS.WHITE_TRANSPARENT_75: Color(1, 1, 1, 0.75),
	COLORS.WHITE_TRANSPARENT_50: Color(1, 1, 1, 0.5)
}


enum MINIMAP_MARKER_TYPE{
	PLAYER_ACTOR,
	ENEMY_MOB,
	OBSTACLE
}


static func find_global_mouse_position(viewport: Viewport ) -> Vector2:
	return viewport.get_camera_2d().get_global_mouse_position()


static func mouse_actions_enabled() -> bool:
	match GameStateManager.current_game_state:
		GameStateManager.GAME_STATE.PLAYER_IDLE, GameStateManager.GAME_STATE.PLAYER_ACTOR_ACTIVATED:
			return true
		_:
			return false
			
static func has_reached_current_destination(my_global_pos: Vector2, destination_pos: Vector2) -> bool:
	#print(my_global_pos.distance_to(destination_pos))
	return my_global_pos.distance_to(destination_pos) <= Statics.REACHED_DESTINATION_THRESHOLD
	

static func target_is_targetable(
	source: Node2D, target: Node2D, max_pixel_distance: float,
	los_checker: RayCast2D, skip_facing: bool = false) -> bool:
	
	var dist: float = source.global_position.distance_to(target.global_position)
	
	#print("%s is facing %s: %s" % [
		#source.display_name,
		#target.display_name,
		#__is_facing_target(source, target)
	#])
	#
	#print("%s has LoS to %s: %s" % [
		#source.display_name,
		#target.display_name,
		#__has_line_of_sight(source.global_position, target, los_checker)
	#])
	
	var is_targetable: bool = false
	
	if dist <= max_pixel_distance \
	and __has_line_of_sight(source.global_position, target, los_checker):
		if skip_facing: 
			is_targetable = true
		elif is_facing_target(source, target):
			is_targetable = true
	
	return is_targetable


static func is_facing_target(source: Node2D, target: Node2D) -> bool:
	var source_facing: FACING = source.current_facing()
	var source_pos: Vector2 = source.global_position
	
	var target_offset: Vector2 
	if target is Mob or target is Actor:
		target_offset = target.global_position
		## offset by the edge of the underdisk, which is half a unit
		if source_facing == FACING.RIGHT:
			target_offset.x += (PIXELS_TO_UNITS_CONVERSION / 2)
		else:
			target_offset.x -= (PIXELS_TO_UNITS_CONVERSION / 2)
	elif target is Obstacle:
		target_offset = target.get_side_global_position(source_facing)
		
	
	var direction: Vector2 = target_offset - source_pos
	var target_side: Statics.FACING = Statics.FACING.LEFT
	if direction.x >= 0:
		target_side = Statics.FACING.RIGHT
	
	#print("%s facing %s: %s" % [
		#source.display_name,
		#target.display_name,
		#source_facing == target_side])
	
	return source_facing == target_side


static func __has_line_of_sight(source_pos: Vector2, target: Node2D, los_checker: RayCast2D) -> bool:
	los_checker.global_position = source_pos
	los_checker.target_position = target.global_position - source_pos
	if target is Mob or target is Actor:
		los_checker.add_exception(target)
	elif target is Obstacle:
		los_checker.add_exception(target.pass_my_collision_body())
	else:
		push_error("unknown target type in Statics.__has_line_of_sight(): %s" % target)
		
	los_checker.force_raycast_update()
	
	if los_checker.is_colliding():
		los_checker.clear_exceptions()
		return false
	else:
		los_checker.clear_exceptions()
		return true


static func health_changed_floating_combat_text(prev_health: int, current_health: int, global_pos: Vector2) -> void:
	# floating combat text
		if prev_health ==current_health:
			SignalManager.do_make_floating_combat_text.emit(
				global_pos,
				"0", 
				Statics.COLORS.YELLOW)
		elif prev_health > current_health:
			SignalManager.do_make_floating_combat_text.emit(
				global_pos,
				"%d" % (current_health - prev_health),
				Statics.COLORS.RED
			)
		else:
			SignalManager.do_make_floating_combat_text.emit(
				global_pos,
				"+%d" % (current_health - prev_health),
				Statics.COLORS.WHITE
			)


static func apply_damage(attacker_name: String, defender: Node2D, damage_loc: Vector2, damage_amount: int) -> void:
	var reduce_by_armor: bool = true
	if defender is Actor or defender is Mob:
		## Obstacle always reduces by armor, so don't need to chck
		reduce_by_armor = __check_front_armor_reduction_needed(defender, damage_loc)
	
	var damage_final: int = damage_amount
	var armor_amount: int = 0
	if reduce_by_armor:
		armor_amount = defender.front_armor
		damage_final = max(0, damage_final - armor_amount)
	
	if reduce_by_armor:
		SignalManager.do_print_message_to_log.emit(
		"     %s hit %s for (%d - %d) damage" % [
			attacker_name,
			defender.display_name,
			damage_amount, armor_amount],
		Statics.MSG_TYPE.INFO)
	else:
		SignalManager.do_print_message_to_log.emit(
		"     %s hit %s for (%d) damage" % [
			attacker_name,
			defender.display_name,
			damage_final],
		Statics.MSG_TYPE.INFO)
	
	defender.current_health -= damage_final


static func __check_front_armor_reduction_needed(n: Node2D, damage_loc: Vector2) -> bool:
	var damage_side: Statics.FACING = Statics.FACING.RIGHT
	var direction: Vector2 = n.global_position.direction_to(damage_loc)
	if direction.x < 0:
		damage_side = Statics.FACING.LEFT
	
	return (damage_side == n.current_facing())
