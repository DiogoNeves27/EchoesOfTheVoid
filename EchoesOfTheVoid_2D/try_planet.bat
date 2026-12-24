@echo off
rem Goes straight to any planet with a hero strong enough for it. It has a save of its own: yours is not touched.
set GODOT=%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.8-stable_win64.exe
echo  1  Drowned Temple
echo  2  Rime Expanse
echo  3  Sunscar Waste
echo  4  Vanta City
echo  5  Verdant Deep
echo  6  Ember Refinery
echo  7  Pelagia Station
echo  8  Umbra Station
echo  9  Windward Steppe
echo 10  Mellivane
echo 11  Thunder Reach
echo 12  Ossuran
echo 13  The Meridian
echo 14  Vellum
echo 15  Vitrail
echo 16  Nadir
set PLANET=1
set /p PLANET=Which planet, 1 to 16: 
set LEVEL=
set /p LEVEL=Which level (the last one has the tyrant), or just Enter to start from the map: 
start "" "%GODOT%" --path "%~dp0." -s tools/try_planet.gd -- %PLANET% %LEVEL%
