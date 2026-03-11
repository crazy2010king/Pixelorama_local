# Pixelorama 示例程序集合

欢迎使用 Pixelorama 示例程序集合！本项目包含了 Pixelorama 的各种使用示例和开发案例，帮助你快速上手 Pixelorama 的功能和二次开发。

## 目录结构

```
local/
├── examples/          # 存放所有示例程序
│   ├── plugins/       # 插件开发示例
│   ├── resources/     # 资源使用示例
│   └── basics/        # 基础功能示例
├── docs/              # 文档目录
│   └── images/        # 文档截图
├── scripts/           # 测试脚本
└── resources/         # 共享资源文件
```

## 示例分类

### 1. 基础功能示例 (basics)
包含 Pixelorama 基础 API 使用案例，适合初学者学习：
- `simple_drawing` - 基础绘图功能演示
- （更多示例持续添加中）

### 2. 插件开发示例 (plugins)
包含完整的插件开发案例，帮助你扩展 Pixelorama 功能：
- `dockable_container` - 可停靠容器插件示例，展示如何创建自定义面板和UI组件

### 3. 资源使用示例 (resources)
包含 Pixelorama 内置资源的使用方法和自定义教程：
- 画笔资源 - 各种预设画笔和自定义画笔制作
- 调色板资源 - 预设配色方案和自定义调色板
- 图案资源 - 各种填充图案和自定义图案制作

## 快速开始

### 环境要求
- 系统：Linux x86_64 (本示例集针对 Linux 平台优化)
- CPU：Intel i7-14700K 或更高配置
- 内存：8GB 以上
- 存储：至少 1GB 可用空间

### 运行示例
1. 首先确保你已经正确编译和安装了 Pixelorama
2. 可以使用提供的一键运行脚本：
   ```bash
   ./local/scripts/run_examples.sh
   ```
3. 或者手动打开示例场景文件在 Pixelorama 中运行

## 文档列表

- [插件开发指南 - 可停靠容器](./dockable_container.md)
- [资源使用指南](./resources_guide.md)
- [基础功能指南](./basics_guide.md)
- [Linux 平台配置说明](./linux_setup.md)
- [测试脚本使用说明](./script_usage.md)

## 平台适配说明
本示例集专门针对 x86_64 Linux 平台和 Intel i7-14700K 处理器进行了优化：
- 修复了 Linux 平台下路径大小写敏感问题
- 优化了多线程渲染性能，充分发挥 14700K 的多核心优势
- 提供了完整的依赖检查和环境配置脚本

## 社区贡献
欢迎提交更多示例和改进建议！你可以通过以下方式参与：
1. 提交 Issue 反馈问题
2. 提交 Pull Request 添加新示例
3. 改进现有文档和示例代码

## 许可证
本示例集采用 MIT 许可证，与 Pixelorama 主项目保持一致。
