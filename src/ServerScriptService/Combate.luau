-- ServerScriptService/Combate.luau
-- Reglas del combate por turnos. Lógica pura: no toca la UI ni la red,
-- así que es fácil de probar y de ampliar (más héroes, más enemigos, etc.).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Acciones = require(ReplicatedStorage:WaitForChild("Acciones"))

local Combate = {}

local ANCHO = 8
local ALTO = 6
local MOV_HEROE = 3
local MOV_ENEMIGO = 2

local function distancia(a, b)
	return math.abs(a.x - b.x) + math.abs(a.y - b.y)
end

local function ocupada(s, x, y)
	for _, u in s.unidades do
		if u.vida > 0 and u.x == x and u.y == y then
			return true
		end
	end
	return false
end

-- Crea una batalla nueva. `mano` es la lista de ids de Acciones del héroe.
function Combate.nueva(mano)
	local usadas = {}
	for i = 1, #mano do
		usadas[i] = false
	end
	return {
		ancho = ANCHO,
		alto = ALTO,
		turno = "heroe",
		numTurno = 1,
		movimientos = MOV_HEROE,
		mano = mano,
		usadas = usadas,
		unidades = {
			heroe = { nombre = "Kael", x = 2, y = 3, vida = 20, max = 20 },
			enemigo = { nombre = "Esqueleto", x = 7, y = 3, vida = 12, max = 12, dano = 3 },
		},
	}
end

function Combate.mover(s, x, y)
	if s.fin or s.turno ~= "heroe" then
		return false, "no_es_tu_turno"
	end
	if x < 1 or x > s.ancho or y < 1 or y > s.alto then
		return false, "fuera_del_tablero"
	end
	if ocupada(s, x, y) then
		return false, "casilla_ocupada"
	end
	local heroe = s.unidades.heroe
	local d = distancia(heroe, { x = x, y = y })
	if d < 1 or d > s.movimientos then
		return false, "muy_lejos"
	end
	heroe.x, heroe.y = x, y
	s.movimientos -= d
	return true
end

function Combate.jugarCarta(s, indice)
	if s.fin or s.turno ~= "heroe" then
		return false, "no_es_tu_turno"
	end
	local id = s.mano[indice]
	if not id or s.usadas[indice] then
		return false, "carta_invalida"
	end
	local accion = Acciones[id]
	local heroe, enemigo = s.unidades.heroe, s.unidades.enemigo
	if distancia(heroe, enemigo) > accion.alcance then
		return false, "fuera_de_alcance"
	end
	enemigo.vida = math.max(0, enemigo.vida - accion.dano)
	s.usadas[indice] = true
	if enemigo.vida <= 0 then
		s.fin = "victoria"
	end
	return true, ("%s usa %s: %d de daño"):format(heroe.nombre, accion.nombre, accion.dano)
end

-- Resuelve el turno del enemigo y devuelve un registro (log) de lo que pasó.
function Combate.terminarTurno(s)
	local log = {}
	if s.fin or s.turno ~= "heroe" then
		return log
	end

	local heroe, enemigo = s.unidades.heroe, s.unidades.enemigo

	-- El enemigo se acerca al héroe
	local seMovio = false
	for _ = 1, MOV_ENEMIGO do
		if distancia(heroe, enemigo) <= 1 then
			break
		end
		local dx, dy = heroe.x - enemigo.x, heroe.y - enemigo.y
		local pasoX = { x = enemigo.x + math.sign(dx), y = enemigo.y }
		local pasoY = { x = enemigo.x, y = enemigo.y + math.sign(dy) }
		local candidatos
		if math.abs(dx) >= math.abs(dy) then
			candidatos = { pasoX, pasoY }
		else
			candidatos = { pasoY, pasoX }
		end
		for _, c in candidatos do
			if (c.x ~= enemigo.x or c.y ~= enemigo.y) and not ocupada(s, c.x, c.y) then
				enemigo.x, enemigo.y = c.x, c.y
				seMovio = true
				break
			end
		end
	end
	if seMovio then
		table.insert(log, enemigo.nombre .. " se acerca")
	end

	-- Si está pegado, ataca
	if distancia(heroe, enemigo) <= 1 then
		heroe.vida = math.max(0, heroe.vida - enemigo.dano)
		table.insert(log, ("%s ataca: %d de daño"):format(enemigo.nombre, enemigo.dano))
		if heroe.vida <= 0 then
			s.fin = "derrota"
		end
	end

	-- Empieza un turno nuevo del héroe
	if not s.fin then
		s.numTurno += 1
		s.movimientos = MOV_HEROE
		for i = 1, #s.mano do
			s.usadas[i] = false
		end
	end
	return log
end

return Combate
