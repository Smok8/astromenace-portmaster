#!/bin/bash
# AstroMenace 1.4.3+ para PortMaster (porter: Smok)
# SDL2 KMSDRM + gl4es (OpenGL clasico sobre GLES), 640x480, mando nativo.
# Stick izq cursor/nave, A confirmar/disparo secundario, B atras/disparo
# principal, cruceta foco, Start pausa, Select+Start salir (dialogo).
XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
if [ -d "/opt/system/Tools/PortMaster/" ]; then controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then controlfolder="$XDG_DATA_HOME/PortMaster"
else controlfolder="/roms/ports/PortMaster"; fi
if [ -f "$controlfolder/control.txt" ]; then
  source "$controlfolder/control.txt"
  [ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
  type get_controls >/dev/null 2>&1 && get_controls
fi
DEVICE_ARCH=${DEVICE_ARCH:-aarch64}
BINARY="astromenace.${DEVICE_ARCH}"
SCRIPTDIR="$(cd "$(dirname "$0")" 2>/dev/null && pwd)"
CANDIDATES=""
[ -n "$directory" ] && CANDIDATES="$CANDIDATES /${directory#/}/ports/astromenace"
[ -n "$SCRIPTDIR" ] && CANDIDATES="$CANDIDATES $SCRIPTDIR/astromenace $SCRIPTDIR"
CANDIDATES="$CANDIDATES /userdata/roms/ports/astromenace /roms/ports/astromenace /storage/roms/ports/astromenace"
GAMEDIR=""
for d in $CANDIDATES; do
  if [ -f "$d/$BINARY" ]; then GAMEDIR="$d"; break; fi
  if [ -f "$d/astromenace/$BINARY" ]; then GAMEDIR="$d/astromenace"; break; fi
done
if [ -n "$GAMEDIR" ]; then LOGFILE="$GAMEDIR/log.txt"; else LOGFILE="/tmp/astromenace-log.txt"; fi
: > "$LOGFILE" 2>/dev/null || LOGFILE="/tmp/astromenace-log.txt"
exec >>"$LOGFILE" 2>&1
echo "=== AstroMenace PortMaster launcher (Smok) ==="
echo "date: $(date) script: $0 CFW: ${CFW_NAME:-<unset>} arch: $DEVICE_ARCH"
echo "GAMEDIR: ${GAMEDIR:-<not found>}"
if [ -z "$GAMEDIR" ]; then echo "ERROR: $BINARY not found"; exit 1; fi
cd "$GAMEDIR" || exit 1
chmod +x "./$BINARY" 2>/dev/null
export HOME="$GAMEDIR/home"
export XDG_CONFIG_HOME="$GAMEDIR/home/.config"
mkdir -p "$HOME" "$XDG_CONFIG_HOME/astromenace"
# Semilla config solo si no existe: espanol, 640x480, efectos minimos.
# Tus cambios en el menu se guardan en home/.config/astromenace/config.xml
if [ ! -f "$XDG_CONFIG_HOME/astromenace/config.xml" ] && [ -f "$GAMEDIR/config-seed.xml" ]; then
  cp "$GAMEDIR/config-seed.xml" "$XDG_CONFIG_HOME/astromenace/config.xml"
  echo "config.xml sembrado (es, 640x480, efectos minimos)"
fi
export LD_LIBRARY_PATH="$GAMEDIR/libs.$DEVICE_ARCH:$LD_LIBRARY_PATH"
[ -n "$sdl_controllerconfig" ] && export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
if [ -f "${controlfolder}/libgl_${CFW_NAME}.txt" ]; then
  source "${controlfolder}/libgl_${CFW_NAME}.txt"
elif [ -f "${controlfolder}/libgl_default.txt" ]; then
  source "${controlfolder}/libgl_default.txt"
else
  export LD_LIBRARY_PATH="$GAMEDIR/gl4es.$DEVICE_ARCH:$LD_LIBRARY_PATH"
fi
export SDL_VIDEO_GL_DRIVER="$GAMEDIR/gl4es.$DEVICE_ARCH/libGL.so.1"
export SDL_VIDEO_EGL_DRIVER="$GAMEDIR/gl4es.$DEVICE_ARCH/libEGL.so.1"
export LIBGL_ES=2 LIBGL_VSYNC=1 LIBGL_BATCH=${AM_LIBGL_BATCH:-0} LIBGL_NOERROR=1 LIBGL_FASTMATH=1 LIBGL_NOBANNER=0
export LIBGL_FPS=${AM_LIBGL_FPS:-1}
unset LIBGL_FB LIBGL_NOVAOCACHE LIBGL_USEVBO LIBGL_GL LIBGL_VERSION
unset SDL_NOMOUSE
# OpenAL: driver ALSA del firmware; si falla, el juego sigue sin audio.
export ALSOFT_DRIVERS=${AM_ALSOFT_DRIVERS:-alsa}
# v3: retirar la copia libOpenGL.so.0 de la v2 (duplicaba gl4es y segfault).
# libGLU parcheada pide libGL.so.1 directamente; la copia ya no se usa.
rm -f "$GAMEDIR/libs.$DEVICE_ARCH/libOpenGL.so.0"
echo "SDL_VIDEODRIVER: ${SDL_VIDEODRIVER:-<unset>} ALSOFT_DRIVERS: $ALSOFT_DRIVERS"
echo "LD_LIBRARY_PATH: $LD_LIBRARY_PATH"
echo "SDL_VIDEO_GL_DRIVER: $SDL_VIDEO_GL_DRIVER SDL_VIDEO_EGL_DRIVER: $SDL_VIDEO_EGL_DRIVER"
echo "gl4es env: LIBGL_ES=$LIBGL_ES LIBGL_VSYNC=$LIBGL_VSYNC LIBGL_BATCH=$LIBGL_BATCH LIBGL_NOERROR=$LIBGL_NOERROR LIBGL_FASTMATH=$LIBGL_FASTMATH LIBGL_FPS=$LIBGL_FPS"
echo "--- libs.$DEVICE_ARCH ---"; ls -l "$GAMEDIR/libs.$DEVICE_ARCH" "$GAMEDIR/gl4es.$DEVICE_ARCH" 2>&1
echo "--- /dev/dri ---"; ls -l /dev/dri 2>&1
echo "--- ldd $BINARY ---"; ldd "./$BINARY" 2>&1
for gov in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do
  [ -w "$gov" ] && echo performance > "$gov" 2>/dev/null
done
echo "--- meminfo antes ---"; grep -E "MemTotal|MemFree|MemAvailable|SwapTotal|SwapFree" /proc/meminfo 2>&1
echo "--- launching ---"
"./$BINARY" "$@"
code=$?; echo "AstroMenace exited with code $code"; echo "--- meminfo despues ---"; grep -E "MemFree|MemAvailable" /proc/meminfo 2>&1
