-- ServerScriptService/CombateServidor.server.luau
-- Conecta el combate con los jugadores. El servidor manda: el cliente solo
-- PIDE acciones y el servidor las valida con Combate.luau.
-- MODO PRUEBA: 1 héroe vs 1 enemigo, con una mano fija.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Combate = require(ServerScriptService:WaitForChild("Combate"))

local remotoEstado = Instance.new("RemoteEvent")
remotoEstado.Name = "CombateEstado"
remotoEstado.Parent = ReplicatedStorage

local remotoAccion = Instance.new("RemoteEvent")
remotoAccion.Name = "CombateAccion"
remotoAccion.Parent = ReplicatedStorage

local MANO_PRUEBA = { "tajo", "chispa", "bola_de_fuego" }

local batallas = {} -- [Player] = estado de la batalla

local function esEntero(n)
	return typeof(n) == "number" and n == math.floor(n)
end

remotoAccion.OnServerEvent:Connect(function(player, datos)
	if typeof(datos) ~= "table" then
		return
	end
	local tipo = datos.tipo

	if tipo == "reiniciar" or not batallas[player] then
		batallas[player] = Combate.nueva(table.clone(MANO_PRUEBA))
	end
	local batalla = batallas[player]
	local log = {}

	if tipo == "mover" and esEntero(datos.x) and esEntero(datos.y) then
		local ok, motivo = Combate.mover(batalla, datos.x, datos.y)
		if not ok then
			log = { "Movimiento no válido (" .. tostring(motivo) .. ")" }
		end
	elseif tipo == "carta" and esEntero(datos.indice) then
		local ok, resultado = Combate.jugarCarta(batalla, datos.indice)
		if ok then
			log = { resultado }
		else
			log = { "No puedes jugar eso (" .. tostring(resultado) .. ")" }
		end
	elseif tipo == "terminar" then
		log = Combate.terminarTurno(batalla)
	end

	remotoEstado:FireClient(player, batalla, log)
end)

Players.PlayerRemoving:Connect(function(player)
	batallas[player] = nil
end)
