# Dungeon Cartas

Juego cooperativo de mazmorras por turnos para Roblox (4 jugadores, DM con IA), con pixel art,
personajes armados con cartas y loot al estilo Diablo.

## Estado
Fase de prototipo: datos de cartas, inventario común, personajes y guardado.

## Estructura
- `src/ReplicatedStorage/Cartas.luau`: catálogo de cartas (solo datos).
- `src/ServerScriptService/Equipo.luau`: inventario, personajes y reglas de equipar.
- `src/ServerScriptService/DatosJugador.server.luau`: carga/guardado con ProfileStore.

## Requisitos
- [Rojo](https://rojo.space) para sincronizar con Studio: `rojo serve`
- Módulo **ProfileStore** (loleris): colócalo en `src/ServerScriptService/ProfileStore.luau`

## Reglas de equipar
1. La carta debe estar en el inventario de la cuenta.
2. El nivel del personaje debe cumplir `nivelRequerido`.
3. El tipo de carta debe coincidir con la ranura.
4. Una carta no puede estar equipada en dos personajes a la vez.
