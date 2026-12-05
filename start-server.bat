@echo off
chcp 65001 >nul

:: 天津数据产权登记服务平台启动脚本 (Windows)

echo 🚀 启动天津数据产权登记服务平台...

:: 检查Node.js
node --version >nul 2>&1
if errorlevel 1 (
    echo ❌ 错误: Node.js 未安装
    exit /b 1
)

echo ✅ Node.js 已安装

:: 安装依赖
echo 📦 检查后端依赖...
cd backend
if not exist "node_modules" (
    call npm ci || exit /b 1
)

:: 初始化数据库
echo 🗄️ 初始化数据库...
if not exist "data\tj_data_property.db" (
    node scripts\initDatabase.js
) else (
    echo    数据库已存在，跳过初始化
)

cd ..
node deploy\build-client.js && node backend\server.js
