# Zelda-like ESP32

Juego tipo Zelda NES para ESP32 con pantalla TFT ST7735.

## Visión General

- **Plataforma**: ESP32 + TFT ST7735 (160x128 landscape)
- **Framework**: Arduino-cli + TFT_eSPI
- **Tipo**: Dungeon crawler con scroll por pantallas
- **Tiles**: 16x16 px, 10x8 por pantalla
- **Audio**: Sin audio

## Características

- Movimiento del jugador en 4 direcciones
- Sistema de colisiones tile-based
- Enemigos con IA básica
- Combate con espada
- Sistema de vida (corazones)
- Puertas y llaves
- Guardado de partida en NVS
- Arquitectura modular y expandible

## Documentación

- [Documento de Diseño](DESIGN.md) - Especificaciones técnicas y arquitectura
- [Plan de Desarrollo](DEVELOPMENT_PLAN.md) - Fases de implementación y testing

## Estructura del Proyecto

```
zelda-esp32/
├── src/              # Código fuente del juego
├── test/             # Tests unitarios con Unity
├── .github/          # CI/CD con GitHub Actions
├── Makefile          # Compilación de tests en PC
└── README.md         # Este archivo
```

## Desarrollo

### Requisitos

- ESP32 (cualquier variante)
- TFT ST7735 (128x160 o 128x128)
- 6 pushbuttons (direcciones + A/B)
- arduino-cli instalado
- g++ para tests en PC

### Compilar y Subir

```bash
# Compilar para ESP32
arduino-cli compile --fqbn esp32:esp32:esp32 src/main.cpp

# Subir al ESP32
arduino-cli upload --port /dev/ttyUSB0
```

### Ejecutar Tests

```bash
# Correr tests en PC
make test
```

## Licencia

Pendiente de definir.
