class_name RegionSelector
extends Node3D

signal region_selected(name: String, type: String)

var _world_borders_data: Dictionary = {}
var _china_borders_data: Dictionary = {}
var _earth: MeshInstance3D = null

# 高亮网格实例
var _highlight_mesh: MeshInstance3D = null

# 国家中文名称映射 (部分常用国家)
var _country_name_cn: Dictionary = {
	"China": "中国",
	"United States of America": "美国",
	"United States": "美国",
	"Russia": "俄罗斯",
	"Brazil": "巴西",
	"Australia": "澳大利亚",
	"Canada": "加拿大",
	"India": "印度",
	"Argentina": "阿根廷",
	"Kazakhstan": "哈萨克斯坦",
	"Algeria": "阿尔及利亚",
	"Democratic Republic of the Congo": "刚果(金)",
	"Saudi Arabia": "沙特阿拉伯",
	"Mexico": "墨西哥",
	"Indonesia": "印度尼西亚",
	"Sudan": "苏丹",
	"Libya": "利比亚",
	"Iran": "伊朗",
	"Mongolia": "蒙古",
	"Peru": "秘鲁",
	"Chad": "乍得",
	"Niger": "尼日尔",
	"Angola": "安哥拉",
	"Mali": "马里",
	"South Africa": "南非",
	"Ethiopia": "埃塞俄比亚",
	"Bolivia": "玻利维亚",
	"Mauritania": "毛里塔尼亚",
	"Egypt": "埃及",
	"Tanzania": "坦桑尼亚",
	"Nigeria": "尼日利亚",
	"Venezuela": "委内瑞拉",
	"Namibia": "纳米比亚",
	"Mozambique": "莫桑比克",
	"Pakistan": "巴基斯坦",
	"Turkey": "土耳其",
	"Chile": "智利",
	"Zambia": "赞比亚",
	"Myanmar": "缅甸",
	"Afghanistan": "阿富汗",
	"Somalia": "索马里",
	"Central African Republic": "中非共和国",
	"South Sudan": "南苏丹",
	"Ukraine": "乌克兰",
	"Madagascar": "马达加斯加",
	"Botswana": "博茨瓦纳",
	"Kenya": "肯尼亚",
	"France": "法国",
	"Yemen": "也门",
	"Thailand": "泰国",
	"Spain": "西班牙",
	"Turkmenistan": "土库曼斯坦",
	"Cameroon": "喀麦隆",
	"Papua New Guinea": "巴布亚新几内亚",
	"Sweden": "瑞典",
	"Uzbekistan": "乌兹别克斯坦",
	"Morocco": "摩洛哥",
	"Iraq": "伊拉克",
	"Paraguay": "巴拉圭",
	"Zimbabwe": "津巴布韦",
	"Norway": "挪威",
	"Japan": "日本",
	"Germany": "德国",
	"Republic of the Congo": "刚果(布)",
	"Finland": "芬兰",
	"Vietnam": "越南",
	"Malaysia": "马来西亚",
	"Poland": "波兰",
	"Oman": "阿曼",
	"Italy": "意大利",
	"Philippines": "菲律宾",
	"Ecuador": "厄瓜多尔",
	"Burkina Faso": "布基纳法索",
	"New Zealand": "新西兰",
	"Gabon": "加蓬",
	"Guinea": "几内亚",
	"United Kingdom": "英国",
	"Ghana": "加纳",
	"Romania": "罗马尼亚",
	"Laos": "老挝",
	"Uganda": "乌干达",
	"Guyana": "圭亚那",
	"Belarus": "白俄罗斯",
	"Kyrgyzstan": "吉尔吉斯斯坦",
	"Senegal": "塞内加尔",
	"Syria": "叙利亚",
	"Cambodia": "柬埔寨",
	"Uruguay": "乌拉圭",
	"Tunisia": "突尼斯",
	"Suriname": "苏里南",
	"Bangladesh": "孟加拉国",
	"Nepal": "尼泊尔",
	"Tajikistan": "塔吉克斯坦",
	"Greece": "希腊",
	"Nicaragua": "尼加拉瓜",
	"North Korea": "朝鲜",
	"Malawi": "马拉维",
	"Eritrea": "厄立特里亚",
	"Benin": "贝宁",
	"Honduras": "洪都拉斯",
	"Liberia": "利比里亚",
	"Bulgaria": "保加利亚",
	"Cuba": "古巴",
	"Guatemala": "危地马拉",
	"Iceland": "冰岛",
	"South Korea": "韩国",
	"Hungary": "匈牙利",
	"Jordan": "约旦",
	"Portugal": "葡萄牙",
	"Serbia": "塞尔维亚",
	"Azerbaijan": "阿塞拜疆",
	"Austria": "奥地利",
	"United Arab Emirates": "阿联酋",
	"Czech Republic": "捷克",
	"Panama": "巴拿马",
	"Sierra Leone": "塞拉利昂",
	"Ireland": "爱尔兰",
	"Georgia": "格鲁吉亚",
	"Sri Lanka": "斯里兰卡",
	"Lithuania": "立陶宛",
	"Latvia": "拉脱维亚",
	"Croatia": "克罗地亚",
	"Bosnia and Herzegovina": "波黑",
	"Costa Rica": "哥斯达黎加",
	"Dominican Republic": "多米尼加",
	"Slovakia": "斯洛伐克",
	"Estonia": "爱沙尼亚",
	"Denmark": "丹麦",
	"Netherlands": "荷兰",
	"Switzerland": "瑞士",
	"Bhutan": "不丹",
	"Guinea-Bissau": "几内亚比绍",
	"Taiwan": "中国台湾",
	"Moldova": "摩尔多瓦",
	"Belgium": "比利时",
	"Lesotho": "莱索托",
	"Armenia": "亚美尼亚",
	"Albania": "阿尔巴尼亚",
	"Solomon Islands": "所罗门群岛",
	"Equatorial Guinea": "赤道几内亚",
	"Burundi": "布隆迪",
	"Haiti": "海地",
	"Rwanda": "卢旺达",
	"North Macedonia": "北马其顿",
	"Djibouti": "吉布提",
	"Belize": "伯利兹",
	"El Salvador": "萨尔瓦多",
	"Israel": "以色列",
	"Slovenia": "斯洛文尼亚",
	"Fiji": "斐济",
	"Kuwait": "科威特",
	"Eswatini": "斯威士兰",
	"East Timor": "东帝汶",
	"Bahamas": "巴哈马",
	"Montenegro": "黑山",
	"Vanuatu": "瓦努阿图",
	"Qatar": "卡塔尔",
	"Gambia": "冈比亚",
	"Jamaica": "牙买加",
	"Lebanon": "黎巴嫩",
	"Cyprus": "塞浦路斯",
	"Brunei": "文莱",
	"Trinidad and Tobago": "特立尼达和多巴哥",
	"Cape Verde": "佛得角",
	"Samoa": "萨摩亚",
	"Luxembourg": "卢森堡",
	"Mauritius": "毛里求斯",
	"Comoros": "科摩罗",
	"São Tomé and Príncipe": "圣多美和普林西比",
	"Kiribati": "基里巴斯",
	"Dominica": "多米尼克",
	"Tonga": "汤加",
	"Micronesia": "密克罗尼西亚",
	"Singapore": "新加坡",
	"Bahrain": "巴林",
	"Saint Lucia": "圣卢西亚",
	"Andorra": "安道尔",
	"Palau": "帕劳",
	"Seychelles": "塞舌尔",
	"Antigua and Barbuda": "安提瓜和巴布达",
	"Barbados": "巴巴多斯",
	"Saint Vincent and the Grenadines": "圣文森特和格林纳丁斯",
	"Grenada": "格林纳达",
	"Malta": "马耳他",
	"Maldives": "马尔代夫",
	"Saint Kitts and Nevis": "圣基茨和尼维斯",
	"Marshall Islands": "马绍尔群岛",
	"Liechtenstein": "列支敦士登",
	"San Marino": "圣马力诺",
	"Tuvalu": "图瓦卢",
	"Nauru": "瑙鲁",
	"Monaco": "摩纳哥",
	"Vatican": "梵蒂冈"
}

