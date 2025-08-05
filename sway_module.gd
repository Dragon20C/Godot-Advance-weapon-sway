extends Node

@export_group("Sway Settings")
@export var enable : bool = true
## Node that holds the items that will sway
@export var sway_container : Node3D
## How smooth you want the sway to be
@export var smooth_speed : float = 4.0
## We need a max velocity to create a 0 to 1 range
@export var max_velocity : float = 50.0
## A Threshold is used to check if we are moving the mouse or not
@export var threshold : float = 2.0
## The max rotation in degrees
@export var max_sway : float = 8.0
## The max rotation in degrees
@export var max_pitch : float = 8.0
## The max rotation in degrees
@export var max_roll : float = 10.0
## Converted variables into radians
@onready var _max_sway : float = deg_to_rad(max_sway)
@onready var _max_pitch : float = deg_to_rad(max_pitch)
@onready var _max_roll : float = deg_to_rad(max_roll)


## PRIVATE ##
const scaler : float = 0.01
var mouse_velocity: Vector2 = Vector2.ZERO
var sway_rot : float = 0.0
var roll_rot : float = 0.0
var pitch_rot : float = 0.0
	
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		# The mouse movement is temporary stored
		mouse_velocity = (event.relative / get_physics_process_delta_time()) * scaler

func _process(delta: float) -> void:
	# Sway can be disabled to stop reading mouse input when in menus etc.
	if enable:
		# The values for x and y are clamped between a range
		var x_clamped : float = clampf(mouse_velocity.x,-max_velocity,max_velocity)
		var y_clamped : float = clampf(mouse_velocity.y,-max_velocity,max_velocity)
		# if the velocity is passed a threshold then we can move it
		if (x_clamped > threshold or x_clamped < -threshold):
			# we can get a 0 to 1 range simply by deviding it by the max velocity
			# this works for negative values as well so its perfect!
			var percentage : float = x_clamped / max_velocity
			# Update the values using the 0.0 to 1.0 range percentage value allows the max to be exact.
			sway_rot = _max_sway * percentage
			roll_rot = _max_roll * percentage
		else:
			sway_rot = 0.0
			roll_rot = 0.0
		# the same for the vertical plane as well.
		if (y_clamped > threshold or y_clamped < -threshold):
			var percentage : float = y_clamped / max_velocity
			pitch_rot = _max_pitch * percentage
		else:
			pitch_rot = 0.0
		
		# You can remove the lerpf to get a rough sway, it is a slightly twitchy version.
		sway_container.rotation.y = lerpf(sway_container.rotation.y,-sway_rot,smooth_speed * delta)
		sway_container.rotation.z = lerpf(sway_container.rotation.z,-roll_rot,smooth_speed * delta)
		sway_container.rotation.x = lerpf(sway_container.rotation.x,-pitch_rot,smooth_speed * delta)
	
