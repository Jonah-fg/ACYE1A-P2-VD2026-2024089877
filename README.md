# ACYE1A-P2-VD2026-2024089877
# Proyecto 2 — Editor de imágenes y Esteganografía en ARM64

**Curso:** Arquitectura de Computadores y Ensambladores 1  
**Estudiante:** Jonathan — Carnet: 2024089877  
**Repositorio:** ACYE1A-P2-VD2026-2024089877

## 1. Descripción

Aplicación en ensamblador ARM64 para Linux que procesa imágenes BMP de 24 bits:
aplica filtros sepia, escala de grises y negativo, y oculta/extrae mensajes
mediante esteganografía LSB. Todo se realiza con aritmética entera, llamadas
al sistema Linux y sin librerías externas de C.

## 2. Arquitectura modular

| Archivo | Responsabilidad |
|---|---|
| `src/common.s` | Validación BMP, carga con `mmap`, guardado, mensajes, `print_dec`, `write_str`, `leer_linea`, buffers compartidos |
| `src/filtros.s` | Filtros sepia, escala de grises y negativo; impresión de la matemática del píxel 0 |
| `src/esteganografia.s` | Ocultar y extraer mensaje LSB con validación de capacidad |
| `src/main.s` | Menú principal de 6 opciones y control de flujo |

## 3. Formato BMP 24 bits

- Cabecera de archivo: 14 bytes (`BITMAPFILEHEADER`)
- Cabecera de información: 40 bytes (`BITMAPINFOHEADER`)
- Offset de píxeles: campo `0x0A` (normalmente 54)
- Cada píxel: 3 bytes en orden **B, G, R**
- `stride = 4 * floor((ancho*3 + 3) / 4)`
- `tam_matriz = stride * alto`
- `tam_archivo = offset_pixeles + tam_matriz`

Validaciones: firma `BM`, bpp 24, compresión 0, ancho/alto > 0.

## 4. Filtros de color

Factor de escala 1024. Por canal:

1. `S = K1*R + K2*G + K3*B`
2. `S + 512`
3. `>> 10`
4. saturación a `[0, 255]`

Matrices:

- Sepia: `[402,787,194; 357,702,172; 279,547,134]`
- Gris: `[306,601,117]` en las 3 filas
- Negativo: `canal XOR 0xFF`

## 5. Esteganografía LSB

- 1 carácter ASCII = 8 bytes de color.
- Se escribe bit 0 → bit 7 de cada carácter.
- Terminador `0x00`.
- Capacidad: `(longitud + 1) * 8 <= ancho * alto * 3`.
- Extracción en bloques de 8 bytes, parando en `0x00` o a los 100 caracteres.
- Se salta el padding igual en ocultar y extraer.

## 6. Flujo del menú

```mermaid
flowchart TD
    A[Pedir ruta absoluta BMP] --> B[Validar ruta y cabecera]
    B -->|Error| Z[Mostrar error y salir]
    B -->|OK| C[Cargar imagen en memoria]
    C --> D[Mostrar menú]
    D --> E{Opción}
    E -->|1| F[Sepia + archivo nuevo]
    E -->|2| G[Gris + archivo nuevo]
    E -->|3| H[Negativo + archivo nuevo]
    E -->|4| I[Ocultar mensaje + archivo nuevo]
    E -->|5| J[Extraer mensaje]
    E -->|6| K[Salir]
    F --> D
    G --> D
    H --> D
    I --> D
    J --> D