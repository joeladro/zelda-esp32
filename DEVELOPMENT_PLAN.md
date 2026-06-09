# Plan de Desarrollo - Zelda-like ESP32

## Resumen de Decisiones

| Decisión      | Elección                   |
|---------------|----------------------------|
| Framework     | Arduino-cli + TFT_eSPI     |
| Resolución    | 160x128 landscape          |
| Tiles         | 16x16, 10x8 por pantalla   |
| Mapas         | Hardcoded en arrays        |
| Guardado      | NVS con checksum           |
| Testing       | Unity en PC                |
| CI            | GitHub Actions             |
| Arquitectura  | Modular con HAL            |

## Plan de Implementación

### Estado Actual

**Fase completada**: Fase 0 - Setup de Testing ✅

**Siguiente fase**: Fase 1 - Hello World Gráfico

---

### Fase 0: Setup de Testing (Día 1) ✅ COMPLETADA

**Objetivo**: Configurar infraestructura de testing y CI/CD

- [x] Crear estructura de directorios
- [x] Descargar Unity framework y agregar a `test/unity/`
- [x] Crear `test/test_main.cpp` con test básico
- [x] Crear `Makefile` para compilar tests en PC
- [x] Configurar GitHub Actions (`.github/workflows/test.yml`)
- [x] Verificar que tests corren localmente y en CI

**Entregables**:
- Estructura de proyecto completa
- Unity framework integrado
- Makefile funcional
- GitHub Actions configurado
- Test básico pasando

---

### Fase 1: Hello World Gráfico (Día 2)

**Objetivo**: Verificar hardware y configuración básica

- [ ] Configurar TFT_eSPI con pines en `config.h`
- [ ] Dibujar tile de prueba en pantalla
- [ ] Configurar botones con pull-up y debounce
- [ ] Verificar lectura de botones por serial
- [ ] **Test manual**: verificar que botones leen correctamente

**Entregables**:
- `config.h` con pines configurados
- Tile de prueba visible en pantalla
- Lectura de botones funcionando
- Output serial mostrando estado de botones

**Tests**: Manual (verificar hardware)

---

### Fase 2: Jugador en Pantalla (Día 3-4)

**Objetivo**: Implementar movimiento del jugador con animación

- [ ] Crear `game/player.h/cpp` con lógica pura
- [ ] Crear sprites del jugador (4 frames de caminata)
- [ ] Implementar movimiento con botones direccionales
- [ ] Implementar animación de caminata
- [ ] Implementar límites de pantalla
- [ ] **Tests**: `test_player.cpp` - movimiento, límites, animación

**Entregables**:
- Jugador visible en pantalla
- Movimiento en 4 direcciones
- Animación de caminata
- Límites de pantalla funcionales

**Tests unitarios**:
- Movimiento en cada dirección
- Límites de pantalla
- Cambio de frames de animación

---

### Fase 3: Mundo y Colisiones (Día 5-6)

**Objetivo**: Implementar sistema de mapas y colisiones

- [ ] Crear `game/collision.h/cpp` (lógica pura)
- [ ] Crear `data/maps.h` con room de prueba
- [ ] Implementar renderizado de room desde array
- [ ] Implementar sistema de colisiones AABB
- [ ] Implementar colisión con tiles sólidos
- [ ] Implementar transición entre rooms
- [ ] **Tests**: `test_collision.cpp` - AABB, tile collision, room bounds

**Entregables**:
- Room visible en pantalla
- Colisiones con paredes funcionando
- Transición entre rooms funcional

**Tests unitarios**:
- AABB overlap/no-overlap
- Colisión con tiles sólidos
- Límites de room

---

### Fase 4: Enemigos y Combate (Día 7-9)

**Objetivo**: Implementar enemigos y sistema de combate

- [ ] Crear `game/enemy.h/cpp` con IA
- [ ] Crear sprites de enemigos
- [ ] Implementar IA básica (movimiento aleatorio/patrulla)
- [ ] Implementar ataque con espada (hitbox)
- [ ] Implementar sistema de vida y daño
- [ ] Implementar detección de colisión espada-enemigo
- [ ] **Tests**: `test_enemy.cpp` - movimiento, daño, muerte

