-- StarterPlayerScripts/TableroUI.client.luau
-- Dibuja el tablero y la mano de cartas con interfaz 2D.
-- Por ahora son cuadros de colores; luego se cambian por sprites pixel art.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Acciones = require(ReplicatedStorage:WaitForChild("Acciones"))
local remotoEstado = ReplicatedStorage:WaitForChild("CombateEstado")
local remotoAccion = ReplicatedStorage:WaitForChild("CombateAccion")

local TAM = 56 -- tamaño de cada casilla en píxeles
local ANCHO, ALTO = 8, 6

local COLOR_A = Color3.fromRGB(58, 52, 70)
local COLOR_B = Color3.fromRGB(48, 43, 60)
local COLOR_HEROE = Color3.fromRGB(70, 130, 220)
local COLOR_ENEMIGO = Color3.fromRGB(200, 70, 70)
local COLOR_ALCANCE = Color3.fromRGB(90, 200, 120)

local jugador = Players.LocalPlayer
local pantalla = Instance.new("ScreenGui")
pantalla.Name = "Tablero"
pantalla.ResetOnSpawn = false
pantalla.IgnoreGuiInset = true
pantalla.Parent = jugador:WaitForChild("PlayerGui")

local contenedor = Instance.new("Frame")
contenedor.AnchorPoint = Vector2.new(0.5, 0.5)
contenedor.Position = UDim2.fromScale(0.5, 0.5)
contenedor.Size = UDim2.fromOffset(ANCHO * TAM, ALTO * TAM + 140)
contenedor.BackgroundTransparency = 1
contenedor.Parent = pantalla

-- Se achica solo en pantallas pequeñas
local escala = Instance.new("UIScale")
escala.Parent = contenedor
local camara = workspace.CurrentCamera
local function ajustarEscala()
	escala.Scale = math.min(1, camara.ViewportSize.Y / 540, camara.ViewportSize.X / 480)
end
ajustarEscala()
camara:GetPropertyChangedSignal("ViewportSize"):Connect(ajustarEscala)

local function nuevaEtiqueta(alto, y)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, 0, 0, alto)
	l.Position = UDim2.fromOffset(0, y)
	l.BackgroundTransparency = 1
	l.TextColor3 = Color3.new(1, 1, 1)
	l.Font = Enum.Font.Code
	l.TextSize = 16
	l.Parent = contenedor
	return l
end

local tablero = Instance.new("Frame")
tablero.Size = UDim2.fromOffset(ANCHO * TAM, ALTO * TAM)
tablero.BackgroundColor3 = Color3.fromRGB(20, 18, 28)
tablero.BorderSizePixel = 0
tablero.Parent = contenedor

local info = nuevaEtiqueta(24, ALTO * TAM + 6)
local registro = nuevaEtiqueta(22, ALTO * TAM + 30)
registro.TextSize = 14
registro.TextColor3 = Color3.fromRGB(200, 200, 160)

local filaCartas = Instance.new("Frame")
filaCartas.Size = UDim2.new(1, 0, 0, 52)
filaCartas.Position = UDim2.fromOffset(0, ALTO * TAM + 56)
filaCartas.BackgroundTransparency = 1
filaCartas.Parent = contenedor

local botonTurno = Instance.new("TextButton")
botonTurno.Size = UDim2.new(1, 0, 0, 30)
botonTurno.Position = UDim2.fromOffset(0, ALTO * TAM + 112)
botonTurno.BackgroundColor3 = Color3.fromRGB(120, 90, 40)
botonTurno.TextColor3 = Color3.new(1, 1, 1)
botonTurno.Font = Enum.Font.Code
botonTurno.TextSize = 16
botonTurno.Parent = contenedor

-- Casillas (se crean una sola vez)
local casillas = {}
for y = 1, ALTO do
	casillas[y] = {}
	for x = 1, ANCHO do
		local c = Instance.new("TextButton")
		c.Size = UDim2.fromOffset(TAM - 2, TAM - 2)
		c.Position = UDim2.fromOffset((x - 1) * TAM + 1, (y - 1) * TAM + 1)
		c.AutoButtonColor = false
		c.BorderSizePixel = 0
		c.Font = Enum.Font.Code
		c.TextSize = 14
		c.TextColor3 = Color3.new(1, 1, 1)
		c.Text = ""
		c.Parent = tablero
		c.Activated:Connect(function()
			remotoAccion:FireServer({ tipo = "mover", x = x, y = y })
		end)
		casillas[y][x] = c
	end
end

local ultimoEstado

local function dibujar(s, log)
	ultimoEstado = s
	local h, e = s.unidades.heroe, s.unidades.enemigo

	for y = 1, s.alto do
		for x = 1, s.ancho do
			local c = casillas[y][x]
			local color = ((x + y) % 2 == 0) and COLOR_A or COLOR_B
			local texto = ""
			if h.vida > 0 and h.x == x and h.y == y then
				color = COLOR_HEROE
				texto = h.nombre:sub(1, 1) .. "\n" .. h.vida
			elseif e.vida > 0 and e.x == x and e.y == y then
				color = COLOR_ENEMIGO
				texto = e.nombre:sub(1, 1) .. "\n" .. e.vida
			elseif not s.fin then
				local d = math.abs(x - h.x) + math.abs(y - h.y)
				if d >= 1 and d <= s.movimientos then
					color = color:Lerp(COLOR_ALCANCE, 0.35)
				end
			end
			c.BackgroundColor3 = color
			c.Text = texto
		end
	end

	if s.fin == "victoria" then
		info.Text = "¡VICTORIA!"
	elseif s.fin == "derrota" then
		info.Text = "DERROTA"
	else
		info.Text = ("Turno %d  ·  Movimiento: %d  ·  Vida: %d/%d"):format(s.numTurno, s.movimientos, h.vida, h.max)
	end
	registro.Text = table.concat(log, "  |  ")
	botonTurno.Text = s.fin and "Reiniciar" or "Terminar turno"

	-- Mano de cartas
	filaCartas:ClearAllChildren()
	local n = #s.mano
	for i, id in s.mano do
		local a = Acciones[id]
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1 / n, -6, 1, 0)
		b.Position = UDim2.new((i - 1) / n, 3, 0, 0)
		b.BackgroundColor3 = s.usadas[i] and Color3.fromRGB(50, 50, 50) or Color3.fromRGB(90, 70, 120)
		b.TextColor3 = s.usadas[i] and Color3.fromRGB(130, 130, 130) or Color3.new(1, 1, 1)
		b.Font = Enum.Font.Code
		b.TextSize = 13
		b.Text = ("%s\n%d daño · alcance %d"):format(a.nombre, a.dano, a.alcance)
		b.Parent = filaCartas
		b.Activated:Connect(function()
			remotoAccion:FireServer({ tipo = "carta", indice = i })
		end)
	end
end

botonTurno.Activated:Connect(function()
	local reiniciar = ultimoEstado and ultimoEstado.fin
	remotoAccion:FireServer({ tipo = reiniciar and "reiniciar" or "terminar" })
end)

remotoEstado.OnClientEvent:Connect(dibujar)
remotoAccion:FireServer({ tipo = "pedirEstado" })
