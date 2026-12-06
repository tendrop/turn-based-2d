extends Node
class_name DoodadManager

#
#func _ready() -> void:
	#SignalManager.on_fire_projectile.connect(_on_fire_projectile)
#
#
#func _on_fire_projectile(source: Node2D, target: Node2D, proj_type: Statics.PROJECTILES) -> void:
	#print("%s fires %s projectile at %s" % [source.display_name,
											#Statics.PROJECTILES.keys()[proj_type],
											#target.display_name])
											#
	## TODO: turn on target's collision surface
	#match proj_type:
		#Statics.PROJECTILES.PLAYER_BALL:
			## Run script for PlayerBall projectile
			#pass
