class_name EarthController
extends MeshInstance3D

@export var rotation_speed := 0.005
@export var inertia_damping := 0.95
@export var auto_rotate_delay := 5.0
@export var auto_rotate_speed := 0.1

var _velocity := Vector2.ZERO
var _idle_time := 0.0
var _is_dragging := false
var _last_click_time := 0.0
var _material: StandardMaterial3D
var _is_night_mode := false
var _china_rotation = Vector3(deg_to_rad(-35), deg_to_rad(175), 0)

var _manual_interaction := false

signal double_clicked

func _ready():
	add_to_group("earth")
	
	mesh = SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = 64
	mesh.rings = 32
	
	_material = StandardMaterial3D.new()
	
	var texture_path = "res://textures/earth_diffuse.jpg"
	if ResourceLoader.exists(texture_path):
		var tex = load(texture_path)
		if tex:
			_material.albedo_texture = tex
			_material.uv1_offset = Vector3(0.25, 0, 0)
	
	_material.roughness = 0.8
	_material.metallic = 0.1
	material_override = _material
	
	rotation = _china_rotation
	_manual_interaction = false
	_idle_time = 0.0

func _input(event: InputEvent):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_is_dragging = true
				_idle_time = 0.0
				var now = Time.get_ticks_msec()
				if now - _last_click_time < 300:
					double_clicked.emit()
				_last_click_time = now
			else:
				_is_dragging = false
	
	elif event is InputEventMouseMotion and _is_dragging:
		_handle_drag(event.relative)
		_idle_time = 0.0
	
	elif event is InputEventScreenTouch:
		if event.pressed:
			_is_dragging = true
			_idle_time = 0.0
		else:
			_is_dragging = false
	
	elif event is InputEventScreenDrag:
		_handle_drag(event.relative)
		_idle_time = 0.0

func _handle_drag(relative: Vector2):
	rotate_y(relative.x * rotation_speed)
	rotate_x(relative.y * rotation_speed)
	rotation.x = clamp(rotation.x, deg_to_rad(-85), deg_to_rad(85))
	_velocity = relative * rotation_speed
	_manual_interaction = true

func _process(delta: float):
	if _is_dragging:
		return
	
	if _velocity.length() > 0.001:
		rotate_y(_velocity.x)
		rotate_x(_velocity.y)
		rotation.x = clamp(rotation.x, deg_to_rad(-85), deg_to_rad(85))
		_velocity *= inertia_damping
		_idle_time = 0.0
		_manual_interaction = true
	else:
		# 自动旋转
		if not _manual_interaction:
			_idle_time += delta
			if _idle_time > auto_rotate_delay:
				rotate_y(deg_to_rad(auto_rotate_speed) * delta)

func reset_view():
	var tween = create_tween()
	tween.tween_property(self, "rotation", _china_rotation, 0.5)
	_velocity = Vector2.ZERO
	_manual_interaction = false

func enable_auto_rotate():
	_manual_interaction = false
	_idle_time = 0.0

func set_night_mode(enabled: bool):
	_is_night_mode = enabled
	if _material:
		_material.emission_enabled = enabled
		if enabled:
			_material.emission = Color(0.05, 0.05, 0.1)
			_material.emission_energy = 0.5
