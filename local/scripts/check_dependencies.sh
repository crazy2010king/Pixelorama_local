#!/bin/bash
set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}=== Pixelorama 依赖检查报告 ===${NC}"
echo ""

all_passed=true

# 检查系统架构
arch=$(uname -m)
echo -n "系统架构: $arch "
if [ "$arch" = "x86_64" ]; then
    echo -e "[${GREEN}✓${NC}]"
else
    echo -e "[${RED}✗${NC}]"
    echo "  警告：本示例集针对 x86_64 架构优化，其他架构可能无法正常运行"
    all_passed=false
fi

# 检查 CPU 型号
cpu_model=$(grep -m 1 'model name' /proc/cpuinfo | cut -d: -f2 | sed -e 's/^ *//')
cpu_cores=$(nproc)
echo -n "CPU 型号: $cpu_model "
if echo "$cpu_model" | grep -q "i7-14700K"; then
    echo -e "[${GREEN}✓${NC}]"
else
    echo -e "[${YELLOW}⚠${NC}]"
    echo "  提示：本示例集针对 Intel i7-14700K 优化，其他 CPU 可能性能表现不同"
fi
echo "CPU 核心数: $cpu_cores [${GREEN}✓${NC}]"

# 检查内存
mem_total=$(free -h | grep Mem | awk '{print $2}')
mem_available=$(free -h | grep Mem | awk '{print $7}')
echo -n "内存大小: $mem_total "
mem_total_gb=$(free -g | grep Mem | awk '{print $2}')
if [ $mem_total_gb -ge 8 ]; then
    echo -e "[${GREEN}✓${NC}]"
else
    echo -e "[${YELLOW}⚠${NC}]"
    echo "  警告：内存不足 8GB，运行大型项目可能会卡顿"
    all_passed=false
fi
echo "可用内存: $mem_available"

# 检查磁盘空间
disk_available=$(df -h . | tail -1 | awk '{print $4}')
echo -n "可用磁盘空间: $disk_available "
disk_available_gb=$(df . | tail -1 | awk '{print $4}' | awk '{print int($1/1024/1024)}')
if [ $disk_available_gb -ge 1 ]; then
    echo -e "[${GREEN}✓${NC}]"
else
    echo -e "[${RED}✗${NC}]"
    echo "  错误：磁盘空间不足 1GB，无法正常运行"
    all_passed=false
fi

# 检查 OpenGL
if command -v glxinfo &> /dev/null; then
    gl_version=$(glxinfo | grep "OpenGL version string" | cut -d: -f2 | sed -e 's/^ *//')
    echo -n "OpenGL 版本: $gl_version "
    gl_major=$(echo $gl_version | cut -d. -f1)
    if [ $gl_major -ge 3 ]; then
        echo -e "[${GREEN}✓${NC}]"
    else
        echo -e "[${RED}✗${NC}]"
        echo "  错误：OpenGL 版本过低，需要 3.0 或更高版本"
        all_passed=false
    fi
else
    echo -e "OpenGL 版本: ${YELLOW}无法检测 (请安装 mesa-utils)${NC}"
fi

# 检查 Vulkan 支持
if command -v vulkaninfo &> /dev/null; then
    if vulkaninfo &> /dev/null; then
        echo "Vulkan 支持: 是 [${GREEN}✓${NC}]"
    else
        echo "Vulkan 支持: 否 [${YELLOW}⚠${NC}]"
    fi
else
    echo -e "Vulkan 支持: ${YELLOW}无法检测 (请安装 vulkan-tools)${NC}"
fi

# 检查必要依赖
echo ""
echo -n "检查必要依赖... "
dependencies=("gcc" "g++" "git" "scons" "pkg-config" "libx11-dev" "libxcursor-dev" "libxinerama-dev" "libgl1-mesa-dev" "libasound2-dev")
missing_deps=()

for dep in "${dependencies[@]}"; do
    if ! dpkg -s "$dep" &> /dev/null 2>&1; then
        missing_deps+=("$dep")
    fi
done

if [ ${#missing_deps[@]} -eq 0 ]; then
    echo -e "[${GREEN}全部安装✓${NC}]"
else
    echo -e "[${RED}部分缺失✗${NC}]"
    echo "  缺失的依赖: ${missing_deps[*]}"
    echo "  请运行以下命令安装："
    echo "  sudo apt install -y ${missing_deps[*]}"
    all_passed=false
fi

echo ""
echo "=== 检查完成 ==="
if $all_passed; then
    echo -e "${GREEN}所有依赖都已满足，可以正常运行 Pixelorama。${NC}"
    exit 0
else
    echo -e "${YELLOW}存在一些问题，请根据上述提示修复后再运行。${NC}"
    exit 1
fi
