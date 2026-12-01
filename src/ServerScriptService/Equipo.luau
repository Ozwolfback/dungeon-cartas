-- ServerScriptService/Equipo.luau
-- Lógica de inventario y equipar. Trabaja sobre la tabla `datos` del jugador
-- (perfil.Data), así que no depende de ProfileStore y es fácil de probar.
-- SOLO se usa desde el servidor: el cliente pide, el servidor valida.

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Cartas = require(ReplicatedStorage:WaitForChild("Cartas"))

local Equipo = {}

-- Qué tipo de carta acepta cada ranura
local TIPO_POR_RANURA = {
	arma = "arma",
	armadura = "armadura",
	poder1 = "poder",
	poder2 = "poder",
	accesorio1 = "accesorio",
	accesorio2 = "accesorio",
}

Equipo.MAX_INVENTARIO = 200 -- tope para que el guardado no crezca sin límite

---------------------------------------------------------------------
-- Inventario (común a toda la cuenta)
---------------------------------------------------------------------

function Equipo.agregarCarta(datos, id)
	if not Cartas[id] then
		return nil, "carta_inexistente"
	end
	if #datos.inventario >= Equipo.MAX_INVENTARIO then
		return nil, "inventario_lleno"
	end
	local uid = HttpService:GenerateGUID(false)
	table.insert(datos.inventario, { uid = uid, id = id })
	return uid
end

function Equipo.buscarEnInventario(datos, uid)
	for _, item in datos.inventario do
		if item.uid == uid then
			return item
		end
	end
	return nil
end

-- ¿Está esta carta equipada en algún personaje? Devuelve ese personaje.
function Equipo.equipadaEn(datos, uid)
	for _, personaje in datos.personajes do
		for _, uidEquipado in personaje.equipo do
			if uidEquipado == uid then
				return personaje
			end
		end
	end
	return nil
end

---------------------------------------------------------------------
-- Personajes
---------------------------------------------------------------------

function Equipo.crearPersonaje(datos, nombre, clase)
	if #datos.personajes >= datos.maxPersonajes then
		return nil, "sin_espacio"
	end
	local personaje = {
		nombre = nombre,
		clase = clase,
		nivel = 1,
		equipo = {}, -- ranura -> uid
	}
	table.insert(datos.personajes, personaje)
	return personaje
end

---------------------------------------------------------------------
-- Equipar / desequipar (todas las reglas se validan aquí)
---------------------------------------------------------------------

function Equipo.puedeEquipar(datos, personaje, uid, ranura)
	local tipoRanura = TIPO_POR_RANURA[ranura]
	if not tipoRanura then
		return false, "ranura_invalida"
	end

	local item = Equipo.buscarEnInventario(datos, uid)
	if not item then
		return false, "no_en_inventario"
	end

	local def = Cartas[item.id]
	if not def then
		return false, "carta_inexistente"
	end
	if def.tipo ~= tipoRanura then
		return false, "tipo_incorrecto"
	end
	if personaje.nivel < def.nivelRequerido then
		return false, "nivel_bajo"
	end

	local dueno = Equipo.equipadaEn(datos, uid)
	if dueno and not (dueno == personaje and personaje.equipo[ranura] == uid) then
		return false, "ya_equipada"
	end

	return true
end

function Equipo.equipar(datos, personaje, uid, ranura)
	local ok, motivo = Equipo.puedeEquipar(datos, personaje, uid, ranura)
	if not ok then
		return false, motivo
	end
	personaje.equipo[ranura] = uid
	return true
end

function Equipo.desequipar(personaje, ranura)
	personaje.equipo[ranura] = nil
end

return Equipo
