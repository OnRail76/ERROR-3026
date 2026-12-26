# ERROR 3026 — Atari 8 Bits · V1.0

![Carátula oficial ERROR 3026](ERROR_3026_Caratula.webp)

**Tony C. Ware · 2026**

Año 3026. La red **EDÉN** administra el clima, la comida, la salud y la conducta. Ha declarado que la imperfección humana es un error. **Adam Harlock**, armado con la Mágnum 2099, no está de acuerdo.

Arcade de acción para **Atari XL/XE de 64 KB**, con cinco arenas, veinte oleadas, cuatro grandes encuentros y EDÉN como enemigo final. Incluye la aparición de **Michi**.

## Descargas y formatos

- [`error3026.atr`](error3026.atr) — disco autoarrancable sin DOS.
- [`error3026.car`](error3026.car) — cartucho AtariMax de 128 KB.
- [`error3026.xex`](error3026.xex) — ejecutable Atari.

La **[release V1.0](https://github.com/OnRail76/ERROR-3026/releases/tag/V1.0)** reúne el paquete completo.

## Cómo jugar

El joystick en el puerto 1 mueve a Adam en ocho direcciones; dispara automáticamente hacia donde camina. **FIRE** activa el escudo. **Espacio** pausa, **ESC** abandona la partida. En el título, izquierda y derecha cambian la dificultad. El escudo dura 0,7 s y se recarga en 2,7 s.

## Documentación y recursos

- [Instrucciones](ERROR_3026_Instrucciones.pdf)
- [Atlas ilustrado](ERROR_3026_Atlas.pdf)
- [Memoria del proyecto](ERROR_3026_Memoria.pdf)
- [`fuentes/`](fuentes/) — ensamblador 6502, gráficos, scripts de construcción y herramientas.
- [`banco_de_trabajo_atari8bits/`](banco_de_trabajo_atari8bits/) — banco de trabajo y guía técnica.
- [`capturas/`](capturas/) — imágenes y animación del título.
- [`musica/`](musica/) — tema de presentación.

Para reconstruir, consultar [`fuentes/build.sh`](fuentes/build.sh) (requiere cc65 y utilidades indicadas en las fuentes).

**Compatibilidad:** verificado mediante atari800 en PAL y NTSC. **No probado en hardware Atari real.** Requiere XL/XE con 64 KB: no funciona en Atari 400/800 de 48 KB.

© 2026 Tony C. Ware. Los derechos y las condiciones de uso del contenido son los de sus respectivos titulares; la presencia de fuentes no implica por sí sola una licencia de reutilización.

## Reconstrucción en Linux Mint

```bash
sudo apt install cc65 python3 python3-numpy python3-pil
cd fuentes
NOGEN=1 bash build.sh
```

Los resultados quedan en `fuentes/build/`; no sustituyen los tres binarios aprobados de la raíz. Sin `NOGEN=1`, el constructor también regenera `src/data.s`. Opcionalmente, `CC65=/ruta/a/bin` permite usar otra instalación de cc65.

El banco de trabajo contiene herramientas y plantillas históricas; algunas conservan rutas y dependencias de otros proyectos. El constructor principal no depende de esas rutas. No se asigna ninguna licencia nueva al material.
