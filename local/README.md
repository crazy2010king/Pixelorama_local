# Pixelorama 本地示例与工具集

本目录包含 Pixelorama 的示例程序、文档和工具脚本，专门针对 x86_64 Linux 平台和 Intel i7-14700K 处理器优化。

## 快速开始

### 1. 环境检查
首先运行依赖检查脚本，确保你的系统满足运行要求：
```bash
./scripts/check_dependencies.sh
```

### 2. 运行示例
使用一键运行脚本启动示例：
```bash
./scripts/run_examples.sh
```
你可以选择交互式运行特定示例，或者一键运行所有示例。

### 3. 查看文档
所有文档位于 `docs/` 目录：
- [README.md](docs/README.md) - 示例集合总览
- [dockable_container.md](docs/dockable_container.md) - 可停靠容器插件开发指南
- [resources_guide.md](docs/resources_guide.md) - 资源使用指南
- [basics_guide.md](docs/basics_guide.md) - 基础功能开发指南
- [linux_setup.md](docs/linux_setup.md) - Linux 平台安装配置说明
- [script_usage.md](docs/script_usage.md) - 测试脚本使用说明

## 目录结构
```
local/
├── examples/          # 示例程序
│   ├── plugins/       # 插件开发示例
│   ├── resources/     # 资源使用示例
│   └── basics/        # 基础功能示例
├── docs/              # 文档集合
│   └── images/        # 文档截图资源
├── scripts/           # 工具脚本
├── resources/         # 共享资源
└── output/            # 运行输出（自动生成）
    ├── screenshots/   # 示例运行截图
    ├── logs/          # 运行日志
    └── report.html    # 生成的测试报告
```

## 主要特性
- ✅ 完整的示例程序集合，涵盖基础功能到高级插件开发
- ✅ 通俗易懂的中文文档，配有详细代码解析和使用说明
- ✅ 针对 Linux 平台和 Intel i7-14700K 深度优化
- ✅ 一键运行脚本，支持批量测试和自动生成报告
- ✅ 所有资源和代码均可直接复用，方便二次开发

## 性能优化
本示例集针对 Intel i7-14700K 进行了专门优化：
- 编译参数启用 AVX2、BMI2、FMA 等高级指令集
- 多线程渲染配置充分发挥 20 核心性能
- 优化内存管理和缓存策略，提升大型画布操作流畅度

## 社区贡献
欢迎提交 Issue 和 Pull Request 来改进这个示例集合！如果你有好的示例或文档改进建议，欢迎贡献。

## 许可证
本项目采用 MIT 许可证，与 Pixelorama 主项目保持一致。
