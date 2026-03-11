# Linux 平台安装配置指南

## 系统要求
- 架构：x86_64 (AMD64)
- CPU：Intel i7-14700K 或更高（本指南针对该 CPU 优化）
- 内存：8GB 以上
- 存储：至少 5GB 可用空间
- 操作系统：Ubuntu 22.04 LTS / Fedora 38+ / Arch Linux 等主流 Linux 发行版

## 依赖安装

### Ubuntu/Debian 系
```bash
sudo apt update
sudo apt install -y build-essential git scons pkg-config libx11-dev libxcursor-dev \
  libxinerama-dev libgl1-mesa-dev libglu-dev libasound2-dev libpulse-dev \
  libudev-dev libxi-dev libxrandr-dev libssl-dev
```

### Fedora/RHEL 系
```bash
sudo dnf install -y gcc gcc-c++ git scons pkgconfig libX11-devel libXcursor-devel \
  libXinerama-devel mesa-libGL-devel mesa-libGLU-devel alsa-lib-devel pulseaudio-libs-devel \
  systemd-devel libXi-devel libXrandr-devel openssl-devel
```

### Arch Linux
```bash
sudo pacman -S --needed base-devel git scons pkgconf libx11 libxcursor libxinerama \
  mesa glu alsa-lib pulseaudio libxi libxrandr openssl
```

## 编译 Pixelorama

### 1. 克隆源码
```bash
git clone https://github.com/Orama-Interactive/Pixelorama.git
cd Pixelorama
```

### 2. 初始化子模块
```bash
git submodule update --init --recursive
```

### 3. 针对 Intel i7-14700K 优化编译
我们可以利用 i7-14700K 的 20 核心（8P+12E）和高主频特性进行优化编译：

```bash
# 使用全部核心进行并行编译，针对 x86_64 v3 架构优化
scons -j$(nproc) platform=linuxbsd target=release \
  optimize=speed \
  arch=x86_64_v3 \
  use_lto=yes \
  use_static_cpp=yes
```

#### 编译参数说明：
- `-j$(nproc)`：使用所有可用 CPU 核心进行并行编译
- `optimize=speed`：优先优化运行速度
- `arch=x86_64_v3`：针对 x86_64 v3 架构优化，支持 AVX2、BMI2、FMA 等 i7-14700K 支持的指令集
- `use_lto=yes`：启用链接时优化，提升运行性能
- `use_static_cpp=yes`：静态链接 C++ 库，提高可移植性

### 4. 编译完成
编译成功后，可执行文件位于 `bin/` 目录：
```bash
./bin/pixelorama-linux-x86_64-release
```

## 性能优化配置

### 针对 Intel i7-14700K 的优化设置
Pixelorama 默认配置已经足够快，但我们可以针对 14700K 进行额外优化：

#### 1. 启用多线程渲染
编辑 `~/.config/godot/app_userdata/Pixelorama/settings.json`：
```json
{
    "rendering": {
        "threads": {
            "model": "multi_threaded",
            "max_threads": 20
        },
        "vulkan": {
            "accelerate_2d": true,
            "async_compute": true
        }
    }
}
```

#### 2. 调整画布缓存大小
对于大型画布，增加缓存大小可以提升操作流畅度：
```json
{
    "canvas": {
        "cache_size": 8192,
        "max_undo_steps": 200
    }
}
```

#### 3. 禁用不必要的效果
如果你不需要特殊视觉效果，可以关闭一些选项提升性能：
```json
{
    "interface": {
        "enable_animations": false,
        "use_ssaa": false
    }
}
```

## 常见问题解决

### 1. 路径大小写问题
Linux 是大小写敏感的系统，如果你遇到资源加载失败的问题，请检查：
- 文件名大小写是否匹配代码中的引用
- 避免在文件和目录名中使用空格和特殊字符
- 建议统一使用小写字母和下划线命名

### 2. 权限问题
如果你无法保存文件或加载资源：
```bash
# 确保项目目录有读写权限
sudo chown -R $USER:$USER /path/to/Pixelorama

# 确保可执行文件有执行权限
chmod +x ./bin/pixelorama-linux-x86_64-release
```

### 3. 显卡驱动问题
如果界面显示异常或性能低下：
- 确保安装了最新的显卡驱动
- NVIDIA 显卡建议安装官方闭源驱动
- AMD 显卡建议使用 Mesa 开源驱动

### 4. 输入法问题
如果无法输入中文：
```bash
# 安装 fcitx 输入法框架
sudo apt install fcitx fcitx-config-gtk fcitx-googlepinyin

# 添加环境变量到 ~/.bashrc 或 ~/.zshrc
export GTK_IM_MODULE=fcitx
export QT_IM_MODULE=fcitx
export XMODIFIERS=@im=fcitx
```

### 5. 高 DPI 显示问题
如果你使用 4K 或更高分辨率的显示器，界面可能太小：
- 启动时添加参数：`./pixelorama --scale 2`
- 或者在设置中调整界面缩放比例

## 开发环境配置

### 安装 Godot 编辑器
Pixelorama 基于 Godot 4 开发，建议安装对应版本的 Godot 编辑器：
```bash
# 下载 Godot 4.x
wget https://downloads.tuxfamily.org/godotengine/4.2.1/Godot_v4.2.1-stable_linux.x86_64.zip
unzip Godot_v4.2.1-stable_linux.x86_64.zip
sudo mv Godot_v4.2.1-stable_linux.x86_64 /usr/local/bin/godot
```

### 导入项目
1. 打开 Godot 编辑器
2. 点击"Import"，选择 Pixelorama 目录下的 `project.godot` 文件
3. 点击"Import & Edit"即可开始开发

## 运行示例

### 方法一：使用一键运行脚本
```bash
# 进入 Pixelorama 根目录
cd Pixelorama

# 运行所有示例
./local/scripts/run_examples.sh
```

### 方法二：手动运行
```bash
# 启动 Pixelorama
./bin/pixelorama-linux-x86_64-release

# 在 Pixelorama 中打开示例场景
# 例如：打开 local/examples/basics/simple_drawing.tscn
```

## 验证安装
运行以下命令检查是否所有依赖都已安装：
```bash
./local/scripts/check_dependencies.sh
```

如果所有检查都通过，说明你的环境已经配置完成，可以开始使用 Pixelorama 和示例程序了。

## 性能测试
你可以运行性能测试脚本，了解 Pixelorama 在你的系统上的表现：
```bash
./local/scripts/performance_test.sh
```

该测试会测试画布绘制、缩放、平移等操作的性能，并生成性能报告。
