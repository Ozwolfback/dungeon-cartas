-- ServerScriptService/DatosJugador.server.luau
-- Carga y guarda los datos de cada jugador con ProfileStore.
-- Requiere el módulo ProfileStore (loleris) en ServerScriptService.ProfileStore

local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local ProfileStore = require(ServerScriptService:WaitForChild("ProfileStore"))

-- Plantilla: valores por defecto. Si agregas campos nuevos más adelante,
-- Reconcile() se los pone a los jugadores antiguos sin romper nada.
local PLANTILLA = {
	version = 1,
	maxPersonajes = 3,
	inventario = {}, -- { {uid=, id=}, ... } común a toda la cuenta
	personajes = {}, -- { {nombre=, clase=, nivel=, equipo={ranura=uid}}, ... }
}

local Tienda = ProfileStore.New("DatosJugador_v1", PLANTILLA)

local Perfiles = {} -- [Player] = perfil

local DatosJugador = {}

function DatosJugador.obtener(player)
	local perfil = Perfiles[player]
	return perfil and perfil.Data or nil
end

local function alEntrar(player)
	local perfil = Tienda:StartSessionAsync("jugador_" .. player.UserId, {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})

	if not perfil then
		player:Kick("No se pudieron cargar tus datos. Vuelve a entrar.")
		return
	end

	perfil:AddUserId(player.UserId) -- cumplimiento de privacidad (GDPR)
	perfil:Reconcile()

	-- Si la sesión se termina (p. ej. otro servidor la tomó), sacamos al jugador
	perfil.OnSessionEnd:Connect(function()
		Perfiles[player] = nil
		player:Kick("Tus datos se cargaron en otro servidor. Vuelve a entrar.")
	end)

	if player.Parent == Players then
		Perfiles[player] = perfil
		-- Aquí puedes avisar al cliente de que los datos están listos
		-- (p. ej. con un RemoteEvent para abrir la pantalla de selección)
	else
		perfil:EndSession()
	end
end

local function alSalir(player)
	local perfil = Perfiles[player]
	if perfil then
		perfil:EndSession() -- guarda y libera el bloqueo de sesión
		Perfiles[player] = nil
	end
end

Players.PlayerAdded:Connect(alEntrar)
Players.PlayerRemoving:Connect(alSalir)

-- Por si algún jugador entró antes de que corriera este script
for _, player in Players:GetPlayers() do
	task.spawn(alEntrar, player)
end

return DatosJugador
