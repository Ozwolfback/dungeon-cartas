# Deckdelve

Juego cooperativo de mazmorras por turnos para Roblox (4 jugadores, DM con IA), con pixel art,
personajes armados con cartas y loot al estilo Diablo.

## Estructura
- `src/ReplicatedStorage/Cartas.luau`: catálogo de cartas de equipo (solo datos).
- `src/ReplicatedStorage/Acciones.luau`: acciones jugables en combate (solo datos).
- `src/ServerScriptService/Equipo.luau`: inventario, personajes y reglas de equipar.
- `src/ServerScriptService/DatosJugador.luau`: carga/guardado con ProfileStore (módulo).
- `src/ServerScriptService/Main.server.luau`: arranque del servidor.
- `src/ServerScriptService/Combate.luau`: reglas del combate por turnos (lógica pura).
- `src/ServerScriptService/CombateServidor.server.luau`: red del combate (modo prueba 1 vs 1).
- `src/StarterPlayer/StarterPlayerScripts/TableroUI.client.luau`: tablero 2D y mano de cartas.

## Requisitos
- Rojo (`rojo serve`) y el plugin de Rojo en Studio.
- Módulo ProfileStore (loleris) en `src/ServerScriptService/ProfileStore.luau`.
