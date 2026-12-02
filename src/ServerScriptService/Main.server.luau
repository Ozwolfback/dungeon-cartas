-- ServerScriptService/Main.server.luau
-- Arranque del servidor: aquí se encienden los sistemas.

local ServerScriptService = game:GetService("ServerScriptService")

local DatosJugador = require(ServerScriptService:WaitForChild("DatosJugador"))
DatosJugador.iniciar()
