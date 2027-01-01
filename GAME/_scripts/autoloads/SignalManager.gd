extends Node

## 'do' means the action needs to happen after this signal is heard
## 'on' means it already happened, and you need to respond

@warning_ignore_start("unused_signal")


## emitted by: PrimaryCombat
## heard by: minimap
signal on_new_game_started

######## CAMERA
## emitted by: Actor
## heard by: CombatCamera
signal do_start_camera_follow(n: Node2D)
signal do_stop_camera_follow
signal do_move_camera(global_loc: Vector2)

## WORLD BAKING
## emitted by MobMovement; heard by world_navigation.gd
signal do_rebake_world(mob_thats_moving: Mob)
## emitted by world_navigation.gd; heardyby mob
signal on_world_rebake_complete

############ KEYHANDLER

## emitted by KeyHandler
## heard by MovementPlotter
## note: since keyhandler is Node, need to use get_local_mouse_position()
## to get coords; can't pass as argument
signal on_world_left_clicked()

## emitted by KeyHandler
## heard by MovementPlotter
signal do_try_remove_movement_pivot_point()


############## update CombatUI elements
## emitted by: gameStateManager
## heard by: CombatUi
signal on_cycle_count_changed(cycle: int)

## emitted by: GameStateManager
## heard by: CombatUi, KeyboardMap
signal on_action_count_changed(current_action: int, max_action: int)

## emitted by: MouseCursorHandler
## heard by: CombatUi
signal on_show_hover_label_changed(my_text: String)


## emitted by: GameStateManager
## heard by: CombatUi
signal on_object_selected(n: Node2D)
## emitted by: GameStateManager
signal on_actor_activated(a: Actor)

## emitted by: lots
## heard by: ScrollingLog (in CombatUi)
signal do_print_message_to_log(msg: String, msg_type: Statics.MSG_TYPE)

## emitted by: KeyHandler
## heard by: PlayerActorsTable
signal do_select_next_player_actor()

## emitted by: KeyHandler
## heard by: PlayerAiming
signal do_select_next_aiming_target()


## emitted by: Actor
## heard by: PlayerAiming 
signal do_refresh_potential_targets(my_actor: Actor)
## emitted by: PlayerAiming
## heard by: e_button
signal on_potential_targets_refesh_finished()


## emitted by: MovementPlotter
## heard by: PlayerMovementPanel
signal on_update_player_movement_distance(dist: float)

### MiniMap ###
## emitted by: ???
## heard by: MiniMap
signal on_add_minimap_marker(n: Node2D, my_type: Statics.MINIMAP_MARKER_TYPE)
signal on_remove_minimap_marker(n: Node2D)

### End MiniMap ###

############### DooDads

## EMITTED BY: Actor, Mob
## HEARD BY: DoodadManager
signal do_fire_projectile(source: Node2D, target: Node2D, damage: int, type: Statics.PROJECTILES)

## EMITTED BY: Projectile
## HEARD BY: DoodatManager
signal do_make_small_explosion(global_loc: Vector2, my_color: Statics.COLORS)
signal do_make_large_explosion(global_loc: Vector2, my_color: Statics.COLORS)
signal do_make_floating_combat_text(global_loc: Vector2, my_text: String, my_color: Statics.COLORS)


################ Actions

## emitted by: GameStateManager
## heard by: KeyboardMap
signal on_game_state_changed(new_state: GameStateManager.GAME_STATE)
#signal on_make_movement_plot_marker_doodad(global_pos: Vector2)

## communication between GameStateManager and MovementPlotter
signal do_query_can_move_check
signal on_return_query_can_move(can_move: bool)


## EMITTED by: GameStateManager
## HEARD BY: EnemyTurnHandler
#signal on_start_enemy_turn(number_of_actions: int)
#signal on_end_enemy_turn
