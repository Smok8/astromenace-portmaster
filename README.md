# 🚀 AstroMenace para PortMaster

Shmup espacial 3D de **Viewizard**: 15 misiones de campaña y un taller
entre misión y misión donde montas tu nave a tu gusto —armas, casco,
motor, reactor, escudos— antes de volver al lío. Menús en español,
juego completo incluido, probado en RG40XX H con Knulli.

| Portada | Menú en español | En partida |
|---|---|---|
| [![Portada](images/cover.png)](images/cover.png) | [![Menú](images/menu.png)](images/menu.png) | [![Partida](images/gameplay.png)](images/gameplay.png) |

Capturas del propio port (menú capturado en la prueba, partida del
material oficial de Viewizard).

## 📥 Descarga e instalación

**[⬇️ astromenace-portmaster-v5.zip](https://github.com/Smok8/astromenace-portmaster/releases/download/v5/astromenace-portmaster-v5.zip)**
(50.581.869 bytes, MD5 `7b6d5f223d917fb8e7644e7a0871c3b7`)

Copia el zip en `ports/autoinstall`, abre PortMaster y se instala
solo. Sin datos externos: el juego completo va dentro (código
GPL-3.0, datos GPL-3.0/CC BY-SA 4.0, fuentes OFL-1.1).

## 🎮 Controles (rótulos físicos H700)

- **Stick izquierdo:** cursor en menús y taller; en partida la nave lo sigue
- **B:** confirmar/aceptar en menús y diálogos · disparo principal
- **A:** disparo secundario
- **Cruceta:** foco entre botones
- **Start:** pausa · **Select+Start:** diálogo de salir

El perfil de piloto viene con el nombre SMOK sembrado: entra en
«Iniciar juego» y pulsa Crear. Guía completa en
[COMO-SE-JUEGA.md](COMO-SE-JUEGA.md).

## ⚙️ Calidad visual 3D

Viene con efectos mínimos (`VisualEffectsQuality=2`) para ir fluido
en la Mali-G31. Puedes subir la calidad de efectos en
**Opciones → Avanzadas** del juego o editando
`astromenace/home/.config/astromenace/config.xml`
(`VisualEffectsQuality` 1 o 0; el valor es inverso). GLSL120,
shadowmap y MSAA quedan desactivados, sin probar en la Mali.
ROCKNIX sin probar.

Nota v5: probado en RG40XX H/Knulli; B confirma en menús y diálogos.

## 🛠️ Cómo se ha hecho

Compilación aarch64 nativa, gl4es, parches de controles y texturas,
fallos por versión (librerías, gl4es duplicado, glTexStorage2D,
menú deformado) y pruebas: todo en [COMO-SE-HIZO.md](COMO-SE-HIZO.md).
Post del canal: https://t.me/smok008/515

Original: https://github.com/viewizard/astromenace (GPL-3.0).
Port de Smok.
