# 🚀 AstroMenace para PortMaster — cómo se juega

AstroMenace (Viewizard) es un shmup espacial con naves y escenarios 3D
sobre desplazamiento vertical: 15 misiones de campaña y, entre misión y
misión, un taller donde mejoras tu nave con lo ganado. Menús en español
(la voz de la nave queda en inglés).

## 🎯 Objetivo

Sobrevive a cada misión destruyendo las naves y defensas enemigas que
entran en pantalla, protege tu casco y llega al final de la misión.
Con el dinero y los puntos ganados vuelves al taller, mejoras la nave
y afrontas la siguiente misión, cada vez más dura. Hay también modo
de supervivencia y puntuaciones más altas.

## 🎮 Controles (rótulos físicos H700)

- **Stick izquierdo:** mueve el cursor en menús y taller; en partida,
  la nave sigue al cursor.
- **B:** confirmar/aceptar en menús y en diálogos de pausa/salida
  (confirmado en consola) · disparo principal en partida.
- **A:** disparo secundario en partida.
- **Cruceta:** mueve el foco entre botones en los menús.
- **Start:** pausa en partida · Enter en menús.
- **Select+Start:** diálogo de salir en partida.

El perfil de piloto se crea con el nombre **SMOK** ya sembrado (en
consola no hay teclado): entra en «Iniciar juego», elige el perfil y
pulsa **Crear**.

## 🛠️ El taller y las mejoras

Entre misiones entras en el taller, la parte con más miga del juego:

- **Armas:** compra y coloca armas en los huecos de la nave (cañones,
  misiles, torpedos y más). Cada arma tiene su munición y su cadencia;
  el disparo principal y el secundario usan grupos distintos.
- **Casco y blindaje:** más resistencia para aguantar impactos.
- **Motor:** velocidad y maniobra de la nave.
- **Sistemas:** reactor (energía para las armas), escudos, puntería y
  demás módulos que se desbloquean avanzando.
- **Reparar y recargar** antes de salir: salir con el casco tocado o
  sin munición es la forma más tonta de perder una misión.

Mueve el cursor con el stick y confirma con **B** en los menús
del taller. Lee la descripción de cada pieza antes
de comprarla: no todo lo caro encaja con tu forma de jugar.

## 💡 Consejos

- No te quedes quieto en el centro: la nave sigue al cursor, así que
  muévete en círculos amplios y usa toda la pantalla.
- El disparo secundario (misiles y torpedos) guárdalo para naves
  grandes y jefes; contra cazas pequeños basta el principal.
- Recoge las mejoras y el dinero que sueltan los enemigos destruidos.
- Si una misión se atasca, vuelve al taller y cambia la combinación
  de armas: a veces un arma de área vale más que dos cañones.
- Escucha los avisos de voz: avisan de misiles entrantes y de daños
  en sistemas aunque estén en inglés.

## ⚙️ Calidad visual 3D (opcional)

El port viene con efectos mínimos para que la Mali-G31 vaya fluida
(`VisualEffectsQuality=2`, sin shadowmap ni MSAA). Si quieres probar
más efectos 3D, en **Opciones → Avanzadas** del propio juego puedes
subir la calidad de efectos visuales (el valor es inverso: 2 mínimo,
1 medio, 0 todos los efectos). También se puede editar en
`astromenace/home/.config/astromenace/config.xml`, clave
`VisualEffectsQuality`. Si notas tirones, vuelve a 2. GLSL120,
shadowmap y MSAA quedan desactivados: no están probados en la Mali
y pueden romper el render o hundir los fps.

## 📦 Instalación

Copia `astromenace-portmaster-v5.zip` en `ports/autoinstall`, abre
PortMaster y se instala solo. Juego completo incluido, sin datos
externos. Probado en RG40XX H con Knulli; ROCKNIX sin probar.

Código GPL-3.0, datos GPL-3.0 / CC BY-SA 4.0, fuentes OFL-1.1
(Viewizard). Original: https://github.com/viewizard/astromenace
