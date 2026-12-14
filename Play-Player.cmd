@echo off
setlocal
set "PROJECT=%~dp0game"
set "ENGINE="
if defined GODOT if exist "%GODOT%" set "ENGINE=%GODOT%"
if not defined ENGINE if exist "%USERPROFILE%\Downloads\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64.exe" set "ENGINE=%USERPROFILE%\Downloads\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64.exe"
if not defined ENGINE if exist "%USERPROFILE%\Downloads\Godot_v4.6.3-stable_win64.exe" if not exist "%USERPROFILE%\Downloads\Godot_v4.6.3-stable_win64.exe\" set "ENGINE=%USERPROFILE%\Downloads\Godot_v4.6.3-stable_win64.exe"
if not defined ENGINE for /f "delims=" %%G in ('where godot.exe 2^>nul') do if not defined ENGINE set "ENGINE=%%G"
if not defined ENGINE (
    echo Godot 4.6 or later was not found. Set GODOT to the full path to godot.exe.
    pause
    exit /b 1
)

if /i "%~1"=="--editor" (
    start "" "%ENGINE%" --path "%PROJECT%" --editor res://feel/arena.tscn
    exit /b
)

if not exist "%PROJECT%\.godot\imported\side_motion.png-*.ctex" goto import
if not exist "%PROJECT%\.godot\imported\side_action.png-*.ctex" goto import
if not exist "%PROJECT%\.godot\imported\snd_hurt1.wav-*.sample" goto import
if not exist "%PROJECT%\.godot\imported\wind.ogg-*.oggvorbisstr" goto import
goto play

:import
start "" /wait "%ENGINE%" --headless --path "%PROJECT%" --editor --import --quit
if errorlevel 1 (
    echo Godot could not import the project.
    pause
    exit /b 1
)

:play
start "" "%ENGINE%" --path "%PROJECT%" res://feel/arena.tscn
