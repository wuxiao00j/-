class_name BorderRenderer
extends Node3D

@export_group("数据")
@export_file("*.geojson") var geojson_path: String = ""
@export var line_color: Color = Color.GREEN
@export var line_height: float = 1.02

@export_group("LOD设置")
@export var use_lod: bool = true
@export var lod_distance_near: float = 2.5

var _camera: Camera3D
var _loaded := false
var _material: StandardMaterial3D
var _mesh_instance: MeshInstance3D

func _ready():
	_camera = get_viewport().get_camera_3d()
	add_to_group("borders")
	
	if not geojson_path.is_empty():
		load_borders()

func load_borders():
	if _loaded:
		return
	
	var file = FileAccess.open(geojson_path, FileAccess.READ)
	if file == null:
		push_error("无法加载边界文件: " + geojson_path)
		return
	
	var json_string = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var error = json.parse(json_string)
	
	if error != OK:
		push_error("JSON解析失败，错误码: " + str(error))
		return
	
	var data = json.get_data()
	_draw_borders(data)
	_loaded = true

func _draw_borders(data: Dictionary):
	_material = StandardMaterial3D.new()
	_material.albedo_color = line_color
	_material.emission_enabled = true
	_material.emission = line_color
	_material.emission_energy = 1.2  # 增加发光强度让线条更明显
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA  # 启用透明度
	
	_mesh_instance = MeshInstance3D.new()
	var mesh = ImmediateMesh.new()
	_mesh_instance.mesh = mesh
	_mesh_instance.material_override = _material
	add_child(_mesh_instance)
	
	var features: Array = data.get("features", [])
	print("绘制 ", features.size(), " 个地理特征: ", geojson_path)
	
	for feature in features:
		var geom: Dictionary = feature.get("geometry", {})
		var geom_type: String = geom.get("type", "")
		var coords: Array = geom.get("coordinates", [])
		
		match geom_type:
			"Polygon":
				_draw_polygon(coords, mesh)
			"MultiPolygon":
				for polygon in coords:
					_draw_polygon(polygon, mesh)
			"LineString":
				_draw_linestring(coords, mesh)
	
	print("边界绘制完成: ", geojson_path)

func _draw_polygon(rings: Array, mesh: ImmediateMesh):
	if rings.is_empty():
		return
	var outer_ring: Array = rings[0]
	_draw_linestring(outer_ring, mesh)

func _draw_linestring(points: Array, mesh: ImmediateMesh):
	if points.size() < 2:
		return
	
	# LOD 简化：根据距离决定采样步长
	var step = _get_lod_step()
	
	mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	
	var i = 0
	while i < points.size() - step:
		var lon1 = points[i][0]
		var lat1 = points[i][1]
		var lon2 = points[i + step][0]
		var lat2 = points[i + step][1]
		
		var p1 = _lat_lon_to_vector3(lat1, lon1)
		var p2 = _lat_lon_to_vector3(lat2, lon2)
		
		mesh.surface_add_vertex(p1)
		mesh.surface_add_vertex(p2)
		
		i += step
	
	mesh.surface_end()

func _get_lod_step() -> int:
	if not _camera or not use_lod:
		return 1
	
	var dist = _camera.global_position.distance_to(global_position)
	
	if dist < 2.0:
		return 1
	elif dist < 3.0:
		return 2
	else:
		return 4

func _lat_lon_to_vector3(lat: float, lon: float) -> Vector3:
	var phi = deg_to_rad(90.0 - lat)
	var theta = deg_to_rad(lon + 180.0)
	var r = line_height
	
	var x = -r * sin(phi) * cos(theta)
	var z = r * sin(phi) * sin(theta)
	var y = r * cos(phi)
	
	return Vector3(x, y, z)

func set_night_mode(enabled: bool):
	if _material:
		if enabled:
			_material.emission_energy = 2.0
		else:
			_material.emission_energy = 0.8
