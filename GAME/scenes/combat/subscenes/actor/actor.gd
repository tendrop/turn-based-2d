extends CharacterBody2D
class_name Actor

signal on_health_changed(actor: Actor, current_health: int, max_health: int)
signal on_movement_toggled(actor: Node2D, is_moving: bool)


enum ACTOR_STATE { IDLE, MOVING }
var __current_actor_state: ACTOR_STATE = ACTOR_STATE.IDLE

@export var display_name: String = "[Actor]"
@export var owner_group: Statics.GROUPS = Statics.GROUPS.PLAYER_ACTORS
@export var damage: int = 5
@export var max_movement_distance: float = 5.0
@export var max_attack_range: float = 5.0
@export var max_health: int = 10
@export var front_armor: int = 2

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



var __movement_coords: Array[Vector2] = []
var ___movement_destination: Vector2 = Vector2.INF
var movement_destination: Vector2:
	get:
		return ___movement_destination
	set(value):
		___movement_destination = value
		if value != Vector2.INF:
			__check_flip_sprite(self.global_position.direction_to(value))

var __knockback_direction: Vector2
var __collider_global_pos: Vector2

var __stuck_frames: int = 0
const MAX_STUCK_FRAMES: int = 5

var ___is_hovered: bool = false
var is_hovered: bool:
	get:
		return ___is_hovered
	set(value):
		___is_hovered = value
		MouseCursorHandler.toggle_hovering(value, self)

func _ready() -> void:
	___current_health = max_health
	$HpLabel.text = "%d" % max_health
	%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_75]
	SignalManager.on_actor_activated.connect(_on_actor_activated)
	SignalManager.on_object_selected.connect(_on_object_selected)


func _physics_process(_delta: float) -> void:
	match __current_actor_state:
		ACTOR_STATE.MOVING:
			if self.movement_destination == Vector2.INF:
				if __movement_coords.size() > 0:
					self.movement_destination = __movement_coords.pop_back()
				else:
					__stop_movement()
					return
			elif Statics.has_reached_current_destination(self.global_position, self.movement_destination) \
			and __collider_global_pos == Vector2.INF:
				if __movement_coords.size() > 0:
					self.movement_destination = __movement_coords.pop_back()
				else:
					__stop_movement()
					return
			__move_towards_destination()


func __move_towards_destination() -> void:
	var direction: Vector2 = self.global_position.direction_to(self.movement_destination)
	self.velocity = direction * Statics.MOVEMENT_SPEED
	var prev_position : Vector2 = self.global_position
	move_and_slide()
	var last_collision: KinematicCollision2D = null
	for i: int in get_slide_collision_count():
		last_collision = get_slide_collision(i)
	
	# track stuck-age
	if last_collision:
		#print(global_position.distance_to(prev_position))
		#if self.global_position.distance_to(prev_position) < 0.16 and not velocity.is_zero_approx():
		var dist_squared: float = global_position.distance_squared_to(prev_position)
		#print(dist_squared)
		if dist_squared < 0.03 and not velocity.is_zero_approx():
			__stuck_frames += 1
			print("frame %d: %.6f" % [__stuck_frames, dist_squared])
			if __stuck_frames > MAX_STUCK_FRAMES:
				print("STUCK!!!!!!")
				if __movement_coords.size() > 0:
					print("advancing to next destination; resetting stuck frames")
					__stuck_frames = 0
					self.movement_destination = __movement_coords.pop_back()
				else:
					print("stopping movement because stuck")
					__stop_movement()
					
		elif dist_squared > 1:
			__stuck_frames = 0


func __check_flip_sprite(direction: Vector2) -> void:
	# flip sprite and its children
	var flip_scale : float = Statics.UNIT_SCALE
	if direction.x < 0:
		flip_scale = -flip_scale
	if %ActorSprite.scale.x != flip_scale:
		%ActorSprite.scale.x = flip_scale


func current_facing() -> Statics.FACING:
	if %ActorSprite.scale.x <= 0:
		return Statics.FACING.LEFT
	else:
		return Statics.FACING.RIGHT	


func switch_facing() -> void:
	%ActorSprite.scale.x = -%ActorSprite.scale.x
	SignalManager.do_refresh_potential_targets.emit(self)


