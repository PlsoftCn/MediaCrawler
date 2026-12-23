@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
cd /d "%~dp0"
title MediaCrawler 启动器 - 学习研究用途

:menu
cls
echo ============================================================
echo  MediaCrawler 启动器
echo  目录: %CD%
echo  仅供个人学习与技术研究，请勿用于商业或非法用途
echo ============================================================
echo.
echo   [1] 安装 / 同步 Python 依赖      (uv sync)
echo   [2] 运行爬虫 - 关键词搜索模式
echo   [3] 运行爬虫 - 指定帖子 ID 详情模式
echo   [4] 打开 WebUI 可视化界面        (API 8080 + 前端 5173)
echo   [5] 环境自检 (uv / Node / Chrome 调试端口)
echo   [6] 查看 main.py 参数帮助
echo   [7] 生成/更新 .env 配置文件
echo   [0] 退出
echo.
set /p choice=请输入编号后回车: 

if "%choice%"=="1" goto sync_deps
if "%choice%"=="2" goto run_search
if "%choice%"=="3" goto run_detail
if "%choice%"=="4" goto run_webui
if "%choice%"=="5" goto check_env
if "%choice%"=="6" goto show_help
if "%choice%"=="7" goto make_env
if "%choice%"=="0" exit /b 0
goto menu

:sync_deps
echo.
echo ---- uv sync（首次会按 .python-version 自动装 Python 3.11）----
call uv sync
echo.
pause
goto menu

:choose_platform
echo.
echo  平台代码: xhs=小红书  dy=抖音  ks=快手  bili=B站  wb=微博  tieba=贴吧  zhihu=知乎
set /p plat=请输入平台代码（直接回车默认 xhs）: 
if "!plat!"=="" set plat=xhs
goto :eof

:run_search
call :choose_platform
echo.
echo ---- 运行: uv run main.py --platform !plat! --lt qrcode --type search ----
call uv run main.py --platform !plat! --lt qrcode --type search
echo.
pause
goto menu

:run_detail
call :choose_platform
set /p pid=请输入帖子/视频 ID: 
echo.
echo ---- 运行: uv run main.py --platform !plat! --lt qrcode --type detail --specified_id !pid! ----
call uv run main.py --platform !plat! --lt qrcode --type detail --specified_id !pid!
echo.
pause
goto menu

:run_webui
echo.
echo ---- 启动后端 API（新窗口，端口 8080）----
start "MediaCrawler API" cmd /k "chcp 65001 >nul && uv run uvicorn api.main:app --port 8080 --reload"
echo 等待后端就绪...
timeout /t 8 >nul
echo.
echo ---- 启动前端 WebUI（新窗口，端口 5173）----
if exist "webui\node_modules" (
  start "MediaCrawler WebUI" cmd /k "chcp 65001 >nul && cd /d ""%CD%\webui"" && npm run dev"
) else (
  start "MediaCrawler WebUI" cmd /k "chcp 65001 >nul && cd /d ""%CD%\webui"" && npm install && npm run dev"
)
echo.
echo 前端就绪后浏览器访问: http://localhost:5173/
echo 后端接口文档: http://localhost:8080/docs
echo 关闭这两个窗口即可停止服务。
echo.
pause
goto menu

:check_env
echo.
echo ---- uv ---- & call uv --version
echo ---- Python ---- & call uv run python --version
echo ---- Node ---- & node --version 2>nul || echo   未找到 Node（抖音、知乎相关功能需要 Node.js ^>= 16）
echo ---- Chrome 远程调试端口 9222 ---- 
curl.exe -s -o NUL -w "  127.0.0.1:9222 -> HTTP %%{http_code}\n" --max-time 4 http://127.0.0.1:9222/json/version 2>nul || echo   未开启：请在 Chrome 打开 chrome://inspect/#remote-debugging 并勾选 Allow remote debugging
echo.
echo 提示: 默认 ENABLE_CDP_MODE = True，需要 Chrome ^>= 144 且开启上述调试开关。
pause
goto menu

:show_help
echo.
call uv run main.py --help
echo.
pause
goto menu

:make_env
if exist ".env" (
  echo .env 已存在，不覆盖。
) else (
  copy /y ".env.example" ".env" >nul && echo 已由 .env.example 生成 .env （数据库/代理等密钥请按需填写，纯本地 CSV/JSON 存储可留空）
)
echo.
pause
goto menu
