@echo off
chcp 65001 >nul
title 更新命令手册
cd /d %~dp0

where git >nul 2>nul
if errorlevel 1 (
    echo [错误] 没找到 Git，请先安装：https://git-scm.com/download/win
    echo 装完再双击这个脚本。
    pause
    exit /b 1
)

echo 更新前请确认加速器已打开（GitHub 需要加速器才能连）。
echo.

if exist "network-command-handbook\.git" (
    echo 正在更新已有文档...
    cd network-command-handbook
    git pull
) else if exist ".git" (
    echo 正在更新已有文档...
    git pull
) else (
    echo 第一次使用，正在下载文档...
    git clone https://github.com/ya-shua/network-command-handbook.git
)

echo.
if errorlevel 1 (
    echo [失败] 更新没成功，多半是加速器没开或网络问题，开好加速器再双击一次。
) else (
    echo [完成] 文档已是最新版，在 network-command-handbook 文件夹里，关加速器也能离线看。
)
pause