func _ready():
	_load_geojson_data()
	
	# 延迟获取地球引用
	await get_tree().process_frame
	_earth = get_node_or_null("../Earth")

func _load_geojson_data():
	var world_file = FileAccess.open("res://data/world_borders.geojson", FileAccess.READ)
	if world_file:
		var json_string = world_file.get_as_text()
		world_file.close()
		var json = JSON.new()
		var error = json.parse(json_string)
		if error == OK:
			_world_borders_data = json.get_data()
			print("加载世界边界数据: ", _world_borders_data.get("features", []).size(), " 个国家")
	
	var china_file = FileAccess.open("res://data/china_provinces.geojson", FileAccess.READ)
	if china_file:
		var json_string = china_file.get_as_text()
		china_file.close()
		var json = JSON.new()
		var error = json.parse(json_string)
		if error == OK:
			_china_borders_data = json.get_data()
			print("加载中国边界数据: ", _china_borders_data.get("features", []).size(), " 个省份")

func world_pos_to_lat_lon(world_pos: Vector3) -> Vector2:
	"""将世界坐标转换为经纬度，考虑地球旋转"""
	if not _earth:
		return Vector2.ZERO
	
	# 使用 to_local 获取本地坐标（会自动处理旋转和缩放）
	var local_pos = _earth.to_local(world_pos)
	
	# 归一化（去除缩放影响）
	var n = local_pos.normalized()
	
	# 计算纬度：y 坐标对应纬度（y 向上为正 = 北纬为正）
	var lat = rad_to_deg(asin(clamp(n.y, -1.0, 1.0)))
	
	# 计算经度：使用 x 和 z 坐标
	# atan2(z, -x) 给出 theta，然后 lon = theta - 180
	var theta = atan2(n.z, -n.x)
	var lon = rad_to_deg(theta) - 180.0
	
	# 规范化到 [-180, 180]
	while lon > 180:
		lon -= 360
	while lon < -180:
		lon += 360
	
	return Vector2(lat, lon)

