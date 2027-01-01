extends CharacterBody2D
class_name Mob

enum SPRITE_COLORING { HOVER, IDLE, SELECTED, TARGETED }

signal on_task_finished
signal on_health_changed(mob: Mob, current_health: int, max_health: int)
signal on_movement_toggled(mob: Node2D, is_moving: bool)

@export var display_name: String = "[Mob]"
@export var owner_group: Statics.GROUPS = Statics.GROUPS.ENEMY_MOBS
@export var max_movement_distance: float = 5.0
@export var max_attack_range: float = 5.0
@export var max_health: int = 10
@export var damage: int = 5
@export var front_armor: int = 2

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
		Statics.health_changed_floating_combat_text(prev_health, ___current_health, self.global_position)
		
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
	__color_sprite(SPRITE_COLORING.IDLE)
	## IF AVOIDANCE in NavAgent IS ENAABLED (Which it is not right now), then need to use _on_velocity_computed
	#$MobNavAgent.velocity_computed.connect(_on_velocity_computed)
	#SignalManager.on_world_rebake_complete.connect(_world_ready_for_movement)

func _physics_process(_delta: float) -> void:
	match current_mobstate:
		MOBSTATE.MOVING:
			if Statics.has_reached_current_destination(self.global_position, target.global_position):
				on_movement_toggled.emit(self, false)
				__task_finished()
			else:
				%Movement.continue_move()


func do_task(my_task: EnemyTaskAndTarget) -> void:
	print("  (%s told to %s)" % [self.display_name, Statics.ENEMY_TASK.keys()[my_task.task]])
	self.target = my_task.target
	match my_task.task:
		Statics.ENEMY_TASK.MOVE:
			on_movement_toggled.emit(self, true)
			%Movement.prepare_movement(self.target)
		Statics.ENEMY_TASK.ATTACK:
			do_attack()
		_:
			push_error("Unknown task sent to mob.do_task(): %s" % Statics.ENEMY_TASK.keys()[my_task.task])


## each Mob-child should overwrite this with their own unique attack
func do_attack() -> void:
	SignalManager.do_fire_projectile.emit(
		self, target, self.damage, Statics.PROJECTILES.ENEMY_BALL)


## called by PrimaryCombat.WorldNavigation before baking
func toggle_is_obstacle(is_obstacle: bool) -> void:
	$NavigationObstacle2D.affect_navigation_mesh = is_obstacle


func toggle_is_targetable(can_target: bool) -> void:
	%TargettingCrosshairs.visible = can_target
	if GameStateManager.selected_object == self:
		if can_target and GameStateManager.current_game_state == GameStateManager.GAME_STATE.PLAYER_AIMING:
			__color_sprite(SPRITE_COLORING.TARGETED)
		else:
			__color_sprite(SPRITE_COLORING.SELECTED)
	elif self.is_hovered:
		__color_sprite(SPRITE_COLORING.HOVER)
	else:
		__color_sprite(SPRITE_COLORING.IDLE)


func is_targetable() -> bool:
	return %TargettingCrosshairs.visible


func current_facing() -> Statics.FACING:
	if %MobSprite.scale.x <= 0:
		return Statics.FACING.LEFT
	else:
		return Statics.FACING.RIGHT	


func switch_facing() -> void:
	%MobSprite.scale.x = -%MobSprite.scale.x


func attack_emission_location() -> Vector2:
	return %AttackEmissionPoint.global_position


func __color_sprite(my_color: SPRITE_COLORING) -> void:
	match my_color:
		SPRITE_COLORING.IDLE:
			%TargettingCrosshairs.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_75]
			%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_75]
		SPRITE_COLORING.HOVER:
			%TargettingCrosshairs.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_50]
			%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_50]
		SPRITE_COLORING.SELECTED:
			%TargettingCrosshairs.self_modulate = Statics.ColorDict[Statics.COLORS.PLAYER_SELECT]
			%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.PLAYER_SELECT]
		SPRITE_COLORING.TARGETED:
			%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.RED]
			%TargettingCrosshairs.self_modulate = Statics.ColorDict[Statics.COLORS.RED]


func __task_finished() -> void:
	current_mobstate = MOBSTATE.IDLE
	on_task_finished.emit()


func __die() -> void:
	if GameStateManager.selected_object == self:
		GameStateManager.try_select_object(null)
	SignalManager.do_make_large_explosion.emit(self.global_position, Statics.COLORS.ORANGE)
	
	if current_facing() == Statics.FACING.LEFT:
		var death_anim: Animation = $AnimationPlayer.get_animation("death")
		var track_id: int = death_anim.find_track("MobSprite:scale", Animation.TYPE_VALUE)
		death_anim.track_set_key_value(track_id, 0, Vector2(-Statics.UNIT_SCALE, Statics.UNIT_SCALE))
		death_anim.track_set_key_value(track_id, 1, Vector2(-2 * Statics.UNIT_SCALE, 2 * Statics.UNIT_SCALE))
	
	$AnimationPlayer.play("death")


func __death_animation_finished() -> void:
	SignalManager.do_print_message_to_log.emit("%s was destroyed" % self.display_name, Statics.MSG_TYPE.INFO)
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
			__color_sprite(SPRITE_COLORING.TARGETED)
		else:
			__color_sprite(SPRITE_COLORING.SELECTED)
	elif self.is_hovered:
		__color_sprite(SPRITE_COLORING.HOVER)
	else:
		__color_sprite(SPRITE_COLORING.IDLE)


###########################################################

func _on_mouse_entered() -> void:
	self.is_hovered = true
	if Statics.mouse_actions_enabled() or self.is_targetable():
		if GameStateManager.selected_object != self:
			__color_sprite(SPRITE_COLORING.HOVER)
			#print("hover -- %s is now medium gray" % self.display_name)
			#%TargettingCrosshairs.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_50]
			#%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_50]


func _on_mouse_exited() -> void:
	self.is_hovered = false
	MouseCursorHandler.toggle_hovering(false)
	if Statics.mouse_actions_enabled() or self.is_targetable():
		if GameStateManager.selected_object != self:
			__color_sprite(SPRITE_COLORING.IDLE)
			#print("hover -- %s is now dark gray" % self.display_name)
			#%TargettingCrosshairs.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_75]
			#%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_75]


func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if Statics.mouse_actions_enabled() or self.is_targetable():
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			#SignalManager.do_print_message_to_log.emit("%s clicked" % display_name, Statics.MSG_TYPE.INFO)
			GameStateManager.try_select_object(self)
