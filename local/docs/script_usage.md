# 测试脚本使用说明

## 脚本列表
本项目提供了多个实用脚本，帮助你快速运行示例、检查环境和测试性能：

| 脚本名称 | 功能说明 |
|---------|---------|
| `run_examples.sh` | 主运行脚本，支持选择运行或一键运行所有示例 |
| `check_dependencies.sh` | 依赖检查脚本，验证系统是否满足运行要求 |
| `performance_test.sh` | 性能测试脚本，测试 Pixelorama 在当前系统的性能表现 |
| `auto_screenshot.sh` | 自动截图脚本，为所有示例生成运行截图 |
| `generate_report.sh` | 报告生成脚本，生成包含所有示例信息的 HTML 报告 |

## run_examples.sh 使用说明

### 功能
- 列出所有可用示例
- 支持交互式选择要运行的示例
- 支持一键运行所有示例
- 自动生成运行截图
- 记录运行日志
- 生成运行报告

### 基本用法
```bash
# 进入脚本目录
cd local/scripts

# 显示帮助信息
./run_examples.sh --help

# 交互式运行
./run_examples.sh

# 一键运行所有示例
./run_examples.sh --all

# 运行指定示例
./run_examples.sh --run basics/simple_drawing

# 运行时自动截图
./run_examples.sh --all --screenshot

# 生成 HTML 报告
./run_examples.sh --all --report
```

### 命令行参数
| 参数 | 说明 |
|------|------|
| `-h, --help` | 显示帮助信息 |
| `-a, --all` | 运行所有示例 |
| `-r, --run <示例路径>` | 运行指定的示例 |
| `-s, --screenshot` | 运行时自动截图 |
| `-o, --output <目录>` | 指定输出目录，默认是 `local/output` |
| `--report` | 运行完成后生成 HTML 报告 |
| `--no-log` | 不保存运行日志 |
| `--headless` | 无头模式运行（不需要图形界面） |

### 示例
```bash
# 运行所有示例并生成报告
./run_examples.sh --all --screenshot --report

# 只运行插件示例
./run_examples.sh --run plugins/dockable_container

# 指定输出目录
./run_examples.sh --all --output ~/pixelorama_examples_output
```

## check_dependencies.sh 使用说明

### 功能
- 检查系统架构是否为 x86_64
- 检查 CPU 是否支持必要的指令集
- 检查内存是否足够
- 检查必要的系统依赖是否安装
- 检查显卡驱动是否正常
- 生成检查报告

### 用法
```bash
./check_dependencies.sh
```

### 输出示例
```
=== Pixelorama 依赖检查报告 ===
系统架构: x86_64 [✓]
CPU 型号: 13th Gen Intel(R) Core(TM) i7-14700K [✓]
CPU 核心数: 20 [✓]
内存大小: 31.2GiB [✓]
可用磁盘空间: 120G [✓]
OpenGL 版本: 4.6 [✓]
Vulkan 支持: 是 [✓]
必要依赖: 全部安装 [✓]

检查完成！所有依赖都已满足，可以正常运行 Pixelorama。
```

## performance_test.sh 使用说明

### 功能
- 测试画布绘制性能
- 测试缩放和平移性能
- 测试文件加载和保存性能
- 测试滤镜和特效性能
- 生成绩效测试报告
- 对比推荐性能指标

### 用法
```bash
# 完整性能测试
./performance_test.sh

# 快速测试（跳过耗时项目）
./performance_test.sh --quick

# 导出测试结果到文件
./performance_test.sh --output performance_report.txt
```

### 性能指标参考（基于 i7-14700K）
| 测试项目 | 预期结果 |
|---------|---------|
| 1000x1000 画布填充 | < 10ms |
| 10000 像素批量绘制 | < 5ms |
| 4K 画布缩放 200% | < 20ms |
| 保存 10 层 1000x1000 项目 | < 50ms |
| 高斯模糊滤镜 (1000x1000) | < 30ms |

## auto_screenshot.sh 使用说明

### 功能
- 自动为所有示例生成运行截图
- 支持自定义截图延迟
- 支持自定义截图分辨率
- 自动裁剪窗口边框
- 自动命名和分类保存

### 用法
```bash
# 为所有示例截图
./auto_screenshot.sh

# 为指定示例截图
./auto_screenshot.sh --run plugins/dockable_container

# 设置截图延迟（秒）
./auto_screenshot.sh --delay 3

# 设置截图分辨率
./auto_screenshot.sh --resolution 1920x1080
```

## generate_report.sh 使用说明

### 功能
- 收集所有示例的运行信息
- 收集截图和日志
- 生成美观的 HTML 报告
- 包含示例说明、运行状态、截图等信息

### 用法
```bash
# 生成报告
./generate_report.sh

# 指定输入目录
./generate_report.sh --input local/output

# 指定输出文件
./generate_report.sh --output report.html

# 生成后自动打开报告
./generate_report.sh --open
```

## 常见问题

### Q: 运行脚本时提示权限不足怎么办？
A: 给脚本添加执行权限：
```bash
chmod +x local/scripts/*.sh
```

### Q: 无头模式运行报错怎么办？
A: 请确保你的系统安装了 xvfb：
```bash
# Ubuntu/Debian
sudo apt install xvfb

# Fedora
sudo dnf install xorg-x11-server-Xvfb
```

### Q: 截图功能不能正常工作怎么办？
A: 请确保安装了 scrot 或 gnome-screenshot：
```bash
# Ubuntu/Debian
sudo apt install scrot

# Fedora
sudo dnf install scrot
```

### Q: 脚本运行缓慢怎么办？
A: 首次运行需要编译或加载资源，属于正常现象。如果每次都慢，可以检查：
- 硬盘是否是 SSD
- 内存是否足够
- 是否有其他进程占用系统资源

## 脚本扩展
你可以根据自己的需求修改和扩展这些脚本，所有脚本都位于 `local/scripts/` 目录，使用 Bash 编写，结构清晰，易于修改。

如果你开发了有用的脚本扩展，欢迎提交 Pull Request 贡献给社区！
