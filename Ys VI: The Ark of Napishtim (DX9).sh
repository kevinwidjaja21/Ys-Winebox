#!/bin/bash

# ================================================
# PORTMASTER PREAMBLE
# ================================================
XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

source $controlfolder/control.txt
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

# ================================================
# LOCAL VARIABLES
# ================================================

GAMEDIR="/$directory/windows/ys_6"
EXEC="$GAMEDIR/data/ys6_win_dx9.exe"
EXEC_CONFIG="$GAMEDIR/data/config_dx9.exe"
BASE=$(basename "$EXEC")

SPLASH="/$directory/windows/.winecellar/tools/splash"
LOG="$GAMEDIR/log.txt"

cd "$GAMEDIR"
> "$LOG" && exec > >(tee "$LOG") 2>&1

# ================================================
# WINE RUNNER CONFIG
# ================================================

for dir in "/$directory"/windows/.winecellar/*; do
  if [[ "$dir" == *-x86 ]]; then
    BOX="box86"
    echo "Using wine x86"
    WINE="$dir/bin/wine"
    WINESERVER="$dir/bin/wineserver"
    WINEPREFIX="$HOME/.ys_prefix_x86"
    break
  elif [[ "$dir" == *-hangover ]]; then
    BOX=""
    echo "Using wine hangover and disable box86"
    WINE="$dir/bin/wine"
    WINESERVER="$dir/bin/wineserver"
    WINEPREFIX="$HOME/.ys_prefix_hangover"
    break
  fi
done


if [[ -z "$WINE" ]]; then
  echo "Error: No compatible wine runner is found inside .winecellar"
  exit 1
fi

echo "[LAUNCHER]: Using BOX='$BOX' WINE='$WINE' WINESERVER='$WINESERVER' with WINEPREFIX='$WINEPREFIX'"

# Start wineserver first to speed-up startup
WINE_D3D_CONFIG="renderer=opengl" WINEDLLOVERRIDES="d3d8=n,b;d3d9=n,b" WINEPREFIX="$WINEPREFIX" $BOX $WINESERVER -p

# Start Splash
chmod 777 "$SPLASH"
"$SPLASH" "$GAMEDIR/data/Ys VI Material Collection/EXTRA/WALLPAPER/WP01_L.JPG" 50000 &

# ================================================
# LOCAL SETUP
# ================================================

swapabxy() {
    # Only use sdl_controllerconfig if SDL_GAMECONTROLLERCONFIG is empty
    export SDL_GAMECONTROLLERCONFIG="${SDL_GAMECONTROLLERCONFIG:-$sdl_controllerconfig}"

    if [ -z "$SDL_GAMECONTROLLERCONFIG" ]; then
        echo "[swapabxy]: SDL_GAMECONTROLLERCONFIG is empty, cannot swap"
        return
    fi

    if [ ! -x "$GAMEDIR/tools/swapabxy.py" ]; then
        echo "[swapabxy]: $GAMEDIR/tools/swapabxy.py not executable"
        return
    fi

    # Perform the swap
    export SDL_GAMECONTROLLERCONFIG="$(echo "$SDL_GAMECONTROLLERCONFIG" | "$GAMEDIR/tools/swapabxy.py")"
    echo "[swapabxy]: SDL_GAMECONTROLLERCONFIG after swap: $SDL_GAMECONTROLLERCONFIG"
}

# Swap buttons only if swapabxy.txt exists
if [ -f "$GAMEDIR/tools/swapabxy.txt" ]; then
    swapabxy
fi

# ================================================
# RUN GAME
# ================================================

# Run GP to Keyboard mapper in background
$GPTOKEYB2 "$BASE" -c "$GAMEDIR/ys6.ini" &

# Launch config first
WINE_D3D_CONFIG="renderer=opengl" WINEDLLOVERRIDES="d3d8=n,b;d3d9=n,b" BOX64_DYNAREC_BIGBLOCK=3 BOX64_DYNAREC_FORWARD=512 BOX86_DYNAREC_BIGBLOCK=2 BOX86_DYNAREC_FORWARD=512 WINEPREFIX="$WINEPREFIX" $BOX $WINE "$EXEC_CONFIG"

# Launch game
WINE_D3D_CONFIG="renderer=opengl" WINEDLLOVERRIDES="d3d8=n,b;d3d9=n,b" BOX64_DYNAREC_BIGBLOCK=3 BOX64_DYNAREC_FORWARD=512 BOX86_DYNAREC_BIGBLOCK=2 BOX86_DYNAREC_FORWARD=512 WINEPREFIX="$WINEPREFIX" $BOX $WINE "$EXEC"


# Kill processes
WINEPREFIX="$WINEPREFIX" $BOX $WINESERVER -k
pm_finish
