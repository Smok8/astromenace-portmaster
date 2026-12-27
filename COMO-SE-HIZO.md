# AstroMenace a PortMaster — cómo se ha hecho (POC v1, 2026-12-26)

## Qué es

AstroMenace 1.4.3 (Viewizard), shmup espacial 3D/2D con 15 misiones y taller
de mejora de nave. SDL2 + OpenGL clásico + OpenAL/ALUT + Vorbis + FreeType.
Código GPL-3.0; datos GPL-3.0 / CC BY-SA 4.0 (modelos); fuentes OFL-1.1.
Fuente: github.com/viewizard/astromenace, commit bbdb3ac (2026-08-06),
clon shallow. Verificado que NO está en PortMaster (ports.json de
PortsMaster-Info el 2026-12-26: sin astromenace; los «menace» son otros).

## Compilación aarch64 (Oracle ARM nativo)

- Sin instalar nada en el sistema: `apt-get download` de debs arm64
  (cmake, libsdl2-dev, libopenal-dev, libalut-dev, libogg/vorbis-dev,
  libfreetype-dev, libgl/glu-dev + runtimes) extraídos con `dpkg-deb -x`
  en `~/astromenace-build/sysroot`, directorio propio.
- CMake Release con CMAKE_PREFIX_PATH al sysroot. Fallos por el camino:
  1. `$SYS` expandido al crear el script por heredoc → rutas vacías.
     Script escrito en local y subido por scp.
  2. Enlace: referencias SDL2 a pulse/alsa → `-Wl,--allow-shlib-undefined`.
  3. freetype estática `.a` preferida por CMake (inflate/png/brotli sin
     resolver) → borrar las `.a` del sysroot (norma Bitfighter) y bajar
     runtimes libfreetype6/zlib1g/libpng16/libbrotli1.
  4. El post-build ejecuta el binario para empaquetar `gamedata.vfs`:
     faltaban runtimes de SDL2/OpenGL en el sysroot (asound, pulse,
     sndio, OpenGL…), bajados en bucle según el error de carga.
- Binario ELF aarch64 stripped 1,4 MB. Enlaza SDL2 y GL del firmware;
  se incluyen en el paquete GLU, OpenAL, ALUT, Ogg/Vorbis (libs.aarch64).
- Gráfica en consola: OpenGL clásico vía gl4es incluido (mismo patrón
  Extreme Tux Racer/AssaultCube probado en RG40XX H), LIBGL_ES=2,
  helper libgl de PortMaster si existe. GLSL120/shadowmap desactivados
  en la semilla (pipeline fijo, sin shaders propios que auditar).

## Parches (sobre upstream, en src/)

1. `config.h`: MenuLanguage=4 (es; el CSV trae es/tr además de
   de/en/pl/ru, la voz queda en inglés), 640×480, MaxPointLights=1,
   JoystickPrimary=5 (B físico), JoystickSecondary=4 (A físico).
2. `main.cpp` VideoConfig: forzar 640×480 fullscreen (si no, el primer
   arranque coge el modo mayor del display, 1280×800 en la prueba).
3. `main.cpp` joystick: una sola fuente, índices crudos H700
   (A=4 B=5 Y=6 X=7 Select=10 Start=11) con log de cada pulsación.
   Upstream cualquier botón era clic izquierdo; ahora en menús
   A=clic/confirmar, B=atrás (Esc), Start=Enter; en partida
   Start=pausa (Esc), Select+Start=diálogo salir. Cruceta (hat) →
   flechas de teclado para el foco. El stick izquierdo ya movía el
   cursor (emulación de ratón upstream) y la nave sigue al cursor.
4. `menu.cpp`: nombre de perfil sembrado «SMOK» al entrar a perfiles
   (crear perfil exigía teclear; sin teclado en consola).

## Datos reducidos para Mali/1 GB y tamaño

- 24 texturas TGA >512 reducidas a máx 512 y 19 de modelos a máx 256
  (LANCZOS). Voces de/de/ru/pl sustituidas por silencio de 0,1 s
  (la lista de archivos del VFS es fija en fs2vfs.cpp; borrarlos
  aborta el empaquetado). VFS reempaquetado con el propio binario
  `--pack --rawdata=...`: 111 MB → 82 MB, zip final 47,7 MB
  (bajo el límite de 50 MB del bot).
- Semilla config.xml (solo si no existe): español, 640×480, efectos
  mínimos (VisualEffectsQuality=2), ShadowMap=0, MSAA/CSAA=0,
  anisotropía 1, MaxPointLights=1. HOME dentro del port.

## Pruebas (Oracle, llvmpipe — NO prueba la Mali)

- Xvfb 640×480 + Mesa llvmpipe, audio dummy/null, mando falso por
  LD_PRELOAD (fakejoy.c: joystick virtual SDL + inyección de eventos
  por guion + captura PPM en SDL_GL_SwapWindow).
