class_name Statics

const PIXELS_TO_UNITS_CONVERSION: float = 150.0
const REACHED_DESTINATION_THRESHOLD: float = 5.0
const MOVEMENT_SPEED: float = 200.0
const UNIT_SCALE: float = 1.0

enum FACING { LEFT, RIGHT }

enum PROJECTILES { PLAYER_BALL }

enum PLAYER_TASK {
	NONE,
	MOVE,
	INFILTRATE,
	ATTACK
}

enum ENEMY_TASK {
	MOVE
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
	COLORS.INDIGLO: Color("00ffb0"),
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


static func handle_mouse_cursor(desired_cursor: Input.CursorShape) -> void:
	# always allow drag cursor from mouse right-click
	if desired_cursor == Input.CURSOR_DRAG:
		Input.set_default_cursor_shape(desired_cursor)
		return
	
	match GameStateManager.current_game_state:
		GameStateManager.GAME_STATE.PLAYER_AIMING, GameStateManager.GAME_STATE.PLAYER_PLOTTING_MOVEMENT:
			# when aiming, only ever show crosshair cursor
			if desired_cursor in [Input.CURSOR_CROSS, Input.CURSOR_ARROW]:
				Input.set_default_cursor_shape(Input.CURSOR_CROSS)
		_:
			Input.set_default_cursor_shape(desired_cursor)


static func mouse_actions_enabled() -> bool:
	match GameStateManager.current_game_state:
		GameStateManager.GAME_STATE.PLAYER_IDLE, GameStateManager.GAME_STATE.PLAYER_ACTOR_ACTIVATED:
			return true
		_:
			return false
			
static func has_reached_current_destination(my_global_pos: Vector2, destination_pos: Vector2) -> bool:
	#print(my_global_pos.distance_to(destination_pos))
	return my_global_pos.distance_to(destination_pos) <= Statics.REACHED_DESTINATION_THRESHOLD
