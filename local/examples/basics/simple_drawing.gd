extends Node2D

# 基础绘制功能示例
# 演示如何使用Pixelorama的基础API进行简单绘制操作

func _ready():
    print("基础绘制示例加载成功")
    print("这个示例展示了如何在画布上绘制基本形状")

    # 获取画布引用
    var canvas = get_node_or_null("/root/Canvas")
    if not canvas:
        print("警告：无法找到画布节点，请在Pixelorama中运行此示例")
        return

    # 绘制一个红色正方形
    draw_rect(Rect2(100, 100, 50, 50), Color(1, 0, 0))

    # 绘制一个蓝色圆形
    draw_circle(Vector2(200, 125), 25, Color(0, 0, 1))

    # 绘制一条绿色线条
    draw_line(Vector2(100, 200), Vector2(250, 200), Color(0, 1, 0), 2)

    print("绘制完成！")

func _input(event):
    if event is InputEventMouseButton and event.pressed:
        print("鼠标点击位置：", event.position)
