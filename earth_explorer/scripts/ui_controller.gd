class_name UIController
extends CanvasLayer

## UI控制器 - 管理HUD、提示信息、夜间模式

@onready var mode_button = $TopBar/ModeButton
@onready var tip_label = $TopBar/TipLabel
@onready var info_label = $TopBar/InfoLabel
@onready var night_overlay = $NightOverlay

var is_night_mode := false

func _ready():
	print("UIController: _ready")
	mode_button.pressed.connect(_on_mode_button_pressed)
	night_overlay.visible = false
	info_label.text = ""
	_show_tip("单指旋转 | 双指缩放 | 双击复位")

func _show_tip(text: String):
	tip_label.text = text
	tip_label.visible = true
	
	get_tree().create_timer(3.0).timeout.connect(func(): tip_label.visible = false)

func show_region_info(name: String, region_type: String):
	if region_type.is_empty():
		info_label.text = name
	else:
		info_label.text = name + " (" + region_type + ")"
	info_label.visible = true

func toggle_night_mode():
	is_night_mode = not is_night_mode
	night_overlay.visible = is_night_mode
	
	get_tree().call_group("borders", "set_night_mode", is_night_mode)
	
	var earth = get_tree().get_first_node_in_group("earth")
	if earth and earth.has_method("set_night_mode"):
		earth.set_night_mode(is_night_mode)
	
	_show_tip("夜间模式: " + ("开启" if is_night_mode else "关闭"))

func show_focus_tip():
	_show_tip("已聚焦中国")

func _on_mode_button_pressed():
	toggle_night_mode()
