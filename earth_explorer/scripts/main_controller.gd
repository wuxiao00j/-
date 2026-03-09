class_name MainController
extends Node3D

@onready var earth: EarthController = $EarthGroup/Earth
@onready var camera_controller: CameraController = $CameraRig/CameraController
@onready var region_selector: RegionSelector = $EarthGroup/RegionSelector
@onready var ui: UIController = $UI

func _ready():
	print("MainController: 初始化")
	earth.double_clicked.connect(_on_double_clicked)

func _input(event: InputEvent):
	if event is InputEventScreenTouch and event.pressed:
		_handle_tap(event.position)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_tap(event.position)

func _handle_tap(screen_pos: Vector2):
	# 射线检测获取点击位置
	var ray_result = _get_raycast_result(screen_pos)
	if not ray_result:
		return
	
	# 将世界坐标转换为经纬度
	var lat_lon = region_selector.world_pos_to_lat_lon(ray_result.position)
	if lat_lon == Vector2.ZERO:
		return
	
	var lat = lat_lon.x
	var lon = lat_lon.y
	
	# 检测点击的区域
	var region = region_selector.find_region_at(lat, lon)
	if region.size() > 0:
		var region_name = region.get("name", "未知")
		var region_type = region.get("type", "")
		var cn_name = region.get("cn_name", region_name)
		ui.show_region_info(cn_name, region_type)
		region_selector.highlight_region(region_name, region_type)
		print("✓ 识别到 ", region_type, ": ", cn_name, " (", lat, ", ", lon, ")")
	else:
		ui.show_region_info("经纬度: %.2f°, %.2f°" % [lat, lon], "海洋/未识别区域")
		region_selector.clear_highlight()
		print("✗ 未识别区域")

func _get_raycast_result(screen_pos: Vector2) -> Dictionary:
	var camera = get_viewport().get_camera_3d()
	if not camera:
		return {}
	
	var space_state = get_world_3d().direct_space_state
	var from = camera.project_ray_origin(screen_pos)
	var to = from + camera.project_ray_normal(screen_pos) * 100
	
	var query = PhysicsRayQueryParameters3D.create(from, to)
	query.collide_with_bodies = true
	return space_state.intersect_ray(query)

func _on_double_clicked():
	earth.reset_view()
	earth.enable_auto_rotate()
	camera_controller.reset_zoom()
	ui.show_focus_tip()
