@echo off
chcp 65001 >nul
title MoneyKeep 内网穿透
echo ==========================================
echo   MoneyKeep 内网穿透（cloudflared）
echo ==========================================
echo.
echo 请先启动「启动更新服务.bat」，然后等待下方出现
echo https://xxxx.trycloudflare.com 地址（约 10 秒）
echo.
echo 把该地址填到手机 App「我的-在线更新」即可跨网更新
echo 注意：每次重启地址都会变，需同步更新
echo.
"%~dp0cloudflared.exe" tunnel --url http://127.0.0.1:9036
echo.
pause