func _vector3_to_lat_lon(pos: Vector3) -> Vector2:
	"""将本地3D坐标转换为经纬度"""
	var r = pos.length()
	if r < 0.001:
		return Vector2.ZERO
	
	# 归一化
	var n = pos / r
	
	# 纬度计算: lat = asin(y/r)
	var lat = rad_to_deg(asin(clamp(n.y, -1.0, 1.0)))
	
	# 经度计算
	var theta = atan2(n.z, -n.x)
	var lon = rad_to_deg(theta) - 180.0
	
	# 规范化到 [-180, 180]
	while lon > 180:
		lon -= 360
	while lon < -180:
		lon += 360
	
	return Vector2(lat, lon)

func find_region_at(lat: float, lon: float) -> Dictionary:
	# 先检查中国（优先级更高）
	var china_result = _find_in_china(lat, lon)
	if china_result.size() > 0:
		return china_result
	
	# 再检查世界
	var world_result = _find_in_world(lat, lon)
	if world_result.size() > 0:
		return world_result
	
	return {}

func _find_in_china(lat: float, lon: float) -> Dictionary:
	var features = _china_borders_data.get("features", [])
	for feature in features:
		var props = feature.get("properties", {})
		var geom = feature.get("geometry", {})
		var geom_type = geom.get("type", "")
		var coords = geom.get("coordinates", [])
		
		if _is_point_in_geometry(lat, lon, geom_type, coords):
			var name = props.get("name", "未知省份")
			return {
				"name": name,
				"cn_name": name,  # 中国省份数据本身就是中文
				"type": "中国省份",
				"feature": feature  # 保存特征用于高亮
			}
	return {}

