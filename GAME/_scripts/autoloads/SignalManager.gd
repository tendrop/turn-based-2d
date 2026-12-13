extends Node

@warning_ignore_start("unused_signal")

######## CAMERA
## emitted by: Actor
## heard by: CombatCamera
signal on_start_camera_follow(n: Node2D)
signal on_stop_camera_follow
signal on_move_camera(global_loc: Vector2)

## WORLD BAKING
## emitted by Mob; heard by world_navigation.gd
signal on_rebake_world(mob_thats_moving: Mob)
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
signal on_try_remove_movement_pivot_point()

### emitted by r_button
### heard by MovementPlotter
#signal on_start_player_movement_pressed()


############## update CombatUI elements
## emitted by: gameStateManager
## heard by: CombatUi
signal on_cycle_count_changed(cycle: int)

## emitted by: GameStateManager
## heard by: CombatUi, KeyboardMap
signal on_action_count_changed(current_action: int, max_action: int)

## emitted by: GameStateManager
## heard by: PlayerExecutionPanel
#signal on_show_player_task_two(a: Actor)


## emitted by: GameStateManager
## heard by: CombatUi
signal on_object_selected(n: Node2D)

## emitted by: Q Button
## heard by: 
signal on_object_selection_cleared()

### emitted by: Actor
### heard by: GameStateManager
#signal on_actor_activated(a: Actor)


## emitted by: lots
## heard by: ScrollingLog (in CombatUi)
signal on_print_message_to_log(msg: String, msg_type: Statics.MSG_TYPE)

## emitted by: KeyHandler
## heard by: PlayerActorsTable
signal on_select_next_player_actor()

## emitted by: KeyHandler
## heard by: PlayerAiming
signal on_select_next_aiming_target()

## emitted by: MovementPlotter
## heard by: PlayerMovementPanel
signal on_update_player_movement_distance(dist: float)


############### DooDads
signal on_move_hover_circle(visible: bool, global_loc: Vector2)

## EMITTED BY: Actor, Mob
## HEARD BY: DoodadManager
signal on_fire_projectile(source: Node2D, target: Node2D, damage: int, type: Statics.PROJECTILES)

## EMITTED BY: Projectile
## HEARD BY: DoodatManager
signal on_make_small_explosion(global_loc: Vector2, my_color: Statics.COLORS)
signal on_make_large_explosion(global_loc: Vector2, my_color: Statics.COLORS)
signal on_make_floating_combat_text(global_loc: Vector2, my_text: String, my_color: Statics.COLORS)


################ Actions

## emitted by: GameStateManager
## heard by: KeyboardMap
signal on_game_state_changed(new_state: GameStateManager.GAME_STATE)
#signal on_make_movement_plot_marker_doodad(global_pos: Vector2)

## communication between GameStateManager and MovementPlotter
signal on_query_can_move
signal on_return_query_can_move(can_move: bool)


## EMITTED by: GameStateManager
## HEARD BY: EnemyTurnHandler
signal on_start_enemy_turn(number_of_actions: int)
signal on_end_enemy_turn
