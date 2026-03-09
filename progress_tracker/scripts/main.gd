extends Control

@onready var progress_bar = $VBox/ProgressSection/ProgressBar
@onready var percent_label = $VBox/ProgressSection/PercentLabel
@onready var phases_grid = $VBox/ScrollContainer/PhasesGrid

var phase_checkboxes = {}

func _ready():
	# 连接数据变化信号
	ProgressData.data_changed.connect(_on_data_changed)
	
	# 创建阶段列表
	_create_phase_items()
	
	# 更新进度显示
	_update_progress()

func _create_phase_items():
	# 清空现有项目
	for child in phases_grid.get_children():
		child.queue_free()
	
	# 创建每个阶段的项目
	for i in range(1, 8):
		var phase_id = "phase_" + str(i)
		var phase_data = ProgressData.phases[phase_id]
		
		var item = _create_phase_item(phase_id, str(i), phase_data["title"], phase_data["desc"])
		phases_grid.add_child(item)
		
		# 记录 checkbox 引用
		phase_checkboxes[phase_id] = item.get_node("CheckBox")

func _create_phase_item(phase_id: String, num: String, title: String, desc: String) -> Control:
	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(0, 80)
	
	var hbox = HBoxContainer.new()
	panel.add_child(hbox)
	
	var checkbox = CheckBox.new()
	checkbox.name = "CheckBox"
	checkbox.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	checkbox.toggled.connect(_on_checkbox_toggled.bind(phase_id))
	
	# 设置初始状态
	checkbox.button_pressed = ProgressData.phases[phase_id]["completed"]
	hbox.add_child(checkbox)
	
	var vbox = VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	var title_label = Label.new()
	title_label.text = num + ". " + title
	title_label.add_theme_font_size_override("font_size", 18)
	vbox.add_child(title_label)
	
	var desc_label = Label.new()
	desc_label.text = desc
	desc_label.add_theme_font_size_override("font_size", 12)
	desc_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7, 1))
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	vbox.add_child(desc_label)
	
	hbox.add_child(vbox)
	
	return panel

func _on_checkbox_toggled(button_pressed: bool, phase_id: String):
	ProgressData.set_phase_completed(phase_id, button_pressed)

func _on_data_changed():
	# 同步所有 checkbox 状态
	for phase_id in phase_checkboxes:
		var checkbox = phase_checkboxes[phase_id]
		if checkbox:
			checkbox.button_pressed = ProgressData.phases[phase_id]["completed"]
	
	_update_progress()

func _update_progress():
	var progress = ProgressData.get_progress()
	progress_bar.value = progress
	percent_label.text = str(int(progress)) + "%"
