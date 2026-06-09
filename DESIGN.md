# Documento de Diseño - Zelda-like ESP32

## Visión General

Juego tipo Zelda NES con un dungeon, scroll por pantallas, en ESP32 + TFT ST7735 (160x128 landscape).

## Especificaciones Técnicas

| Parámetro     | Valor                                     |
|---------------|-------------------------------------------|
| Pantalla      | ST7735 160x128 (landscape)                |
| Tiles         | 16x16 px, 10x8 por pantalla               |
| Sprites       | 16x16 px (Link, enemigos, items)          |
| Framework     | Arduino-cli + TFT_eSPI                    |
| Almacenamiento| Flash para código, EEPROM/NVS para saves  |
| Audio         | Sin audio                                 |

## Arquitectura Modular

```
src/
├── main.cpp          // Setup y loop principal
├── config.h          // Constantes globales (pines, tamaños)
├── graphics/
│   ├── display.h/cpp // Wrapper TFT_eSPI, doble buffer
│   ├── sprites.h/cpp // Sprites del jugador, enemigos, tiles
│   └── tiles.h/cpp   // Tileset del dungeon
├── input/
│   └── buttons.h/cpp // Lectura de botones con debounce
├── game/
│   ├── player.h/cpp  // Lógica del jugador
│   ├── enemy.h/cpp   // IA básica de enemigos
│   ├── combat.h/cpp  // Sistema de colisiones y daño
│   ├── collision.h/cpp // Lógica pura de colisiones (testeable)
│   └── dungeon.h/cpp // Gestión de rooms y transiciones
├── system/
│   ├── save.h/cpp    // Guardado en EEPROM/NVS
│   └── state.h/cpp   // Máquina de estados (menú, juego, pausa)
└── data/
    └── maps.h        // Mapas hardcoded (arrays de tiles)
```

## Sistema de Renderizado

- **Doble buffer**: 160x128x2 bytes = ~40KB (cabe en SRAM)
- **Tile-based**: solo redibujar tiles que cambian
- **Sprites con transparencia**: máscara binaria (1-bit alpha)

### Optimizaciones

- TFT_eSPI con DMA si el ESP32 lo soporta
- Solo redibujar lo que cambia (dirty rects)
- Usar `pushImage()` en vez de `drawPixel()`
- Sprites en PROGMEM (flash), no en RAM
- Comprimir sprites si es necesario (RLE simple)

## Mecánicas del Juego

### 1. Movimiento del Jugador
- 4 direcciones (arriba, abajo, izquierda, derecha)
- Velocidad constante por píxel
- Animación de caminata (4 frames)
- Límites de pantalla y colisiones

### 2. Sistema de Colisiones
- **AABB (Axis-Aligned Bounding Box)** para sprites
- **Tile-based** para paredes y obstáculos
- Detección de colisión con bordes de room

### 3. Transiciones entre Rooms
- Scroll horizontal/vertical al cruzar puertas
- Carga de nuevo mapa desde array
- Posicionamiento del jugador en la nueva room

### 4. Enemigos
- Sprites de enemigos (16x16)
- IA básica: movimiento aleatorio o patrulla
- Detección de jugador en rango
- Sistema de vida y daño

### 5. Combate
- Ataque con espada (hitbox temporal)
- Detección de colisión espada-enemigo
- Sistema de daño y knockback
- Animación de ataque

### 6. Items y Progresión
- Llaves para puertas
- Corazones para recuperar vida
- Puertas bloqueadas que requieren llaves
- Progresión a través del dungeon

### 7. Sistema de Guardado
- Guardado en NVS (Non-Volatile Storage)
- Datos guardados: posición, vida, llaves, rooms explorados
- Checksum para validación
- Carga de partida al iniciar

## Formato de Mapa

Cada room es un array de 80 bytes (10x8 tiles):

```cpp
// 0=vacío, 1-9=tipos de pared, 10=puerta, etc.
const uint8_t room_00[80] = {
  1,1,1,1,1,1,1,1,1,1,
  1,0,0,0,0,0,0,0,0,1,
  1,0,0,0,0,0,0,0,0,1,
  1,0,0,0,0,0,0,0,0,1,
  1,0,0,0,0,0,0,0,0,1,
  1,0,0,0,0,0,0,0,0,1,
  1,0,0,0,0,0,0,0,0,1,
  1,1,1,1,1,1,1,1,1,1
};
```

## Sistema de Guardado (NVS)

```cpp
struct SaveData {
  uint8_t currentRoom;
  uint8_t health;
  uint8_t maxHealth;
  uint8_t keys;
  uint8_t roomsExplored[16]; // bitmap de rooms visitados
  uint32_t checksum;         // validación
};
```

### Validación de Datos

- Checksum CRC32 o suma simple
- Si el checksum no coincide, cargar partida por defecto
- Prevenir corrupción de datos

## Pines Recomendados

### TFT ST7735

| Pin Pantalla | ESP32 |
|--------------|-------|
| LED          | 19    |
| SCK          | 18    |
| SDA          | 23    |
| AO           | 16    |
| RESET        | 17    |
| CS           | 5     |
| GND          | GND   |
| VCC          | 3.3V  |

