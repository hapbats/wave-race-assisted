class_name WaveRacer
extends CharacterBody2D

@export var movement_controller: MovementController
@export var movement_controllers: Array[MovementController] = []
@export var active_movement_controller_slot: int = 0

# Legacy scene overrides still use this property. New variants should set the
# curve on the MovementController resource instead.
@export var _theta_d_turn_curve: Curve
@export var velocity_turn_curve: Curve

@onready var debug_overlay: DebugOverlay = get_node_or_null("../DebugLayer/DebugOverlay") as DebugOverlay

var movement_state: MovementState
var movement_states: Array[MovementState] = []
var active_movement_controller: MovementController


func _ready() -> void:
	_prepare_runtime_controllers()
	select_movement_controller(active_movement_controller_slot)


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_echo() or not event.is_pressed():
		return
	
	if event.physical_keycode >= KEY_1 and event.physical_keycode <= KEY_9:
		select_movement_controller(event.physical_keycode - KEY_1)


func _physics_process(delta: float) -> void:
	if active_movement_controller == null:
		return
	
	var movement_input := MovementInput.from_actions()
	active_movement_controller.physics_step(self, movement_state, movement_input, delta)
	
	move_and_slide()
	
	if get_slide_collision_count() > 0:
		var collision := get_slide_collision(0)
		active_movement_controller.handle_collision(self, movement_state, collision)
	
	_update_debug_overlay(movement_input)


func select_movement_controller(slot_index: int) -> void:
	if slot_index < 0 or slot_index >= movement_controllers.size():
		return
	
	var next_controller := movement_controllers[slot_index]
	if next_controller == null:
		return
	
	if active_movement_controller != null:
		active_movement_controller.deactivated(self, movement_state)
	
	active_movement_controller_slot = slot_index
	movement_state = movement_states[slot_index]
	active_movement_controller = next_controller
	movement_controller = active_movement_controller
	active_movement_controller.activated(self, movement_state)
	_update_controller_indicator()
	print("Movement controller ", slot_index + 1, ": ", active_movement_controller.display_name)


func _prepare_runtime_controllers() -> void:
	if movement_controllers.is_empty():
		if movement_controller != null:
			movement_controllers.append(movement_controller)
		else:
			movement_controllers.append(ClassicWaveRacerController.new())
	
	movement_states.clear()
	
	for i in range(movement_controllers.size()):
		var controller := movement_controllers[i]
		if controller == null:
			movement_states.append(MovementState.new())
			continue
		
		movement_controllers[i] = controller.duplicate(true) as MovementController
		_apply_legacy_exports_to_controller(movement_controllers[i])
		movement_states.append(MovementState.new())


func _apply_legacy_exports_to_controller(controller: MovementController) -> void:
	if controller is ClassicWaveRacerController:
		var classic_controller := controller as ClassicWaveRacerController
		if _theta_d_turn_curve != null:
			classic_controller.theta_d_turn_curve = _theta_d_turn_curve
		if velocity_turn_curve != null:
			classic_controller.velocity_turn_curve = velocity_turn_curve


func _update_debug_overlay(movement_input: MovementInput) -> void:
	if debug_overlay == null:
		return
	
	debug_overlay.set_debug_vectors(
		velocity,
		movement_state.nose_direction,
		movement_input.direction,
		movement_state.speed,
		movement_state.max_speed,
		movement_state.max_max_speed
	)
	debug_overlay.update_theta_d_label(movement_state.theta_d, position)


func _update_controller_indicator() -> void:
	if debug_overlay == null:
		return
	
	debug_overlay.set_controller_slot(
		active_movement_controller_slot + 1,
		active_movement_controller.display_name
	)


func _on_nose_collision_body_entered(_body: Node2D) -> void:
	pass
