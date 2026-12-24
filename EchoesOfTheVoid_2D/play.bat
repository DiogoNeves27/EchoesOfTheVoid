@echo off
rem Plays Echoes of the Void (2D). Needs Godot 4.8. WASD or arrows move, weapons attack by themselves, Esc pauses.
set GODOT=%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.8-stable_win64.exe
start "" "%GODOT%" --path "%~dp0."
