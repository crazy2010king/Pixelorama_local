#!/bin/bash
set -e

# 项目根目录
ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
EXAMPLES_DIR="$ROOT_DIR/local/examples"
OUTPUT_DIR="$ROOT_DIR/local/output"
PIXELORAMA_BIN="$ROOT_DIR/bin/pixelorama-linux-x86_64-release"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 默认参数
RUN_ALL=false
RUN_SPECIFIC=""
ENABLE_SCREENSHOT=false
GENERATE_REPORT=false
NO_LOG=false
HEADLESS=false
DELAY=2

# 显示帮助
show_help() {
    cat << EOF
Pixelorama 示例运行脚本

用法: $0 [选项]

选项:
    -h, --help          显示此帮助信息
    -a, --all           运行所有示例
    -r, --run <路径>    运行指定的示例（如：basics/simple_drawing）
    -s, --screenshot    运行时自动截图
    -o, --output <目录> 指定输出目录，默认：local/output
    --report            运行完成后生成 HTML 报告
    --no-log            不保存运行日志
    --headless          无头模式运行（不需要图形界面）
    --delay <秒>        截图前等待时间，默认：2秒

EOF
}

# 解析命令行参数
while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            show_help
            exit 0
            ;;
        -a|--all)
            RUN_ALL=true
            shift
            ;;
        -r|--run)
            RUN_SPECIFIC="$2"
            shift 2
            ;;
        -s|--screenshot)
            ENABLE_SCREENSHOT=true
            shift
            ;;
        -o|--output)
            OUTPUT_DIR="$2"
            shift 2
            ;;
        --report)
            GENERATE_REPORT=true
            shift
            ;;
        --no-log)
            NO_LOG=true
            shift
            ;;
        --headless)
            HEADLESS=true
            shift
            ;;
        --delay)
            DELAY="$2"
            shift 2
            ;;
        *)
            echo "未知选项: $1"
            show_help
            exit 1
            ;;
    esac
done

# 创建输出目录
mkdir -p "$OUTPUT_DIR/screenshots"
mkdir -p "$OUTPUT_DIR/logs"

# 检查 Pixelorama 可执行文件
if [ ! -f "$PIXELORAMA_BIN" ]; then
    echo -e "${YELLOW}警告：未找到编译好的 Pixelorama 可执行文件，尝试编译...${NC}"
    cd "$ROOT_DIR"
    scons -j$(nproc) platform=linuxbsd target=release optimize=speed arch=x86_64_v3 use_lto=yes
    if [ ! -f "$PIXELORAMA_BIN" ]; then
        echo -e "${RED}错误：编译失败，请手动编译 Pixelorama${NC}"
        exit 1
    fi
fi

# 获取所有示例列表
get_examples() {
    find "$EXAMPLES_DIR" -name "*.tscn" | sort | sed "s|$EXAMPLES_DIR/||" | sed "s/\.tscn$//"
}

# 运行单个示例
run_example() {
    local example_path="$1"
    local example_name=$(basename "$example_path")
    local example_full_path="$EXAMPLES_DIR/$example_path.tscn"

    echo -e "\n${BLUE}=== 运行示例: $example_path ===${NC}"

    if [ ! -f "$example_full_path" ]; then
        echo -e "${RED}错误：示例文件不存在: $example_full_path${NC}"
        return 1
    fi

    local log_file="$OUTPUT_DIR/logs/$example_name.log"
    local screenshot_file="$OUTPUT_DIR/screenshots/$example_name.png"

    # 运行命令
    local run_cmd="$PIXELORAMA_BIN --path \"$ROOT_DIR\" \"$example_full_path\""

    if $HEADLESS; then
        run_cmd="xvfb-run -a $run_cmd --headless"
    fi

    echo "运行命令: $run_cmd"

    # 启动 Pixelorama
    if $NO_LOG; then
        eval "$run_cmd" &
    else
        eval "$run_cmd" > "$log_file" 2>&1 &
    fi
    local pid=$!

    # 等待启动
    sleep $DELAY

    # 截图
    if $ENABLE_SCREENSHOT && ! $HEADLESS; then
        if command -v scrot &> /dev/null; then
            scrot -u "$screenshot_file"
            echo "截图已保存到: $screenshot_file"
        else
            echo -e "${YELLOW}警告：未安装 scrot，无法截图${NC}"
        fi
    fi

    # 等待进程结束或强制关闭
    sleep $DELAY
    if kill -0 $pid 2>/dev/null; then
        kill $pid
        wait $pid 2>/dev/null || true
    fi

    echo -e "${GREEN}示例 $example_path 运行完成${NC}"
    return 0
}

# 主逻辑
echo -e "${YELLOW}=== Pixelorama 示例运行器 ===${NC}"
echo "项目根目录: $ROOT_DIR"
echo "输出目录: $OUTPUT_DIR"
echo ""

# 如果没有指定参数，显示交互式菜单
if [ "$RUN_ALL" = false ] && [ -z "$RUN_SPECIFIC" ]; then
    examples=($(get_examples))

    echo "可用示例列表："
    for i in "${!examples[@]}"; do
        echo "  $((i+1)). ${examples[$i]}"
    done
    echo "  a. 运行所有示例"
    echo "  q. 退出"
    echo ""

    read -p "请选择要运行的示例: " choice

    if [ "$choice" = "q" ] || [ "$choice" = "Q" ]; then
        echo "退出"
        exit 0
    elif [ "$choice" = "a" ] || [ "$choice" = "A" ]; then
        RUN_ALL=true
    elif [[ $choice =~ ^[0-9]+$ ]] && [ $choice -ge 1 ] && [ $choice -le ${#examples[@]} ]; then
        RUN_SPECIFIC="${examples[$((choice-1))]}"
    else
        echo -e "${RED}无效选择${NC}"
        exit 1
    fi
fi

# 运行示例
if [ "$RUN_ALL" = true ]; then
    examples=($(get_examples))
    echo "将运行所有 ${#examples[@]} 个示例..."

    for example in "${examples[@]}"; do
        run_example "$example"
    done
elif [ ! -z "$RUN_SPECIFIC" ]; then
    run_example "$RUN_SPECIFIC"
fi

# 生成报告
if $GENERATE_REPORT; then
    echo -e "\n${BLUE}=== 生成 HTML 报告 ===${NC}"
    "$ROOT_DIR/local/scripts/generate_report.sh" --output "$OUTPUT_DIR/report.html"
    echo "报告已生成: $OUTPUT_DIR/report.html"
fi

echo -e "\n${GREEN}=== 所有操作完成 ===${NC}"