### Botones (con pull-up interno)

| Pin ESP32 | Botón              |
|-----------|--------------------|
| 32        | UP                 |
| 33        | DOWN               |
| 25        | LEFT               |
| 26        | RIGHT              |
| 27        | A (acción/atacar)  |
| 14        | B (menú/objeto)    |

## Consideraciones de Memoria

### RAM (SRAM)

- ESP32 tiene ~520KB de SRAM
- Doble buffer: ~40KB
- Sprites activos: ~10KB
- Mapas y datos: ~5KB
- Libre para lógica: ~465KB

### Flash

- ESP32 tiene 4MB de flash típico
- Código: ~1-2MB
- Sprites en PROGMEM: ~500KB
- Mapas: ~10KB
- Libre para expansión: ~2MB

### Monitoreo

```cpp
Serial.printf("Free heap: %d bytes\n", ESP.getFreeHeap());
Serial.printf("Min free heap: %d bytes\n", ESP.getMinFreeHeap());
```

## Consideraciones de Rendimiento

### Frame Rate Objetivo

- 30 FPS mínimo
- 60 FPS ideal
- TFT_eSPI puede alcanzar 60 FPS con optimizaciones

### Optimizaciones

1. **Doble buffer**: evitar tearing
2. **DMA**: transferencia en background
3. **Dirty rects**: solo redibujar lo que cambia
4. **Sprites en flash**: liberar RAM
5. **Tile caching**: evitar redibujar tiles estáticos

### Perfilado

```cpp
unsigned long startTime = micros();
// ... código a medir ...
unsigned long endTime = micros();
Serial.printf("Tiempo: %lu us\n", endTime - startTime);
```

## Estrategia de Testing

### Separación de Responsabilidades

```
┌─────────────────┐
│  Lógica Pura    │ ← Testeable en PC (sin hardware)
│  (game logic)   │
└────────┬────────┘
         │
┌────────▼────────┐
│  Hardware Abstr.│ ← Mocks en tests, real en ESP32
│  (HAL layer)    │
└────────┬────────┘
         │
┌────────▼────────┐
│  Hardware Real  │ ← No testeable unitariamente
│  (TFT, GPIO)    │
```

### Framework de Testing

- **Unity Test Framework**: ligero (~10KB), portable, estándar embebido
- Ejecución: Solo en PC con g++
- Cobertura: Todo lo testeable (lógica pura)
- CI: GitHub Actions en cada push/PR

### Qué Testear

| Componente          | Tipo de Test   | Herramienta     |
|---------------------|----------------|-----------------|
| Colisiones          | Unitario (PC)  | Unity           |
| Movimiento jugador  | Unitario (PC)  | Unity           |
| IA enemigos         | Unitario (PC)  | Unity           |
| Sistema de guardado | Unitario (PC)  | Unity + mocks   |
| Renderizado         | Manual/Visual  | Serial debug    |
| Input hardware      | Manual         | Hardware real   |

### Estructura de Tests

```
test/
├── test_main.cpp          // Entry point de tests
├── test_collision.cpp     // Tests de colisiones
├── test_player.cpp        // Tests de movimiento
├── test_enemy.cpp         // Tests de IA
├── test_save.cpp          // Tests de guardado
├── mocks/
│   ├── mock_display.h     // Mock de TFT
│   └── mock_input.h       // Mock de botones
└── unity/                 // Unity framework (vendored)
```

### Código Testeable (Ejemplo)

```cpp
// game/collision.h - Lógica pura, testeable
struct Rect { int x, y, w, h; };
bool checkCollision(const Rect& a, const Rect& b);

// game/collision.cpp
bool checkCollision(const Rect& a, const Rect& b) {
  return !(a.x + a.w < b.x || b.x + b.w < a.x ||
           a.y + a.h < b.y || b.y + b.h < a.y);
}

// test/test_collision.cpp
void test_collision_overlap() {
  Rect a = {0, 0, 16, 16};
  Rect b = {8, 8, 16, 16};
  TEST_ASSERT_TRUE(checkCollision(a, b));
}
```

### Flujo de Trabajo de Testing

1. **Desarrollo local**: `make test` para correr tests en PC
2. **Commit y push**: GitHub Actions corre tests automáticamente
3. **Deploy a ESP32**: solo si tests pasan
4. **Testing manual**: verificar en hardware real

## Expansibilidad

### Futuras Mejoras

1. **Más dungeons**: sistema de mapas extensible
2. **Overworld**: mundo abierto con múltiples dungeons
3. **Más enemigos**: sistema de IA extensible
4. **Jefes**: patrones de ataque complejos
5. **Items y mejoras**: espadas, escudos, magia
6. **NPCs**: diálogos y misiones
7. **Audio**: agregar buzzer o DAC externo

### Diseño para Expansión

- Sistema de rooms basado en arrays
- Sprites y tiles modulares
- Sistema de estados extensible
- Lógica de juego separada de hardware
- Tests unitarios para cada módulo
