#!/bin/bash
# Mattermost 部署初始化腳本

set -e

echo "========================================"
echo "Mattermost 正式部署初始化"
echo "預設語言：繁體中文"
echo "========================================"

# 檢查 .env 是否存在
if [ ! -f ".env" ]; then
    echo "⏳ 建立 .env 設定檔..."
    cp env.example .env
    echo "⚠️  請先修改 .env 檔案，設定你的域名和密碼！"
    echo "   nano .env"
    exit 1
fi

# 建立資料目錄
echo "⏳ 建立資料目錄..."
mkdir -p volumes/postgres/data volumes/postgres/run
mkdir -p volumes/mattermost/config
mkdir -p volumes/mattermost/data
mkdir -p volumes/mattermost/logs
mkdir -p volumes/mattermost/plugins
mkdir -p volumes/mattermost/client-plugins
mkdir -p volumes/mattermost/bleve-indexes

# 設定權限（Mattermost 容器內部使用 UID 2000）
echo "⏳ 設定檔案權限..."
sudo chown -R 2000:2000 volumes/mattermost 2>/dev/null || chown -R 2000:2000 volumes/mattermost 2>/dev/null || echo "   權限設定可能需要 sudo"

# 檢查 Docker
echo "⏳ 檢查 Docker..."
if ! command -v docker &> /dev/null; then
    echo "❌ Docker 未安裝，請先安裝 Docker 和 Docker Compose"
    exit 1
fi

if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
    echo "❌ Docker Compose 未安裝"
    exit 1
fi

echo "✅ 初始化完成！"
echo ""
echo "下一步："
echo "   1. 確認 .env 設定正確"
echo "   2. 執行：docker compose up -d"
echo "   3. 等待 30-60 秒"
echo "   4. 瀏覽器打開你的網址"
echo ""
