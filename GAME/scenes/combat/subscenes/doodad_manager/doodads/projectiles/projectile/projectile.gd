extends Node2D
class_name Projectile

signal on_finished(source: Node2D)

# see missile_base in Drive for homing
enum PROJECTILE_TYPE { STRAIGHT, HOMING }
var __current_projectile_type: PROJECTILE_TYPE

const SPEED: float = 275.0

var __damage: int
var __direction: Vector2
var __source_node: Node2D
var __start_pos: Vector2
var __max_distance_squared: float

var __active_sprite: Sprite2D
var __active_area: Area2D

var active: bool = false
var my_color: Statics.COLORS

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_process(false)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not self.active:
		set_process(false)
		return
	
	# TODO if beyond max distance, start fade out tween
	#  which will call __disable when tween animation done
	var current_dist_squared: float = __start_pos.distance_squared_to(self.global_position)
	if current_dist_squared > __max_distance_squared:
		push_warning("projectile missed target somehow")
		__disable()
	
	match __current_projectile_type:
		PROJECTILE_TYPE.STRAIGHT:
			self.global_position += __direction * SPEED * delta
		_:
			push_error("missile can't handle %s" % PROJECTILE_TYPE.keys()[PROJECTILE_TYPE.STRAIGHT])


func fire(source: Node2D, target: Node2D, damage: int, projectile: Statics.PROJECTILES) -> void:	
	self.active = true
	__source_node = source
	__damage = damage
	
	# set color
	if source is Actor:
		my_color = Statics.COLORS.INDIGLO
	elif source is Mob:
		my_color = Statics.COLORS.ORANGE
	else:
		push_error("projectile.fire() had unnknown source: %s" % source.display_name)
	
	$BallSprite.self_modulate = Statics.ColorDict[my_color]
	
	## TODO change Sprite and active Area based on PROJECTILE_TYPE
	match projectile:
		Statics.PROJECTILES.PLAYER_BALL, Statics.PROJECTILES.ENEMY_BALL:
			__current_projectile_type = PROJECTILE_TYPE.STRAIGHT
			__active_sprite = $BallSprite
			__active_area = $BallSprite/BallArea
	
	
	## TODO get offset'd launch position from source if exists
	if source.has_method("attack_emission_location"):
		__start_pos = source.attack_emission_location()
	else:
		__start_pos = source.global_position
	
	__direction = (target.global_position - __start_pos).normalized()
	__max_distance_squared = __start_pos.distance_squared_to(target.global_position)
	
	self.global_position = __start_pos
	__active_sprite.visible = true
	#__active_area.monitorable = true
	__active_area.monitoring = true
	set_process(true)


func __disable() -> void:
	set_process(false)
	__active_sprite.visible = false
	__active_sprite = null
	#__active_area.set_deferred("monitorable", false)
	__active_area.set_deferred("monitoring", false)
	__active_area = null
	set_deferred("active", false)
	on_finished.emit(__source_node)


## should reuse for ALL areas
func _on_area_entered(area: Area2D) -> void:
	var collider: Node2D = area.owner
	if collider == __source_node:
		return
	
	if "current_health" in collider:
		collider.current_health -= __damage
		SignalManager.do_make_small_explosion.emit(self.global_position, self.my_color)
		SignalManager.do_print_message_to_log.emit(
			"%s hit %s for %.1f damage" % [
				__source_node.display_name,
				collider.display_name,
				__damage],
			Statics.MSG_TYPE.INFO)
	else:
		push_error(
			"projectile collided with area did not have current_health '%s'"
			% collider.display_name)
	
	__disable()
