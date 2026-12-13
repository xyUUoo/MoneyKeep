@echo off
chcp 65001 >nul
title MoneyKeep 更新服务
echo ==========================================
echo   MoneyKeep 更新服务启动（端口 9036）
echo ==========================================
echo.
echo [1/2] 启动更新服务（update.json + moneykeep.apk 下载）...
start /min "MoneyKeepUpdate" python "%~dp0update_server.py"
echo [2/2] 已后台运行，手机端在 App「我的-在线更新」填地址：
echo.
echo   局域网:   http://<本机IP>:9036
echo   穿透:     先运行「启动内网穿透.bat」再填 trycloudflare 地址
echo.
timeout /t 3 >nul
exit