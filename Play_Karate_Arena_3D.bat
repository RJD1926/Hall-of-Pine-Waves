@echo off
title KARATE ARENA 3D Launcher
echo Starting KARATE ARENA 3D...
set GODOT="%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.8-stable_win64.exe"
if exist %GODOT% (
  start "" %GODOT% --path "d:\game"
) else (
  echo Godot 4.8 not found at expected path.
  pause
)