- Verificado: arranque, VFS reducido carga, menú principal en español
  a 640×480 (captura), stick mueve cursor, cruceta foco, B en menú
  principal abre diálogo de salida, A sobre INICIAR JUEGO entra a
  perfiles de piloto en español con nombre SMOK sembrado, Start=Enter.
- No probado: partida real y taller completos con mando (la navegación
  por cursor está verificada en menú/perfiles), fps/memoria en Mali,
  audio OpenAL en Knulli, ROCKNIX, HDMI.

## Entrega

- `astromenace-portmaster-v1.zip`: 47.692.426 bytes,
  MD5 fa110a78614e8e2a9a385d481ac22933,
  SHA-256 e681965b43aee3e23467c92840a5d0ae29c21ad2f5c5be62385d3fbe08d6f48d.
  Validador autoinstall OK, port.json versión 4, portada (menú real
  capturado en la prueba) y screenshot de gameplay oficial.
- Sin publicar en canal ni GitHub hasta veredicto en hardware.

## v2 (2026-12-27): no arrancaba en Knulli — libOpenGL y libsndio

Se probó la v1 en RG40XX H/Knulli: launcher y semilla OK, pero
exit 127, «error while loading shared libraries: libOpenGL.so.0».
El ldd de su log marcaba dos «not found»: libOpenGL.so.0 y
libsndio.so.7. Causa: no era el binario (enlaza libGL.so.1, que da
gl4es), sino dependencias transitivas de las libs empaquetadas de
Ubuntu: libGLU.so.1 pide libOpenGL.so.0 (GLVND) y libopenal.so.1
pide libsndio.so.7. En el Oracle resolvían del sistema/sysroot y la
prueba no lo cazó.

Arreglo v2, sin recompilar:
- `libs.aarch64/libOpenGL.so.0`: copia del libGL.so.1 de gl4es.
  Verificado con nm que los 33 símbolos gl* que libGLU necesita
  están todos en gl4es.
- `libs.aarch64/libsndio.so.7`: stub propio (sndio-stub.c, 9
  símbolos sio_*, sio_open devuelve NULL). La real arrastraría
  libbsd.so.0, dudosa en Knulli; OpenAL va forzado a ALSA
  (ALSOFT_DRIVERS=alsa), el backend sndio nunca se usa.
- Resto de DT_NEEDED revisado con readelf en binario y libs: solo
  quedan del firmware SDL2, freetype, z, stdc++/m/gcc_s/c, que el
  log  ya resolvía.

Prueba Oracle: `env -i LD_LIBRARY_PATH=gl4es:libs ldd` resuelve
libOpenGL.so.0 y libsndio.so.7 desde el paquete (único «not found»,
SDL2, que en Oracle no está en el sistema y en Knulli sí, según su
log). El binario carga gl4es/GLES y el VFS; no se pudo repetir la
captura de menú porque el Xvfb del Oracle perdió xkbcomp
(/usr/bin/xkbcomp ausente), pero el binario es el mismo de la v1,
cuyo menú ya se verificó con mando falso. Pendiente: arranque,
fps/Mali, audio y taller en la RG40XX H ; ROCKNIX.

## v3 (2026-12-27): segfault de la v2 — gl4es duplicado

Se probó la v2 en RG40XX H/Knulli: todas las librerías resolvían
pero segfault inmediato (exit 139) sin salida del juego. Causa
probable: `libOpenGL.so.0` de la v2 era COPIA de `libGL.so.1` de gl4es;
el loader cargaba dos instancias separadas de gl4es (una como libGL
para el binario/SDL y otra como libOpenGL para libGLU) con estado
global duplicado → segfault al inicializar.

Arreglo v3, sin recompilar y sin patchelf (no disponible): parche
binario en la cadena DT_NEEDED de `libs.aarch64/libGLU.so.1`,
`libOpenGL.so.0` → `libGL.so.1` (misma longitud de archivo, relleno
con NUL; único uso de la cadena, verificado). Equivalente a
`patchelf --replace-needed libOpenGL.so.0 libGL.so.1`. Verificado
con nm que los 33 símbolos gl* que libGLU necesita están en gl4es.
Retirada la copia `libOpenGL.so.0` del paquete y el launcher la borra
si quedó de la v2 instalada encima. Launcher con más diagnóstico en
log.txt: LD_LIBRARY_PATH, SDL_VIDEO_GL/EGL_DRIVER, env gl4es,
listado de libs y /dev/dri.

