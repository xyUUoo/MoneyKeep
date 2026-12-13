@echo off
title MoneyKeep 插件链接修复
echo ============================================
echo   MoneyKeep Flutter 插件链接一键修复
echo   原理：用 Junction(目录联接) 替代 Symlink
echo         Symlink 需要管理员/开发者模式权限
echo         Junction 不需要权限，可正常构建
echo ============================================
echo.

rem ---- 定位 app 目录：脚本在项目根，app 在子目录；直接放 app 内则用脚本目录 ----
set "APP_DIR=%~dp0app"
if not exist "%APP_DIR%\.flutter-plugins-dependencies" (
  set "APP_DIR=%~dp0"
)
if not exist "%APP_DIR%\.flutter-plugins-dependencies" (
  echo [错误] 未找到 .flutter-plugins-dependencies
  echo 请先在该目录执行过 flutter pub get 再运行本脚本。
  goto :end
)

echo 插件清单: %APP_DIR%\.flutter-plugins-dependencies
echo 正在重建链接...

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ErrorActionPreference='Stop';" ^
  "$jsonPath='%APP_DIR%\.flutter-plugins-dependencies';" ^
  "$j=Get-Content $jsonPath -Raw | ConvertFrom-Json;" ^
  "$linkDir='%APP_DIR%\windows\flutter\ephemeral\.plugin_symlinks';" ^
  "if (Test-Path $linkDir) { Remove-Item $linkDir -Recurse -Force };" ^
  "New-Item -ItemType Directory -Path $linkDir -Force | Out-Null;" ^
  "$ok=0; $bad=@();" ^
  "foreach ($p in $j.plugins.windows) { if ($p.path -and (Test-Path $p.path)) { New-Item -ItemType Junction -Path (Join-Path $linkDir $p.name) -Target $p.path | Out-Null; $ok++ } else { $bad += $p.name } };" ^
  "Write-Host ('已创建 ' + $ok + '/' + $j.plugins.windows.Count + ' 个插件链接');" ^
  "if ($bad.Count -gt 0) { Write-Host ('以下插件路径缺失: ' + ($bad -join ', ')); exit 1 }"

if errorlevel 1 (
  echo.
  echo [警告] 部分插件链接未创建，请检查上面的缺失列表。
) else (
  echo.
  echo [成功] 全部插件链接已重建，现在可以执行 flutter build 了。
)

:end
echo.
pause
