@echo off
rem Запуск Campus Events в браузере: двойной клик по файлу
rem Пересобрать после изменений в коде: run_web.bat rebuild
chcp 65001 >nul
cd /d "%~dp0"
if "%1"=="rebuild" if exist build\web rmdir /s /q build\web
if not exist build\web\index.html call flutter build web --release --no-web-resources-cdn
start "" http://localhost:5000
call dart run tool/serve.dart 5000
pause
