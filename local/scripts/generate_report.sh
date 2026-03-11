#!/bin/bash
set -e

# 项目根目录
ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
OUTPUT_DIR="$ROOT_DIR/local/output"
EXAMPLES_DIR="$ROOT_DIR/local/examples"
OUTPUT_FILE="$OUTPUT_DIR/report.html"

# 解析参数
while [[ $# -gt 0 ]]; do
    case $1 in
        -o|--output)
            OUTPUT_FILE="$2"
            shift 2
            ;;
        -i|--input)
            OUTPUT_DIR="$2"
            shift 2
            ;;
        --open)
            OPEN_AFTER=true
            shift
            ;;
        *)
            shift
            ;;
    esac
done

# 创建输出目录
mkdir -p "$(dirname "$OUTPUT_FILE")"

# 获取示例列表
get_examples() {
    find "$EXAMPLES_DIR" -name "*.tscn" | sort | sed "s|$EXAMPLES_DIR/||" | sed "s/\.tscn$//"
}

examples=($(get_examples))

# 生成 HTML 头部
cat > "$OUTPUT_FILE" << EOF
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Pixelorama 示例运行报告</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            line-height: 1.6;
            color: #333;
            max-width: 1200px;
            margin: 0 auto;
            padding: 20px;
            background-color: #f5f5f5;
        }
        .header {
            text-align: center;
            margin-bottom: 40px;
            padding: 20px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-radius: 10px;
        }
        .header h1 {
            margin-bottom: 10px;
        }
        .summary {
            background: white;
            padding: 20px;
            border-radius: 10px;
            margin-bottom: 30px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        .summary h2 {
            margin-bottom: 15px;
            color: #667eea;
        }
        .example-card {
            background: white;
            border-radius: 10px;
            padding: 20px;
            margin-bottom: 30px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        .example-card h3 {
            color: #667eea;
            margin-bottom: 15px;
            border-bottom: 2px solid #667eea;
            padding-bottom: 10px;
        }
        .example-meta {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
            margin-bottom: 20px;
        }
        .meta-item {
            background: #f8f9fa;
            padding: 10px;
            border-radius: 5px;
        }
        .meta-label {
            font-weight: bold;
            color: #666;
        }
        .screenshot {
            max-width: 100%;
            height: auto;
            border-radius: 5px;
            border: 1px solid #ddd;
            margin: 10px 0;
        }
        .log-preview {
            background: #f8f9fa;
            border: 1px solid #ddd;
            border-radius: 5px;
            padding: 15px;
            max-height: 300px;
            overflow-y: auto;
            font-family: 'Courier New', monospace;
            font-size: 14px;
            white-space: pre-wrap;
            margin: 10px 0;
        }
        .status-success {
            color: #28a745;
            font-weight: bold;
        }
        .status-failed {
            color: #dc3545;
            font-weight: bold;
        }
        .footer {
            text-align: center;
            margin-top: 50px;
            padding: 20px;
            color: #666;
            border-top: 1px solid #ddd;
        }
    </style>
</head>
<body>
    <div class="header">
        <h1>Pixelorama 示例运行报告</h1>
        <p>生成时间: $(date '+%Y-%m-%d %H:%M:%S')</p>
    </div>

    <div class="summary">
        <h2>运行概览</h2>
        <p>总示例数: ${#examples[@]}</p>
        <p>报告生成目录: $(dirname "$OUTPUT_FILE")</p>
    </div>
EOF

# 生成每个示例的内容
for example in "${examples[@]}"; do
    example_name=$(basename "$example")
    example_path="$EXAMPLES_DIR/$example.tscn"
    screenshot_path="$OUTPUT_DIR/screenshots/$example_name.png"
    log_path="$OUTPUT_DIR/logs/$example_name.log"

    # 检查状态
    status="成功"
    status_class="status-success"
    if [ -f "$log_path" ] && grep -i "error\|failed" "$log_path" > /dev/null; then
        status="失败"
        status_class="status-failed"
    fi

    cat >> "$OUTPUT_FILE" << EOF
    <div class="example-card">
        <h3>示例: $example</h3>
        <div class="example-meta">
            <div class="meta-item">
                <span class="meta-label">状态:</span> <span class="$status_class">$status</span>
            </div>
            <div class="meta-item">
                <span class="meta-label">文件路径:</span> $example_path
            </div>
EOF

    if [ -f "$screenshot_path" ]; then
        cat >> "$OUTPUT_FILE" << EOF
            <div class="meta-item">
                <span class="meta-label">截图:</span> 已生成
            </div>
        </div>
        <img src="$screenshot_path" alt="$example 截图" class="screenshot">
EOF
    else
        cat >> "$OUTPUT_FILE" << EOF
            <div class="meta-item">
                <span class="meta-label">截图:</span> 未生成
            </div>
        </div>
EOF
    fi

    if [ -f "$log_path" ]; then
        log_content=$(head -50 "$log_path" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g')
        cat >> "$OUTPUT_FILE" << EOF
        <h4>运行日志:</h4>
        <div class="log-preview">$log_content
$(if [ $(wc -l < "$log_path") -gt 50 ]; then echo "... (日志过长已截断)"; fi)</div>
EOF
    fi

    cat >> "$OUTPUT_FILE" << EOF
    </div>
EOF
done

# 生成 HTML 尾部
cat >> "$OUTPUT_FILE" << EOF
    <div class="footer">
        <p>Powered by Pixelorama Example Collection</p>
        <p>© $(date '+%Y') Orama Interactive</p>
    </div>
</body>
</html>
EOF

echo "报告已生成到: $OUTPUT_FILE"

# 自动打开报告
if [ "$OPEN_AFTER" = true ]; then
    if command -v xdg-open &> /dev/null; then
        xdg-open "$OUTPUT_FILE"
    elif command -v open &> /dev/null; then
        open "$OUTPUT_FILE"
    fi
fi
