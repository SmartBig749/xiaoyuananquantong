#!/bin/bash
# 校园安全通自动答题工具 - 安装/启动脚本 (xiaoyuananquantong)

echo "================================================"
echo "  校园安全通自动答题工具 - 安装 (xiaoyuananquantong)"
echo "================================================"

# 检查 Python3
if ! command -v python3 &> /dev/null; then
    echo "[错误] 未检测到 python3，请先安装 Python 3.8 或更高版本"
    echo "  Ubuntu/Debian: sudo apt install python3"
    echo "  macOS: brew install python3"
    exit 1
fi
echo "[✓] 检测到 $(python3 --version)（零第三方依赖，无需 pip install）"

# 创建必要目录
mkdir -p logs

# 启动服务
echo ""
echo "[启动] http://localhost:8090"
echo "  提示: 平台已启用微信验证，CollegeId/SESSION 请按 README 抓包获取"
echo "  按 Ctrl+C 停止服务"
echo ""

python3 server.py