Pruebas Oracle: `env -i` con LD_LIBRARY_PATH solo del paquete resuelve
todo salvo SDL2/freetype (firmware en Knulli); ldd muestra una sola
libGL.so.1 (gl4es) y libGLU ya sin libOpenGL. Arranque SDL dummy:
gl4es inicializa una sola vez, VFS abre, idiomas/config/OpenAL OK,
falla solo al crear ventana OpenGL en driver dummy (esperado).
Xvfb del Oracle sigue roto (xkbcomp/keymap) pese a PATH/-xkbdir, sin
captura de menú; llvmpipe no probaría la Mali en todo caso.
Paquete v3: 47.783.774 bytes (sin la copia), validador OK,
port.json versión 4. Pendiente: arranque/fps/audio/taller en la
RG40XX H ; ROCKNIX sin probar.

## v4 (2026-12-27): segfault tras la carga, al entrar al menú

Se probó la v3: arranca en la Mali-G31, barra de carga completa
(176 texturas creadas) y segfault 139 creando texturas del menú.
Hipótesis: (a) gl4es expone glTexStorage2D (GL 4.2) sobre GLES2 y el
juego lo usa para toda textura con mipmap porque Initialize_OpenGL_4_2
solo comprueba que el puntero no sea nulo; (b) presión de memoria
1 GB; (c) mipmaps NPOT no admitidos en GLES2.

Cambios v4 (autorizados  tras aviso automático):
- Recompilado en Oracle con parche en gl_texture.cpp: fuera la ruta
  glTexStorage2D (ruta clásica glTexImage2D), mipmaps solo en
  texturas POT, NPOT con filtro lineal y clamp.
- Texturas reducidas a máx 256 (51 archivos), normalmaps e illum a
  máx 64 (sin GLSL120 no se usan). VFS 82 -> 66 MB, zip 47,8 -> 40 MB.
- Launcher: LIBGL_BATCH=0 por defecto (AM_LIBGL_BATCH para probar),
  meminfo antes/después en log.txt.
- Prueba Oracle SDL dummy con ulimit -v 900 MB: VFS abre, idiomas y
  config OK, falla solo al crear ventana GL en dummy (esperado).
  Xvfb sigue roto; llvmpipe no prueba la Mali.
- Paquete v4: validador OK, port.json versión 4. Pendiente: menú,
  fps, audio y taller en RG40XX H; ROCKNIX sin probar.

## v5 (2026-12-27): menú deformado y Aceptar en diálogo

Se probó la v4: arranca, menú en español, salida limpia (exit 0,
MemAvailable ~590 MB, no era OOM), pero botones/logo deformados y
Aceptar al salir de partida no respondía.

Causas:
- Deformación: vw_Draw2D usa SrcRect en píxeles originales
  (button384: 384x64, logo 863x128) y UV = SrcRect/tamaño real de la
  textura. Reducir texturas 2D (v4 a 256, incluso v1 logo/botón a 512)
  da UV >1 y estira. Arreglo: texturas 2D (menu/game/lang/loading/gfx)
  originales sin reducir; solo 3D reducido (skybox máx 512 como v1,
  modelos máx 256, normal/illum 64). VFS 89 MB, zip 50,6 MB.
- NPOT: vw_SetTextureFiltering sobrescribía el filtro lineal/clamp
  del parche v4 con mipmap; reaplicado tras el ajuste general.
- Aceptar: en MenuStatus GAME el botón A no se mapeaba a clic, y el
  diálogo de pausa/salida vive en GAME. Ahora si hay diálogo o menú
  de pausa (GameContentTransp>0), A=clic, B=Escape, Start=Enter.

Pruebas: compilado y VFS empaquetado en Oracle; arranque SDL dummy
carga VFS/idiomas/config y falla solo al crear ventana GL (esperado).
Xvfb del Oracle sigue roto (libXfont2), sin regresión mando falso
nueva; la lógica del diálogo queda pendiente de hardware.
Validador OK, port.json v4.

## v5 confirmada y publicación (2026-12-27)

Se probó la v5 en RG40XX H/Knulli: «de luxe funciona aunque
acepta con b, no es problema. Ahora sí sale bien al menú». Log:
salida limpia exit 0, MemAvailable ~585 MB tras jugar. Se publica
la v5 tal cual probada (zip 50.581.869 bytes, MD5
7b6d5f223d917fb8e7644e7a0871c3b7) en canal y GitHub con
COMO-SE-JUEGA.md.

Mejoras 3D: la semilla lleva VisualEffectsQuality=2 (mínimo,
valor inverso: 0 = todos los efectos), UseGLSL120=off,
ShadowMap=0, MSAA/CSAA=0, MaxPointLights=1. Con ~585 MB libres
hay margen de memoria, pero GLSL120/shadowmap/MSAA no están
probados en la Mali-G31 vía gl4es y no se activan por defecto.
La calidad de efectos sí es editable por el usuario en
Opciones -> Avanzadas o en config.xml (VisualEffectsQuality
1 o 0), documentado en COMO-SE-JUEGA.md; si hay tirones, volver
a 2. ROCKNIX sigue sin probar.
