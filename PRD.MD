这是一份完整的 **Godot 4.x 3D地球APP产品需求文档（PRD）**，包含所有技术实现细节、可下载资源链接及验收标准。

---

# 🌍 Godot 3D地球浏览器 PRD v1.0

**文档版本**: 1.0  
**引擎版本**: Godot 4.2+ (Mobile渲染器)  
**目标平台**: Android (API 26+)  
**文档日期**: 2024-03-08  

---

## 1. 项目概述

### 1.1 产品定位
一款轻量级（<30MB）的3D地球浏览应用，专注于**地理边界可视化**，支持全球国界线与中国省级边界的叠加显示，适合教育、测绘参考及地理爱好者使用。

### 1.2 核心卖点
- **零Unity依赖**: 使用Godot引擎，安装包仅60MB vs Unity的5GB+
- **矢量边界线**: 真实的国界线与省界线（非贴图），支持无极缩放
- **中国精准**: 使用官方审图号数据源，包含南海九段线
- **离线使用**: 内置GeoJSON数据，无需联网加载地图

### 1.3 技术约束
- **引擎**: Godot 4.2+ Standard (非.NET版)
- **渲染器**: Mobile (Forward+备选)
- **语言**: GDScript
- **包体**: <30MB (不含高清贴图) / <100MB (含4K贴图)

---

## 2. 功能需求 (Functional Requirements)

### 2.1 核心功能 (P0 - 必须实现)

| 功能ID | 功能描述 | 验收标准 |
|--------|---------|---------|
| F-001 | **3D地球渲染** | 球体表面光滑，无棱角，支持256x256细分 |
| F-002 | **全球国界线** | 显示195个主权国家边界线，颜色#00FF88(绿)，线宽1px |
| F-003 | **中国省界线** | 显示34个省级行政区(23省+5自治区+4直辖市+2特区)，颜色#FF3333(红)，线宽2px |
| F-004 | **触控旋转** | 单指拖动360°旋转，惯性滚动，阻尼系数0.95 |
| F-005 | **双指缩放** | 缩放范围1.8-4.0单位，平滑插值，支持Android双指手势 |
| F-006 | **自动旋转** | 闲置5秒后自动缓慢旋转(0.1°/s)，触摸时暂停 |

### 2.2 增强功能 (P1 - 建议实现)

| 功能ID | 功能描述 | 技术方案 |
|--------|---------|---------|
| F-007 | **地球纹理** | NASA Blue Marble 2K/4K贴图作为底色 |
| F-008 | **夜间模式** | 边界线发光(emissive)，地球变暗 |
| F-009 | **焦点切换** | 双击中国区域自动旋转至中国视角(经度110°E对准相机) |
| F-010 | **性能模式** | 根据帧率动态调整边界线LOD(距离远时简化线条) |

### 2.3 未来规划 (P2)
- 点击省份高亮并显示名称标签
- 手势切换卫星图/政治图模式
- 添加大气层光晕效果

---

## 3. 技术架构

### 3.1 场景节点树 (Scene Tree)

```
Main (Node3D)
├── Environment (WorldEnvironment)
│   └── 背景色: #000000 (深空黑)
├── Sun (DirectionalLight3D)
│   ├── Position: (10, 10, 10)
│   ├── Shadow: Enabled (PCSS)
│   └── Energy: 1.5
├── EarthGroup (Node3D)
│   ├── Earth (MeshInstance3D)
│   │   ├── Mesh: SphereMesh (Radius:1, Segments:128)
│   │   ├── Material: earth_material.tres
│   │   └── Script: earth_controller.gd
│   ├── WorldBorders (Node3D)
│   │   ├── Script: border_renderer.gd
│   │   └── 参数: color=#00ff88, height=1.02, file=world.geojson
│   └── ChinaBorders (Node3D)
│       ├── Script: border_renderer.gd  
│       └── 参数: color=#ff3333, height=1.03, file=china.geojson
└── CameraRig (Node3D)
    ├── CameraPivot (Node3D)
    │   └── Camera3D
    │       ├── Position: (0, 0, 3)
    │       └── Script: camera_controller.gd
    └── UI (CanvasLayer)
        └── TouchOverlay (Control)
```

