class_name CameraController
extends Node3D

@export var min_distance := 1.5
@export var max_distance := 4.0
@export var zoom_speed := 0.5
@export var smoothness := 0.1
@export var default_distance := 3.5

var _target_distance := 3.5
var _current_distance := 3.5
var _camera: Camera3D

func _ready():
	_camera = Camera3D.new()
	_camera.position = Vector3(0, 0, _current_distance)
	_camera.look_at(Vector3.ZERO, Vector3.UP)
	_camera.far = 100.0
	_camera.near = 0.1
	_camera.fov = 50
	add_child(_camera)
	
	_current_distance = default_distance
	_target_distance = default_distance
	_update_camera_position()

func _input(event: InputEvent):
	# 鼠标滚轮缩放
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_target_distance -= zoom_speed
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_target_distance += zoom_speed
		
		_target_distance = clamp(_target_distance, min_distance, max_distance)

func _process(delta: float):
	if abs(_current_distance - _target_distance) > 0.001:
		_current_distance = lerp(_current_distance, _target_distance, smoothness)
		_update_camera_position()

func _update_camera_position():
	if _camera:
		_camera.position = Vector3(0, 0, _current_distance)

func reset_zoom():
	_target_distance = default_distance

func zoom_to(distance: float, duration: float = 1.0):
	"""动画缩放到指定距离"""
	var tween = create_tween()
	tween.tween_property(self, "_target_distance", clamp(distance, min_distance, max_distance), duration)

func get_target_distance() -> float:
	return _target_distance

func is_zooming() -> bool:
	return abs(_current_distance - _target_distance) > 0.01
