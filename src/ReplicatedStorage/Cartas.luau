-- ReplicatedStorage/Cartas.luau
-- Catálogo de cartas: solo datos, sin lógica. Los jugadores guardan el "id".
-- tipo: "arma" | "armadura" | "poder" | "accesorio"
-- rareza: "comun" | "raro" | "epico" | "legendario"

local Cartas = {
	espada_oxidada = {
		nombre = "Espada oxidada",
		tipo = "arma",
		rareza = "comun",
		nivelRequerido = 1,
		stats = { dano = 3, alcance = 1 },
	},
	baston_de_novato = {
		nombre = "Bastón de novato",
		tipo = "arma",
		rareza = "comun",
		nivelRequerido = 1,
		stats = { dano = 2, alcance = 3 },
	},
	cota_de_cuero = {
		nombre = "Cota de cuero",
		tipo = "armadura",
		rareza = "comun",
		nivelRequerido = 1,
		stats = { defensa = 2 },
	},
	bola_de_fuego = {
		nombre = "Bola de fuego",
		tipo = "poder",
		rareza = "raro",
		nivelRequerido = 3,
		stats = { dano = 5, alcance = 4 },
		efecto = "quemadura",
	},
	hoja_de_los_caidos = {
		nombre = "Hoja de los caídos",
		tipo = "arma",
		rareza = "legendario",
		nivelRequerido = 8,
		stats = { dano = 9, alcance = 1 },
		efecto = "sangrado",
	},
}

return Cartas