**Entregables**:
- Enemigos visibles en pantalla
- IA básica funcionando
- Sistema de combate funcional
- Vida y daño implementados

**Tests unitarios**:
- Movimiento de enemigos
- Sistema de daño
- Detección de muerte

---

### Fase 5: Progresión y Guardado (Día 10-12)

**Objetivo**: Implementar sistema de guardado y progresión

- [ ] Crear `system/save.h/cpp` con serialización
- [ ] Implementar puertas y llaves
- [ ] Implementar sistema de guardado en NVS
- [ ] Implementar pantalla de título
- [ ] Implementar game over y restart
- [ ] **Tests**: `test_save.cpp` - serialización, checksum, corrupción

**Entregables**:
- Puertas y llaves funcionando
- Sistema de guardado/carga
- Pantalla de título
- Game over y restart

**Tests unitarios**:
- Serialización/deserialización de SaveData
- Validación de checksum
- Detección de datos corruptos

---

### Fase 6: Expansión (Futuro)

**Objetivo**: Expandir el juego con más contenido

- [ ] Más rooms y dungeon completo
- [ ] Overworld con múltiples dungeons
- [ ] Más tipos de enemigos
- [ ] Jefes con patrones de ataque
- [ ] Items y mejoras (espadas, escudos, magia)
- [ ] NPCs con diálogos
- [ ] Audio (buzzer o DAC externo)

---

## Flujo de Trabajo de Desarrollo

### Desarrollo Local

```bash
# 1. Escribir código en src/
# 2. Escribir tests en test/
# 3. Correr tests en PC
make test

# 4. Si tests pasan, compilar para ESP32
arduino-cli compile --fqbn esp32:esp32:esp32 src/main.cpp

# 5. Subir al ESP32
arduino-cli upload --port /dev/ttyUSB0
```

### Commit y Push

```bash
git add .
git commit -m "Add collision system with tests"
git push
```

### CI Automático

- GitHub Actions corre `make test` en cada push/PR
- Si tests fallan, se notifica y se bloquea el merge
- Si tests pasan, se puede hacer merge

### Testing Manual en Hardware

- Verificar gráficos en pantalla
- Verificar controles responden correctamente
- Verificar rendimiento (frame rate)
- Verificar guardado/carga funciona

---

## Criterios de Aceptación por Fase

### Fase 0
- [ ] `make test` corre sin errores
- [ ] GitHub Actions pasa en cada push
- [ ] Al menos 1 test unitario pasando

### Fase 1
- [ ] Tile visible en pantalla TFT
- [ ] Botones leen correctamente por serial
- [ ] No hay errores de compilación

### Fase 2
- [ ] Jugador se mueve en 4 direcciones
- [ ] Animación de caminata visible
- [ ] Jugador no sale de pantalla
- [ ] Tests de jugador pasando

### Fase 3
- [ ] Room se renderiza correctamente
- [ ] Jugador no atraviesa paredes
- [ ] Transición entre rooms funciona
- [ ] Tests de colisión pasando

### Fase 4
- [ ] Enemigos se mueven
- [ ] Espada daña enemigos
- [ ] Enemigos dañan al jugador
- [ ] Sistema de vida funciona
- [ ] Tests de enemigos pasando

### Fase 5
- [ ] Puertas se abren con llaves
- [ ] Partida se guarda en NVS
- [ ] Partida se carga correctamente
- [ ] Pantalla de título funcional
- [ ] Tests de guardado pasando

---

## Métricas de Calidad

### Rendimiento

- Frame rate mínimo: 30 FPS
- Frame rate objetivo: 60 FPS
- Uso de RAM: < 80% de disponible
- Uso de Flash: < 80% de disponible

### Testing

- Cobertura de tests: > 80% de lógica pura
- Todos los tests deben pasar antes de deploy
- Tests deben correr en < 5 segundos

### Código

- Sin warnings de compilación
- Código modular y documentado
- Separación clara entre lógica y hardware
