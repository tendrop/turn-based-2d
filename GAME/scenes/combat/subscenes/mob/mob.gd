extends CharacterBody2D
class_name Mob

signal on_task_finished
signal on_health_changed(mob: Mob, current_health: int, max_health: int)

@export var display_name: String = "[Mob]"
@export var owner_group: Statics.GROUPS = Statics.GROUPS.ENEMY_MOBS
@export var max_movement_distance: float = 5.0
@export var max_health: int = 10

enum MOBSTATE { IDLE,  MOVING }
var current_mobstate: MOBSTATE = MOBSTATE.IDLE


var ___current_health: int = 0
var current_health: int:
	get:
		return ___current_health
	set(value):
		var prev_health: int = ___current_health
		___current_health = clampi(value, 0, max_health)
		on_health_changed.emit(self, ___current_health, max_health)
		
		# floating combat text
		if prev_health == ___current_health:
			SignalManager.do_make_floating_combat_text.emit(
				self.global_position,
				"0", 
				Statics.COLORS.YELLOW)
		elif prev_health > ___current_health:
			SignalManager.do_make_floating_combat_text.emit(
				self.global_position,
				"%d" % (___current_health - prev_health),
				Statics.COLORS.RED
			)
		else:
			SignalManager.do_make_floating_combat_text.emit(
				self.global_position,
				"+%d" % (___current_health - prev_health),
				Statics.COLORS.WHITE
			)
		
		if ___current_health == 0:
			__die()
		else:
			$HpLabel.text = "%d" % ___current_health
			


var target: Node2D = null
var ___is_hovered: bool = false
var is_hovered: bool:
	get:
		return ___is_hovered
	set(value):
		___is_hovered = value
		MouseCursorHandler.toggle_hovering(value, self)

@onready var mob_sprite: Sprite2D = %MobSprite


func _ready() -> void:
	SignalManager.on_game_state_changed.connect(_on_game_state_changed)
	SignalManager.on_object_selected.connect(_on_object_selected)
	%Movement.setup(self, $MobNavAgent, max_movement_distance)
	___current_health = max_health
	$HpLabel.text = "%d" % max_health
	%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_75]
	## IF AVOIDANCE in NavAgent IS ENAABLED (Which it is not right now), then need to use _on_velocity_computed
	#$MobNavAgent.velocity_computed.connect(_on_velocity_computed)
	#SignalManager.on_world_rebake_complete.connect(_world_ready_for_movement)

func _physics_process(_delta: float) -> void:
	match current_mobstate:
		MOBSTATE.MOVING:
			if Statics.has_reached_current_destination(self.global_position, target.global_position):
				__task_finished()
			else:
				%Movement.continue_move()


func do_task(my_task: Statics.ENEMY_TASK, my_target: Node2D) -> void:
	self.target = my_target
	match my_task:
		Statics.ENEMY_TASK.MOVE:
			%Movement.prepare_movement(my_target)


## called by PrimaryCombat.WorldNavigation before baking
func toggle_is_obstacle(is_obstacle: bool) -> void:
	$NavigationObstacle2D.affect_navigation_mesh = is_obstacle


func toggle_is_targetable(can_target: bool) -> void:
	%TargettingCrosshairs.visible = can_target
	if GameStateManager.selected_object == self:
		if can_target and GameStateManager.current_game_state == GameStateManager.GAME_STATE.PLAYER_AIMING:
			print("%s is now red from toggle_is_targetable" % self.display_name)
			%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.RED]
			%TargettingCrosshairs.self_modulate = Statics.ColorDict[Statics.COLORS.RED]
		else:
			%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.WHITE]
	elif self.is_hovered:
		%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_50]
	else:
		%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_75]	


func is_targetable() -> bool:
	return %TargettingCrosshairs.visible


func __task_finished() -> void:
	current_mobstate = MOBSTATE.IDLE
	on_task_finished.emit()


func __die() -> void:
	SignalManager.do_make_large_explosion.emit(self.global_position, Statics.COLORS.ORANGE)
	SignalManager.do_print_message_to_log.emit("%s has died", Statics.MSG_TYPE.INFO)
	if GameStateManager.selected_object == self:
		GameStateManager.try_select_object(null)
	queue_free()

#######################################


func _on_game_state_changed(new_state: GameStateManager.GAME_STATE) -> void:
	if GameStateManager.current_player_task_count == GameStateManager.PLAYER_TASK_COUNT.SECOND \
	and new_state == GameStateManager.GAME_STATE.PLAYER_ACTOR_ACTIVATED:
		# post-attack from first task, needs to redo color
		if GameStateManager.selected_object == self:
			_on_object_selected(self)
		else:
			_on_object_selected(null)


func _on_object_selected(n: Node2D) -> void:
	# change crosshair colors
	if n == self:
		if GameStateManager.current_game_state == GameStateManager.GAME_STATE.PLAYER_AIMING\
		and is_targetable():
			print("objsel -- %s is now red" % self.display_name)
			%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.RED]
			%TargettingCrosshairs.self_modulate = Statics.ColorDict[Statics.COLORS.RED]
		else:
			print("objsel -- %s is now white" % self.display_name)
			%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.WHITE]
			%TargettingCrosshairs.self_modulate = Statics.ColorDict[Statics.COLORS.WHITE]
	elif self.is_hovered:
		print("objsel -- %s is now medium gray" % self.display_name)
		%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_50]
		%TargettingCrosshairs.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_50]
	else:
		print("ojbsel -- %s is now dark gray" % self.display_name)
		%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_75]
		%TargettingCrosshairs.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_75]


###########################################################

func _on_mouse_entered() -> void:
	self.is_hovered = true
	if Statics.mouse_actions_enabled() or self.is_targetable():
		if GameStateManager.selected_object != self:
			print("hover -- %s is now medium gray" % self.display_name)
			%TargettingCrosshairs.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_50]
			%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_50]


func _on_mouse_exited() -> void:
	self.is_hovered = false
	MouseCursorHandler.toggle_hovering(false)
	if Statics.mouse_actions_enabled() or self.is_targetable():
		if GameStateManager.selected_object != self:
			print("hover -- %s is now dark gray" % self.display_name)
			%TargettingCrosshairs.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_75]
			%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_75]


func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if Statics.mouse_actions_enabled() or self.is_targetable():
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			#SignalManager.do_print_message_to_log.emit("%s clicked" % display_name, Statics.MSG_TYPE.INFO)
			GameStateManager.try_select_object(self)
