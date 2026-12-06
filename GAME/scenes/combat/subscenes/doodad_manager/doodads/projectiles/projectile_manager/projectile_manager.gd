extends Node
class_name ProjectileManager

const PROJECTILE = preload("uid://3ibloxqftuma")

var __projectile_pool: Array[Projectile] = []


func _ready() -> void:
	SignalManager.on_fire_projectile.connect(_on_fire_projectile)
	for i: int in 6:
		generate_new()


func generate_new() -> Projectile:
	var p: Projectile = PROJECTILE.instantiate()
	self.add_child(p)
	__projectile_pool.append(p)
	return p
	

func _on_fire_projectile(source: Node2D, target: Node2D, damage: float, type: Statics.PROJECTILES) -> void:
	var proj: Projectile
	for p: Projectile in __projectile_pool:
		if !p.active:
			proj = p
			break
	if !proj:
		proj = generate_new()
	
	proj.fire(source, target, damage, type)