func _find_in_world(lat: float, lon: float) -> Dictionary:
	var features = _world_borders_data.get("features", [])
	
	for feature in features:
		var props = feature.get("properties", {})
		var geom = feature.get("geometry", {})
		var geom_type = geom.get("type", "")
		var coords = geom.get("coordinates", [])
		
		if _is_point_in_geometry(lat, lon, geom_type, coords):
			# 尝试多个可能的名称字段
			var name = props.get("NAME", "")
			if name.is_empty():
				name = props.get("ADMIN", "")
			if name.is_empty():
				name = props.get("SOVEREIGNT", "")
			if name.is_empty():
				name = props.get("NAME_LONG", "")
			if name.is_empty():
				name = "未知国家"
			
			# 获取中文名称
			var cn_name = _country_name_cn.get(name, name)
			
			return {
				"name": name,
				"cn_name": cn_name,
				"type": "国家",
				"feature": feature  # 保存特征用于高亮
			}
	return {}

func _is_point_in_geometry(lat: float, lon: float, geom_type: String, coords: Array) -> bool:
	match geom_type:
		"Polygon":
			return _is_point_in_polygon(lat, lon, coords[0] if coords.size() > 0 else [])
		"MultiPolygon":
			for polygon in coords:
				if polygon.size() > 0 and polygon[0].size() > 0:
					if _is_point_in_polygon(lat, lon, polygon[0]):
						return true
	return false

func _is_point_in_polygon(lat: float, lon: float, polygon: Array) -> bool:
	if polygon.size() < 3:
		return false
	
	# 先检查边界框（快速排除）
	if not _is_in_bounding_box(lat, lon, polygon):
		return false
	
	# 射线法判断点是否在多边形内
	var inside = false
	var j = polygon.size() - 1
	
	for i in range(polygon.size()):
		var lon_i = polygon[i][0]  # GeoJSON 格式: [lon, lat]
		var lat_i = polygon[i][1]
		var lon_j = polygon[j][0]
		var lat_j = polygon[j][1]
		
		# 处理跨越日期变更线的情况
		if abs(lon_i - lon_j) > 180:
			if lon_i > 0:
				lon_i -= 360
			else:
				lon_i += 360
		
		# 射线法核心算法
		if ((lat_i > lat) != (lat_j > lat)):
			var intersect_lon = lon_i + (lat - lat_i) * (lon_j - lon_i) / (lat_j - lat_i)
			if lon < intersect_lon:
				inside = not inside
		j = i
	
	return inside

func _is_in_bounding_box(lat: float, lon: float, polygon: Array) -> bool:
	"""快速边界框检查，排除明显不在多边形内的点"""
	var min_lat = 90.0
	var max_lat = -90.0
	var min_lon = 180.0
	var max_lon = -180.0
	
	for point in polygon:
		var p_lon = point[0]
		var p_lat = point[1]
		
		min_lat = min(min_lat, p_lat)
		max_lat = max(max_lat, p_lat)
		min_lon = min(min_lon, p_lon)
		max_lon = max(max_lon, p_lon)
	
	# 处理跨越日期变更线的边界框
	if max_lon - min_lon > 180:
		# 多边形跨越日期变更线，重新计算
		min_lon = 180.0
		max_lon = -180.0
		for point in polygon:
			var p_lon = point[0]
			if p_lon < 0:
				p_lon += 360
			min_lon = min(min_lon, p_lon)
			max_lon = max(max_lon, p_lon)
		
		if lon < 0:
			lon += 360
	
	return lat >= min_lat and lat <= max_lat and lon >= min_lon and lon <= max_lon

# ==================== 高亮功能 ====================

