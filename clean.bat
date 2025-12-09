@echo off
setlocal enabledelayedexpansion

echo Cleaning Temp folder at %date% %time%

set "TEMP_PATH=C:\Users\PC-QT\AppData\Local\Temp"

if not exist "%TEMP_PATH%" (
    echo ERROR: Temp folder not found!
    exit /b 1
)

:: Đếm trước khi xóa
for /f "tokens=1,3" %%A in ('dir "%TEMP_PATH%" /a /s ^| find "File(s)"') do (
    set files_before=%%A
    set size_before=%%B
)

:: Xóa tất cả nội dung sử dụng multiple methods
echo Step 1: Deleting files...
del /q /f /s "%TEMP_PATH%\*.*" >nul 2>&1

echo Step 2: Deleting folders...
for /d %%i in ("%TEMP_PATH%\*") do (
    rd /s /q "%%i" >nul 2>&1 || echo Skipped: %%i
)

:: Sử dụng robocopy để dọn sạch hoàn toàn
echo Step 3: Final cleanup with Robocopy...
robocopy "%TEMP_PATH%" "%TEMP_PATH%" /purge /mir /njh /njs /ndl /nc /ns >nul 2>&1

:: Đếm sau khi xóa
for /f "tokens=1" %%A in ('dir "%TEMP_PATH%" /a /s 2^>nul ^| find "File(s)"') do set files_after=%%A
set files_after=%files_after:0=0%

set /a files_deleted=%files_before:-%files_after%

echo Cleanup completed: %files_deleted% files deleted
echo [%date% %time%] Deleted %files_deleted% files >> "%~dp0clean_temp.log"