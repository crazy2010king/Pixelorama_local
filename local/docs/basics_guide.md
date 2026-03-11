# Pixelorama 基础功能开发指南

## 概述
本指南介绍 Pixelorama 基础 API 的使用方法，帮助开发者快速掌握二次开发的基本技能。Pixelorama 基于 Godot Engine 开发，所有 Godot 的 API 都可以直接使用，同时 Pixelorama 提供了额外的专用 API 来操作画布、项目和工具。

## 核心概念

### 项目结构
Pixelorama 项目主要包含以下核心节点：
- `/root/Main` - 主窗口节点
- `/root/Canvas` - 画布节点，负责所有绘制操作
- `/root/Timeline` - 时间轴节点，管理动画帧
- `/root/Palette` - 调色板管理
- `/root/ToolManager` - 工具管理

### 基本数据结构
- **Cel**：帧单元，包含一个图层的一个帧的图像数据
- **Layer**：图层，包含多个 Cel
- **Frame**：帧，包含多个图层的 Cel
- **Animation**：动画，包含多个帧

## 基础 API 使用示例

### 1. 获取画布引用
```gdscript
# 获取画布节点
var canvas = get_node_or_null("/root/Canvas")
if not canvas:
    print("无法找到画布节点")
    return
```

### 2. 创建新项目
```gdscript
# 创建一个 32x32 像素的新项目
canvas.new_project(32, 32)
```

### 3. 绘制像素
```gdscript
# 在位置 (10, 10) 绘制红色像素
canvas.set_pixel(Vector2(10, 10), Color(1, 0, 0))

# 获取位置 (10, 10) 的像素颜色
var color = canvas.get_pixel(Vector2(10, 10))
```

### 4. 绘制线条
```gdscript
# 从 (0, 0) 到 (31, 31) 绘制蓝色线条，宽度 2px
canvas.draw_line(Vector2(0, 0), Vector2(31, 31), Color(0, 0, 1), 2)
```

### 5. 绘制矩形
```gdscript
# 绘制红色填充矩形
canvas.draw_rect(Rect2(10, 10, 20, 20), Color(1, 0, 0), true)

# 绘制绿色边框矩形，边框宽度 1px
canvas.draw_rect(Rect2(10, 10, 20, 20), Color(0, 1, 0), false, 1)
```

### 6. 绘制圆形
```gdscript
# 在 (16, 16) 位置绘制半径 8 的蓝色圆形
canvas.draw_circle(Vector2(16, 16), 8, Color(0, 0, 1))
```

### 7. 填充区域
```gdscript
# 从 (16, 16) 位置开始用黄色填充连通区域
canvas.fill_area(Vector2(16, 16), Color(1, 1, 0))
```

### 8. 图层操作
```gdscript
# 获取当前活动图层
var current_layer = canvas.get_current_layer()

# 添加新图层
var new_layer = canvas.add_layer("我的新图层")

# 隐藏图层
current_layer.visible = false

# 调整图层透明度
current_layer.opacity = 0.5
```

### 9. 帧操作
```gdscript
# 获取当前帧索引
var current_frame = canvas.get_current_frame()

# 添加新帧
canvas.add_frame()

# 切换到第 2 帧
canvas.set_current_frame(1)  # 索引从 0 开始
```

### 10. 保存和加载项目
```gdscript
# 保存项目到文件
canvas.save_project("user://my_project.pxo")

# 从文件加载项目
canvas.load_project("user://my_project.pxo")

# 导出为 PNG 图片
canvas.export_png("user://my_artwork.png")
```

## 简单示例：绘制随机艺术
```gdscript
extends Node2D

func _ready():
    var canvas = get_node_or_null("/root/Canvas")
    if not canvas:
        return

    # 创建 64x64 新项目
    canvas.new_project(64, 64)

    # 随机绘制 100 个彩色像素
    for _ in range(100):
        var x = randi() % 64
        var y = randi() % 64
        var color = Color(randf(), randf(), randf())
        canvas.set_pixel(Vector2(x, y), color)

    print("随机艺术绘制完成！")
```

## 事件处理

### 处理鼠标输入
```gdscript
func _input(event):
    # 鼠标左键点击
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
        var canvas_pos = canvas.get_canvas_position(event.position)
        print("点击画布位置：", canvas_pos)

        # 在点击位置绘制像素
        canvas.set_pixel(canvas_pos, Color(1, 0, 0))

    # 鼠标移动
    if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
        var canvas_pos = canvas.get_canvas_position(event.position)
        canvas.set_pixel(canvas_pos, Color(1, 0, 0))
```

### 处理键盘输入
```gdscript
func _input(event):
    if event is InputEventKey and event.pressed:
        # 按 Ctrl+S 保存项目
        if event.keycode == KEY_S and event.ctrl_pressed:
            canvas.save_project("user://autosave.pxo")
            print("项目已自动保存")

        # 按 Z 撤销
        if event.keycode == KEY_Z and event.ctrl_pressed:
            canvas.undo()

        # 按 Y 重做
        if event.keycode == KEY_Y and event.ctrl_pressed:
            canvas.redo()
```

## 最佳实践

### 1. 空值检查
始终检查节点是否存在，避免在插件未正确加载时崩溃：
```gdscript
var canvas = get_node_or_null("/root/Canvas")
if canvas:
    # 执行操作
else:
    print("画布节点未找到，可能不在 Pixelorama 环境中运行")
```

### 2. 使用信号
优先使用信号来响应事件，而不是轮询：
```gdscript
# 监听项目加载完成信号
canvas.project_loaded.connect(_on_project_loaded)

# 监听工具切换信号
get_node("/root/ToolManager").tool_changed.connect(_on_tool_changed)
```

### 3. 性能优化
- 避免在 `_process` 函数中执行大量绘制操作
- 批量绘制时使用 `canvas.begin_batch()` 和 `canvas.end_batch()` 提高性能
- 大型操作使用异步处理，避免界面卡顿

### 4. 错误处理
总是检查 API 调用的返回值，处理可能的错误：
```gdscript
var error = canvas.save_project("user://my_project.pxo")
if error != OK:
    print("保存项目失败，错误码：", error)
```

## 调试技巧

### 打印节点树
在开发过程中，可以打印节点树来了解结构：
```gdscript
get_tree().root.print_tree_pretty()
```

### 使用调试输出
使用 `print()` 函数输出调试信息，可以在控制台查看：
```gdscript
print("当前图层：", canvas.get_current_layer().name)
print("当前帧：", canvas.get_current_frame())
```

### 使用 Godot 调试器
可以在 Godot 编辑器中运行 Pixelorama，使用断点和调试器来检查变量和调用栈。

## 常见问题

### Q: 为什么我的绘制操作没有显示？
A: 可能的原因：
1. 绘制位置超出了画布范围
2. 颜色的 alpha 值为 0（完全透明）
3. 绘制在隐藏的图层上
4. 没有调用更新方法（通常 Pixelorama 会自动更新）

### Q: 如何获取鼠标在画布上的正确位置？
A: 使用 `canvas.get_canvas_position(mouse_position)` 方法，将屏幕坐标转换为画布坐标。

### Q: 可以在 Pixelorama 中使用自定义 Godot 节点吗？
A: 是的，Pixelorama 完全兼容 Godot 的所有节点和功能，你可以像开发普通 Godot 应用一样开发插件。

## 扩展阅读
- [Godot Engine 官方文档](https://docs.godotengine.org/)
- [Pixelorama 官方 Wiki](https://github.com/Orama-Interactive/Pixelorama/wiki)
- [GDScript 语言指南](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/index.html)
