extends Node
class_name ProjectileManager

const PROJECTILE = preload("uid://3ibloxqftuma")

var __projectile_pool: Array[Projectile] = []

func _ready() -> void:
	SignalManager.do_fire_projectile.connect(_do_fire_projectile)
	for i: int in 6:
		generate_new()


func generate_new() -> Projectile:
	var p: Projectile = PROJECTILE.instantiate()
	p.on_finished.connect(_on_finished)
	self.add_child(p)
	__projectile_pool.append(p)
	return p
	

func _do_fire_projectile(source: Node2D, target: Node2D, damage: int, type: Statics.PROJECTILES) -> void:
	var proj: Projectile
	for p: Projectile in __projectile_pool:
		if !p.active:
			proj = p
			break
	if !proj:
		proj = generate_new()
	
	proj.fire(source, target, damage, type)
	

func _on_finished(source: Node2D) -> void:
	if source is Actor:
		GameStateManager.handle_player_actor_task_complete()
	elif source is Mob:
		source.__task_finished()
	else:
		push_error("ProjectileManager._on_finished can not handle %s" % source.display_name)
