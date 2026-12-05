#!/bin/bash

# 天津数据产权登记服务平台启动脚本

echo "🚀 启动天津数据产权登记服务平台..."

# 检查Node.js
if ! command -v node &> /dev/null; then
    echo "❌ 错误: Node.js 未安装"
    exit 1
fi

echo "✅ Node.js 版本: $(node --version)"

# 安装依赖
echo "📦 安装后端依赖..."
cd backend
if [ ! -d "node_modules" ]; then
    npm ci || exit 1
fi

# 初始化数据库
echo "🗄️ 初始化数据库..."
if [ ! -f "data/tj_data_property.db" ]; then
    node scripts/initDatabase.js
else
    echo "   数据库已存在，跳过初始化"
fi

cd ..
node deploy/build-client.js && exec node backend/server.js