### 3.2 核心类设计

#### 3.2.1 EarthController (`earth_controller.gd`)
**职责**: 处理地球自转、触摸交互、惯性物理

**关键属性**:
```gdscript
@export var rotation_speed := 0.005          # 旋转灵敏度
@export var inertia_damping := 0.95          # 惯性阻尼
@export var auto_rotate_delay := 5.0         # 自动旋转延迟(秒)
@export var auto_rotate_speed := 0.1         # 自转速度(度/秒)
```

**状态机**:
- `IDLE`: 自动旋转状态
- `DRAGGING`: 用户拖动中
- `INERTIA`: 惯性滑动中

#### 3.2.2 BorderRenderer (`border_renderer.gd`)
**职责**: 解析GeoJSON并在球面绘制3D线条

**技术实现**:
- 使用 `ImmediateMesh` 实时生成线条几何体
- 坐标转换: WGS84(经纬度) → ECEF(地心地固坐标系) → 本地坐标
- 高度偏移: 国界线+0.02, 省界线+0.03 (避免z-fighting)

**性能优化**:
```gdscript
# 距离 LOD 控制
if camera_distance > 3.0:
    draw_simplified_borders(0.5)  # 简化50%顶点
else:
    draw_full_borders()
```

#### 3.2.3 CameraController (`camera_controller.gd`)
**职责**: 相机距离管理、双指缩放、视角限制

**约束参数**:
```gdscript
@export var min_distance := 1.8    # 最近: 看中国全貌
@export var max_distance := 4.0    # 最远: 看全球
@export var zoom_smooth := 0.1     # 平滑系数(0-1)
```

---

## 4. 数据资源规范

### 4.1 地理数据源

