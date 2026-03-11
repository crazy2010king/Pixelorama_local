# 可停靠容器插件开发指南

## 概述
可停靠容器（Dockable Container）是 Pixelorama 内置的强大 UI 组件，允许开发者创建可以自由拖拽、停靠、拆分和组合的面板，极大提升了插件的灵活性和用户体验。

## 示例功能
本示例展示了可停靠容器的核心功能：
- ✅ 动态添加和移除停靠面板
- ✅ 面板之间的自由拖拽和停靠
- ✅ 面板的重命名和状态管理
- ✅ 布局的保存和加载
- ✅ 面板的显示/隐藏控制

## 原理说明
可停靠容器基于 Godot Engine 的 Control 系统开发，核心架构包含：
1. **DockableContainer 主容器**：负责管理所有停靠面板的布局和交互
2. **停靠面板**：每个面板都是独立的 Control 节点，可以包含任意 UI 元素
3. **拖拽系统**：处理面板的拖拽、停靠和拆分逻辑
4. **布局序列化**：支持将当前布局保存为资源文件，下次加载时恢复

## 使用方法

### 1. 基本使用步骤
```gdscript
# 1. 获取 DockableContainer 引用
@onready var container := $DockableContainer as DockableContainer

# 2. 创建自定义面板
var my_panel = ColorRect.new()
my_panel.color = Color(1, 0, 0)

# 3. 添加到容器中
container.add_child(my_panel, true)

# 4. 设置为当前激活标签
container.set_control_as_current_tab(my_panel)
```

### 2. 核心API说明

#### 添加面板
```gdscript
add_child(control: Control, make_tab: bool = false)
```
- `control`：要添加的 UI 控件
- `make_tab`：是否作为新标签添加，为 false 时会创建新的停靠区域

#### 保存布局
```gdscript
var layout = container.layout
ResourceSaver.save(layout, "user://my_layout.tres")
```

#### 加载布局
```gdscript
var layout = load("user://my_layout.tres")
container.set_layout(layout.clone())
```

#### 控制面板显示/隐藏
```gdscript
container.set_control_hidden(control, true)  # 隐藏面板
container.set_control_hidden(control, false) # 显示面板
```

## 示例代码解析

### TestScene.gd 核心逻辑
1. **初始化阶段**：在 `_ready()` 函数中，为每个现有面板创建复选框，用于控制显示/隐藏状态
2. **添加面板**：`_on_add_pressed()` 函数克隆预设控件，设置随机颜色，添加到容器中
3. **保存布局**：`_on_save_pressed()` 将当前布局保存到用户目录
4. **加载布局**：`_on_load_pressed()` 从保存的文件恢复布局
5. **面板操作**：支持重命名和移除面板功能

## 运行效果
运行示例后你将看到：
- 顶部工具栏包含"Add"、"Save Layout"、"Load Layout"按钮
- 下方是可停靠容器区域，包含多个彩色面板
- 每个面板右上角有重命名和删除按钮
- 你可以拖拽面板标题栏进行停靠、拆分、合并操作
- 可以通过复选框控制各个面板的显示和隐藏

## 实际应用场景
可停靠容器非常适合开发以下类型的插件：
- 🎨 资源管理器面板
- 🎬 动画时间轴面板
- 📊 属性编辑器面板
- 🔧 工具集合面板
- 📝 日志和控制台面板

## 常见问题

### Q: 如何自定义面板标题？
A: 系统会自动使用 Control 节点的 `name` 属性作为面板标题，修改节点名称即可改变标题。

### Q: 可以嵌套使用 DockableContainer 吗？
A: 不建议嵌套使用，可能会导致拖拽逻辑混乱。

### Q: 面板最小尺寸如何设置？
A: 通过设置 Control 节点的 `rect_min_size` 属性来控制面板的最小尺寸。

## 扩展阅读
- [Dockable Container 官方仓库](https://github.com/Orama-Interactive/DockableContainer)
- [Godot Control 系统文档](https://docs.godotengine.org/en/stable/classes/class_control.html)
