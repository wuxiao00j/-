extends Node

const DATA_FILE = "user://progress_data.json"

var phases = {
	"phase_1": {"title": "环境搭建", "desc": "安装 Godot，创建项目，配置 Git，下载数据", "completed": false},
	"phase_2": {"title": "核心渲染", "desc": "实现地球球体、基础材质、光照", "completed": false},
	"phase_3": {"title": "边界系统", "desc": "实现 GeoJSON 解析、坐标转换、线条绘制", "completed": false},
	"phase_4": {"title": "中国数据", "desc": "集成省界数据，优化 LOD，颜色区分", "completed": false},
	"phase_5": {"title": "交互优化", "desc": "完善手势、惯性、缩放限制、自动旋转", "completed": false},
	"phase_6": {"title": "性能调优", "desc": "数据简化、遮挡剔除、纹理压缩", "completed": false},
	"phase_7": {"title": "打包发布", "desc": "导出 APK，签名，测试机验证", "completed": false}
}

signal data_changed

func _ready():
	load_data()

func load_data():
	if FileAccess.file_exists(DATA_FILE):
		var file = FileAccess.open(DATA_FILE, FileAccess.READ)
		if file:
			var json_string = file.get_as_text()
			file.close()
			
			var json = JSON.new()
			var error = json.parse(json_string)
			if error == OK:
				var data = json.get_data()
				for key in data:
					if key in phases:
						phases[key]["completed"] = data[key].get("completed", false)
						# 确保 checkbox 被正确更新
						data_changed.emit()

func save_data():
	var data = {}
	for key in phases:
		data[key] = {"completed": phases[key]["completed"]}
	
	var json_string = JSON.stringify(data, "\t")
	var file = FileAccess.open(DATA_FILE, FileAccess.WRITE)
	if file:
		file.store_string(json_string)
		file.close()

func set_phase_completed(phase_id: String, completed: bool):
	if phase_id in phases:
		phases[phase_id]["completed"] = completed
		save_data()
		data_changed.emit()

func get_completed_count() -> int:
	var count = 0
	for key in phases:
		if phases[key]["completed"]:
			count += 1
	return count

func get_progress() -> float:
	return (float(get_completed_count()) / float(phases.size())) * 100.0