| 数据名称 | 来源 | 格式 | 精度 | 下载地址 | 文件大小 |
|---------|------|------|------|---------|---------|
| **世界国界线** | Natural Earth | GeoJSON | 1:110m (简化) | [GitHub](https://raw.githubusercontent.com/nvkelso/natural-earth-vector/master/geojson/ne_110m_admin_0_countries.geojson) | ~200KB |
| **中国省界线** | 阿里云 DataV | GeoJSON | 1:100万 | [在线API](https://geo.datav.aliyun.com/areas_v3/bound/100000_full.json) | ~800KB |
| **地球夜光图** | NASA | JPG | 2K/4K | [下载页](https://www.h-schmidt.net/map/) | 2-8MB |
| **地球地形法线** | NASA SRTM | PNG | 1K | [Gumroad](https://gumroad.com/l/earthdisp) | 免费 |

### 4.2 数据处理流程

**步骤1: 下载原始数据**
```bash
# 世界边界(使用curl或手动下载)
curl -o res://data/world_borders.geojson \
  "https://raw.githubusercontent.com/nvkelso/natural-earth-vector/master/geojson/ne_110m_admin_0_countries.geojson"

# 中国边界(浏览器打开另存为)
# https://geo.datav.aliyun.com/areas_v3/bound/100000_full.json
```

**步骤2: 数据验证**
使用 [GeoJSONLint](https://geojsonlint.com/) 验证文件格式正确性，确保包含:
- `type: "FeatureCollection"`
- `features[].geometry.type` 为 Polygon/MultiPolygon
- 中国数据必须包含 `geometry.coordinates` 中的南海诸岛

**步骤3: 简化优化** (可选)
使用 [mapshaper](https://mapshaper.org/) 简化复杂边界，减少顶点数50%，提升渲染性能。

### 4.3 坐标系统转换

**WGS84 → Godot坐标**:
```gdscript
func lat_lon_to_vector3(lat: float, lon: float, radius: float = 1.0) -> Vector3:
    var phi = deg_to_rad(90 - lat)      # 极角(从北极算)
    var theta = deg_to_rad(lon + 180)   # 方位角
    
    var x = -radius * sin(phi) * cos(theta)
    var z = radius * sin(phi) * sin(theta)  # Godot中Z轴为前方
    var y = radius * cos(phi)
    
    return Vector3(x, y, z)
```

**注意**: Godot使用Y-Up坐标系，需确保：
- 纬度90°(北极) → Vector3(0, 1, 0)
- 纬度0°(赤道) → Vector3(x, 0, z)
- 经度0°(本初子午线) → 正确处理正负

---

## 5. 视觉与交互设计

### 5.1 配色方案

| 元素 | 颜色值 | 说明 |
|------|--------|------|
| 背景 | #000011 | 深空黑，减少眼部疲劳 |
| 海洋 | #1a3d7c | 深蓝，非纯黑以区分边界 |
| 陆地 | #2d5a27 | 暗绿(如使用纹理则忽略) |
| 国界线 | #00ff88 | 荧光绿，RGB(0,255,136) |
| 省界线 | #ff3333 | 警示红，RGB(255,51,51) |
| 发光效果 | 同色+emission | 夜间模式下energy=2.0 |

### 5.2 交互手势映射

| 手势 | 动作 | 响应 |
|------|------|------|
| 单指拖动 | 旋转地球 | 实时跟随，释放后惯性滑动 |
| 双指捏合 | 缩放 | 相机推近/拉远，平滑阻尼 |
| 双击 | 复位视角 | 相机平滑回到(0,0,3)，地球旋转归零 |
| 长按(>1s) | 显示坐标 | 屏幕角落显示当前中心点经纬度 |

### 5.3 性能指标

| 场景 | 目标帧率 | 顶点预算 | 说明 |
|------|---------|---------|------|
| 全球视图 | 60 FPS | <50,000 | 显示简化边界 |
| 中国视图 | 60 FPS | <100,000 | 显示完整省界 |
| 缩放过渡 | 45+ FPS | - | 允许短暂掉帧 |

---

## 6. 代码实现详单

### 6.1 地球控制器 (`scripts/earth_controller.gd`)

```gdscript
class_name EarthController
extends MeshInstance3D

@export_group("Rotation Settings")
@export var rotation_speed := 0.005
@export var inertia_damping := 0.95
@export var auto_rotate_delay := 5.0
@export var auto_rotate_speed := 0.1

var _velocity := Vector2.ZERO
var _last_touch_pos := Vector2.ZERO
var _idle_time := 0.0
var _is_dragging := false

func _input(event: InputEvent) -> void:
    if event is InputEventScreenDrag:
        _handle_drag(event.relative)
        _idle_time = 0.0
        _is_dragging = true
    elif event is InputEventScreenTouch:
        if not event.pressed:
            _is_dragging = false
            
    # 双击检测
    if event is InputEventScreenTouch and event.pressed:
        if event.double_tap:
            _reset_view()

func _handle_drag(relative: Vector2) -> void:
    # 水平拖动 -> 绕Y轴旋转(经度)
    rotate_y(-relative.x * rotation_speed)
    # 垂直拖动 -> 绕X轴旋转(纬度)，限制极地区域
    rotate_x(relative.y * rotation_speed)
    
    _velocity = relative * rotation_speed

func _process(delta: float) -> void:
    if _is_dragging:
        return
        
    # 惯性处理
    if _velocity.length() > 0.001:
        rotate_y(-_velocity.x)
        rotate_x(_velocity.y)
        _velocity *= inertia_damping
        _idle_time = 0.0
    else:
        # 自动旋转逻辑
        _idle_time += delta
        if _idle_time > auto_rotate_delay:
            rotate_y(auto_rotate_speed * delta)

func _reset_view() -> void:
    # 平滑回到初始旋转
    var tween = create_tween()
    tween.tween_property(self, "rotation", Vector3.ZERO, 0.5)
```

### 6.2 边界渲染器 (`scripts/border_renderer.gd`)

```gdscript
class_name BorderRenderer
extends Node3D

@export_group("Data")
@export_file("*.geojson") var geojson_path: String
@export var line_color: Color = Color.GREEN
@export var line_height: float = 1.02  # 相对地球半径的偏移
@export var use_lod: bool = true

@export_group("LOD")
@export var lod_distance_near := 2.5
@export var lod_simplify_threshold := 0.01

var _camera: Camera3D
var _mesh_instance: MeshInstance3D

func _ready() -> void:
    _camera = get_viewport().get_camera_3d()
    if not geojson_path.is_empty():
        _load_borders()

func _load_borders() -> void:
    var file := FileAccess.open(geojson_path, FileAccess.READ)
    if file == null:
        push_error("无法加载边界文件: ", geojson_path)
        return
        
    var json := JSON.new()
    var error := json.parse(file.get_as_text())
    if error != OK:
        push_error("JSON解析失败")
        return
        
    var data: Dictionary = json.get_data()
    _draw_borders(data)

func _draw_borders(data: Dictionary) -> void:
    var mesh := ImmediateMesh.new()
    var material := StandardMaterial3D.new()
    material.albedo_color = line_color
    material.emission_enabled = true
    material.emission = line_color
    material.emission_energy = 0.8
    material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    
    mesh.surface_begin(Mesh.PRIMITIVE_LINES, material)
    
    var features: Array = data.get("features", [])
    print("正在绘制 ", features.size(), " 个地理特征")
    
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
    
    mesh.surface_end()
    
    _mesh_instance = MeshInstance3D.new()
    _mesh_instance.mesh = mesh
    add_child(_mesh_instance)

func _draw_polygon(rings: Array, mesh: ImmediateMesh) -> void:
    if rings.is_empty():
        return
    # 只绘制外环(忽略内部孔洞如湖泊)
    var outer_ring: Array = rings[0]
    _draw_linestring(outer_ring, mesh)

func _draw_linestring(points: Array, mesh: ImmediateMesh) -> void:
    if points.size() < 2:
        return
        
    # LOD简化: 如果距离远，跳过部分点
    var step := 1
    if use_lod and _camera:
        var dist := _camera.global_position.distance_to(global_position)
        if dist > lod_distance_near:
            step = 2  # 每隔一个点绘制
    
    for i in range(0, points.size() - 1, step):
        var p1 = _lat_lon_to_vector3(points[i][1], points[i][0])
        var p2 = _lat_lon_to_vector3(points[i+1][1], points[i+1][0])
        mesh.surface_add_vertex(p1)
        mesh.surface_add_vertex(p2)

func _lat_lon_to_vector3(lat: float, lon: float) -> Vector3:
    var phi := deg_to_rad(90.0 - lat)
    var theta := deg_to_rad(lon + 180.0)
    var r := line_height
    
    return Vector3(
        -r * sin(phi) * cos(theta),
        r * cos(phi),
        r * sin(phi) * sin(theta)
    )
```

### 6.3 相机控制器 (`scripts/camera_controller.gd`)

```gdscript
class_name CameraController
extends Node3D

@export var min_distance := 1.8
@export var max_distance := 4.0
@export var zoom_speed := 0.1
@export var smoothness := 0.1

var _target_distance := 3.0
var _current_distance := 3.0
var _camera: Camera3D

func _ready() -> void:
    _camera = $Camera3D
    _update_position()

func _input(event: InputEvent) -> void:
    # 双指缩放检测
    if event is InputEventMagnifyGesture:
        var factor := event.factor
        _target_distance /= factor  # 放大手势=靠近(距离减小)
        _target_distance = clamp(_target_distance, min_distance, max_distance)
    
    # 鼠标滚轮(编辑器测试)
    if event is InputEventMouseButton:
        if event.button_index == MOUSE_BUTTON_WHEEL_UP:
            _target_distance -= 0.2
        elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
            _target_distance += 0.2
        _target_distance = clamp(_target_distance, min_distance, max_distance)

func _process(delta: float) -> void:
    _current_distance = lerp(_current_distance, _target_distance, smoothness)
    _update_position()

func _update_position() -> void:
    if _camera:
        _camera.position = Vector3(0, 0, _current_distance)
        _camera.look_at(Vector3.ZERO, Vector3.UP)
```

---

## 7. 开发里程碑 (2周计划)

| 阶段 | 时间 | 任务 | 产出物 |
|------|------|------|--------|
| **Day 1-2** | 环境搭建 | 安装Godot，创建项目，配置Git，下载数据 | 可运行的空场景 |
| **Day 3-4** | 核心渲染 | 实现地球球体、基础材质、光照 | 蓝色地球可旋转 |
| **Day 5-7** | 边界系统 | 实现GeoJSON解析、坐标转换、线条绘制 | 绿色国界线显示 |
| **Day 8-9** | 中国数据 | 集成省界数据，优化LOD，颜色区分 | 红绿双线地球 |
| **Day 10-11** | 交互优化 | 完善手势、惯性、缩放限制、自动旋转 | 流畅的触控体验 |
| **Day 12-13** | 性能调优 | 数据简化、遮挡剔除、纹理压缩 | 60FPS稳定 |
| **Day 14** | 打包发布 | 导出APK，签名，测试机验证 | 发布就绪的APK |

---

## 8. 测试验收清单

### 8.1 功能测试

- [ ] **地球旋转**: 单指拖动360°无卡顿，释放后有惯性
- [ ] **缩放范围**: 无法缩放到地球内部(<1.8)，无法无限远离(>4.0)
- [ ] **边界可见**: 国界线(绿)和省界线(红)清晰可见，不重叠
- [ ] **中国完整**: 包含台湾、香港、澳门、南海九段线
- [ ] **自动旋转**: 停止触摸5秒后自动缓慢旋转

### 8.2 兼容性测试

| 设备 | 系统 | 要求 |
|------|------|------|
| 小米10 | Android 12 | 60FPS，内存<150MB |
| 华为P40 | Android 10 | 60FPS，手势识别正常 |
| Samsung A51 | Android 11 | 45+FPS，无闪退 |

### 8.3 数据准确性验证

- [ ] 北京-天津边界线显示正确
- [ ] 台湾岛轮廓与大陆线条颜色一致(红色)
- [ ] 南海断续线(九段线)存在且为红色
- [ ] 国界在藏南、阿克赛钦区域显示符合中国官方地图

---

## 9. 发布配置

### 9.1 导出模板设置

**Project → Export → Android**:

```ini
Package:
  Unique Name: "com.yourcompany.earthexplorer"
  Name: "Earth Explorer 3D"
  
Graphics:
  OpenGL ES 3.0: true
  Vulkan: false (为兼容旧设备，可选)
  
Screen:
  Orientation: Portrait
  Resizable: false
  
Permissions:
  Internet: false (完全离线应用)
  Vibrate: false
```

### 9.2 优化设置

**Project → Project Settings → Rendering → Textures**:
- Canvas Textures: Use Pixel Snap (减少线条模糊)
- Default Texture Filter: Nearest (锐利边界)

**Project → Project Settings → Memory**:
- Multi Threaded: Enabled (多核渲染)

### 9.3 包体优化

1. **剔除未使用资源**: 项目设置中勾选 `Exclude Unused Resources`
2. **纹理压缩**: 导入设置中，地球贴图使用 `VRAM Compressed` (ETC2/ASTC)
3. **代码混淆**: 导出时勾选 `Export With Debug` 关闭

---

## 10. 风险与对策

| 风险 | 概率 | 影响 | 对策 |
|------|------|------|------|
| GeoJSON解析卡顿(>1000条线) | 中 | 启动慢 | 使用 `_ready()` 异步加载，显示加载进度条 |
| 省界线与国界线重叠闪烁 | 高 | 视觉差 | 省界线高度+0.03，国界线+0.02，开启深度测试 |
| 低端机帧率不足 | 中 | 卡顿 | 检测FPS，自动降低地球细分度(128→64) |
| 数据审图号合规 | 低 | 法律风险 | 使用阿里云DataV(审图号GS(2024)XXXX)和Natural Earth |

---

## 附录A: 快速启动资源包

**一键下载链接**:
1. **世界边界**: https://raw.githubusercontent.com/nvkelso/natural-earth-vector/master/geojson/ne_110m_admin_0_countries.geojson
2. **中国边界**: https://geo.datav.aliyun.com/areas_v3/bound/100000_full.json
3. **Godot 4.2**: https://godotengine.org/download

**文件存放结构**:
```
res://
├── data/
│   ├── world_borders.geojson  (200KB)
│   └── china_provinces.geojson (800KB)
├── scripts/
│   ├── earth_controller.gd
│   ├── border_renderer.gd
│   └── camera_controller.gd
└── main.tscn
```

---

**文档结束**