func attack_emission_location() -> Vector2:
	return %ProjectileEmissionPoint.global_position


func do_movement(coords: Array[Vector2]) -> void:
	SignalManager.do_print_message_to_log.emit(
		"[Player Action #%d]: %s Task #%d => MOVE" % [
			GameStateManager.current_action_number,
			self.display_name,
			GameStateManager.current_player_task_count
		],
		Statics.MSG_TYPE.INFO
	)
	__movement_coords = coords
	self.movement_destination = Vector2.INF
	__collider_global_pos = Vector2.INF
	__knockback_direction = Vector2.INF
	__stuck_frames = 0
	# clear targets
	SignalManager.do_refresh_potential_targets.emit(null)
	# lock camera to me
	SignalManager.do_move_camera.emit(self.global_position)
	#SignalManager.on_start_camera_follow.emit(self)
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	__current_actor_state = ACTOR_STATE.MOVING
	on_movement_toggled.emit(self, true)


## each Actor-child should overwrite this with their own unique attack
func do_attack(target: Node2D) -> void:
	SignalManager.do_print_message_to_log.emit(
		"[Player Action #%d]: %s Task #%d => ATTACK" % [
			GameStateManager.current_action_number,
			self.display_name,
			GameStateManager.current_player_task_count
		],
		Statics.MSG_TYPE.INFO
	)
	SignalManager.do_fire_projectile.emit(self, target, 
										  self.damage, Statics.PROJECTILES.PLAYER_BALL)


func __stop_movement() -> void:
	on_movement_toggled.emit(self, false)
	__current_actor_state = ACTOR_STATE.IDLE
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	SignalManager.do_refresh_potential_targets.emit(self)
	GameStateManager.handle_player_actor_task_complete()


func __die() -> void:
	if GameStateManager.selected_object == self:
		GameStateManager.try_select_object(null)
	SignalManager.do_make_large_explosion.emit(self.global_position, Statics.COLORS.INDIGLO)
	
	# due to facing issues, if i'm facing left then need to change the scale property
	if current_facing() == Statics.FACING.LEFT:
		var death_anim: Animation = $AnimationPlayer.get_animation("death")
		var track_id: int = death_anim.find_track("ActorSprite:scale", Animation.TYPE_VALUE)
		death_anim.track_set_key_value(track_id, 0, Vector2(-Statics.UNIT_SCALE, Statics.UNIT_SCALE))
		death_anim.track_set_key_value(track_id, 1, Vector2(-2 * Statics.UNIT_SCALE, 2 * Statics.UNIT_SCALE))
	
	$AnimationPlayer.play("death")


func __death_animation_finished() -> void:
	SignalManager.do_print_message_to_log.emit("%s was destroyed" % self.display_name, Statics.MSG_TYPE.INFO)
	queue_free()

##################


func _on_object_selected(selected_node: Node2D) -> void:
	if GameStateManager.activated_actor != self:
		if selected_node == self:
			%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.WHITE]
		elif self.is_hovered:
			%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_50]
		else:
			%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_75]


func _on_actor_activated(a: Actor) -> void:
	# underdisk
	if a == self:
		%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.PLAYER_SELECT]
		%BlackBacking.visible = true
		SignalManager.do_refresh_potential_targets.emit(self)
	elif self.is_hovered:
		%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_50]
		%BlackBacking.visible = false
	else:
		%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_75]
		%BlackBacking.visible = false


##########################################


func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if Statics.mouse_actions_enabled() and Input.get_current_cursor_shape() != Input.CURSOR_FORBIDDEN:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			GameStateManager.try_select_object(self)


func _on_mouse_entered() -> void:
	self.is_hovered = true
	if Statics.mouse_actions_enabled() \
	and GameStateManager.activated_actor != self \
	and GameStateManager.selected_object != self:
		%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_50]


func _on_mouse_exited() -> void:
	self.is_hovered = false
	if Statics.mouse_actions_enabled() \
	and GameStateManager.activated_actor != self \
	and GameStateManager.selected_object != self:
		%Underdisk.self_modulate = Statics.ColorDict[Statics.COLORS.GRAY_75]
			