func highlight_region(region_name: String, region_type: String):
	"""高亮显示指定区域"""
	clear_highlight()
	
	# 根据区域类型找到对应的 feature
	var feature: Dictionary = {}
	if region_type == "中国省份":
		feature = _find_feature_by_name(_china_borders_data, region_name, "name")
	else:
		# 国家：尝试多种名称匹配
		feature = _find_feature_by_name(_world_borders_data, region_name, "NAME")
		if feature.is_empty():
			feature = _find_feature_by_name(_world_borders_data, region_name, "ADMIN")
		if feature.is_empty():
			feature = _find_feature_by_name(_world_borders_data, region_name, "SOVEREIGNT")
	
	if feature.is_empty():
		return
	
	# 创建高亮网格
	_create_highlight_mesh(feature)

func _find_feature_by_name(data: Dictionary, name: String, key: String) -> Dictionary:
	"""根据名称查找 feature"""
	var features = data.get("features", [])
	for feature in features:
		var props = feature.get("properties", {})
		if props.get(key, "") == name:
			return feature
	return {}

func _create_highlight_mesh(feature: Dictionary):
	"""为高亮区域创建网格（只保留加粗边界线）"""
	var geom = feature.get("geometry", {})
	var geom_type = geom.get("type", "")
	var coords = geom.get("coordinates", [])
	
	if coords.is_empty():
		return
	
	# 创建高亮材质 - 金黄色加粗边界
	var line_material = StandardMaterial3D.new()
	line_material.albedo_color = Color(1, 0.9, 0.1, 1.0)
	line_material.emission_enabled = true
	line_material.emission = Color(1, 0.95, 0.2)
	line_material.emission_energy = 1.5
	line_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	line_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	
	# 创建 MeshInstance3D
	_highlight_mesh = MeshInstance3D.new()
	_highlight_mesh.name = "HighlightMesh"
	_highlight_mesh.material_override = line_material
	
	# 根据几何类型绘制
	var mesh = ImmediateMesh.new()
	_highlight_mesh.mesh = mesh
	
	match geom_type:
		"Polygon":
			_draw_thick_border(coords, mesh)
		"MultiPolygon":
			_draw_thick_multipolygon(coords, mesh)
	
	# 添加到地球
	if _earth:
		_earth.add_child(_highlight_mesh)

func _draw_thick_border(rings: Array, mesh: ImmediateMesh):
	"""绘制加粗边界线（8层金黄色）"""
	if rings.is_empty():
		return
	
	var outer_ring: Array = rings[0]
	if outer_ring.size() < 2:
		return
	
	var layers = 8  # 8层边界线
	
	for layer in range(layers):
		var r_outer = 1.035 - layer * 0.002
		var r_inner = r_outer - 0.0018
		
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		
		for i in range(outer_ring.size() + 1):
			var idx = i % outer_ring.size()
			var point = outer_ring[idx]
			var lon = point[0]
			var lat = point[1]
			
			var pos_outer = _lat_lon_to_vector3(lat, lon, r_outer)
			var pos_inner = _lat_lon_to_vector3(lat, lon, r_inner)
			
			mesh.surface_add_vertex(pos_outer)
			mesh.surface_add_vertex(pos_inner)
		
		mesh.surface_end()

func _draw_thick_multipolygon(polygons: Array, mesh: ImmediateMesh):
	"""绘制多个多边形的加粗边界"""
	for polygon in polygons:
		if polygon.size() > 0:
			_draw_thick_border(polygon, mesh)

func _lat_lon_to_vector3(lat: float, lon: float, height_offset: float = 1.02) -> Vector3:
	"""经纬度转3D坐标（与 BorderRenderer 相同）"""
	var phi = deg_to_rad(90.0 - lat)
	var theta = deg_to_rad(lon + 180.0)
	var r = height_offset
	
	var x = -r * sin(phi) * cos(theta)
	var z = r * sin(phi) * sin(theta)
	var y = r * cos(phi)
	
	return Vector3(x, y, z)

func clear_highlight():
	"""清除高亮"""
	if _highlight_mesh:
		_highlight_mesh.queue_free()
		_highlight_mesh = null
