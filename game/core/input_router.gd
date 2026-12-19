extends Node

signal pause_requested
signal text_requested

var mirror := false
var move_id := -1
var look_id := -1
var origin := Vector2.ZERO
var axis := Vector2.ZERO
var look := Vector2.ZERO
var use_pressed := false
var touch := DisplayServer.is_touchscreen_available() and OS.has_feature("mobile")
var locked := false
var manage_pointer := true
var jump_pressed := false
var low := false
var pad := false
var sensitivity := 1.
var dead_zone := .16
var inversion := Vector2.ONE
var toggle_run := false
var run_latched := false
var hold_low := false
func configure(prefs) -> void:
	sensitivity = prefs.GAINS[prefs.sensitivity]
	inversion = Vector2(-1 if prefs.invert_x else 1,-1 if prefs.invert_y else 1)
	dead_zone = prefs.ZONES[prefs.dead_zone]
	toggle_run = prefs.toggle_run
	hold_low = prefs.hold_low
	run_latched = false

func reset(block: bool) -> void:
	locked = block
	run_latched = false
	if hold_low: low = false
	jump_pressed = false
	move_id = -1
	look_id = -1
	axis = Vector2.ZERO
	look = Vector2.ZERO
	use_pressed = false
	if manage_pointer and not touch and DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if block else Input.MOUSE_MODE_CAPTURED

func movement() -> Vector2:
	if locked:
		return Vector2.ZERO
	if move_id >= 0:
		return axis.normalized()*clampf((axis.length()-dead_zone)/(1.-dead_zone),0.,1.)
	var keys := Input.get_vector("west","east","forward","back")
	var stick := _stick(JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y)
	return stick if stick.length_squared()>keys.length_squared() else keys

func _stick(x_axis: JoyAxis, y_axis: JoyAxis) -> Vector2:
	var devices := Input.get_connected_joypads()
	if devices.is_empty():
		return Vector2.ZERO
	var axis_pair := Vector2(Input.get_joy_axis(devices[0],x_axis),Input.get_joy_axis(devices[0],y_axis))
	if axis_pair.length()<=dead_zone:
		return Vector2.ZERO
	pad = true
	return axis_pair.normalized()*clampf((axis_pair.length()-dead_zone)/(1.-dead_zone),0.,1.)

func consume_look(delta: float) -> Vector2:
	var turn := look + _stick(JOY_AXIS_RIGHT_X,JOY_AXIS_RIGHT_Y)*delta*2.5
	look = Vector2.ZERO
	return turn*sensitivity*inversion

func sprinting() -> bool:
	return (move_id >= 0 and axis.length()>.94) or (run_latched if toggle_run else Input.is_action_pressed("sprint"))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventJoypadButton:
		pad = true
	elif event is InputEventKey or event is InputEventScreenTouch:
		pad = false
	if event.is_action_pressed("pause"):
		pause_requested.emit()
		return
	if event.is_action_pressed("larger_text"):
		text_requested.emit()
		return
	if locked:
		return
	if toggle_run and event.is_action_pressed("sprint"): run_latched = not run_latched
	if hold_low and event.is_action_released("crouch"): low = false
	if event.is_action_pressed("jump"):
		jump_pressed = true
	elif event.is_action_pressed("crouch"):
		low = true if hold_low else not low
	elif event.is_action_pressed("use"):
		use_pressed = true
	elif event is InputEventMouseMotion and not touch and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		pad = false
		look += event.screen_relative*.003
	elif event is InputEventScreenTouch:
		touch = true
		var size := get_viewport().get_visible_rect().size
		if event.pressed:
			var stick_x:float = size.x-event.position.x if mirror else event.position.x
			if stick_x < size.x*.46 and move_id == -1:
				move_id = event.index
				origin = event.position
			elif look_id == -1:
				look_id = event.index
		else:
			if move_id == event.index:
				move_id = -1
				axis = Vector2.ZERO
			if look_id == event.index:
				look_id = -1
	elif event is InputEventScreenDrag:
		if event.index == move_id:
			axis = ((event.position-origin)/84.).limit_length()
		if event.index == look_id:
			look += event.relative*.005

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_inside_tree() and not locked and manage_pointer:
		pause_requested.emit()

const Bindings = preload("res://core/bindings.gd")
func label(action: StringName) -> String:
	return Bindings.label(action,pad)
