-- ReplicatedStorage/Acciones.luau
-- Acciones que se pueden jugar en combate (lo que da cada carta de equipo).
-- Solo datos. Más adelante, cada carta de Cartas.luau apuntará a estas acciones.

return {
	golpe = { nombre = "Golpe", dano = 2, alcance = 1 },
	tajo = { nombre = "Tajo", dano = 4, alcance = 1 },
	chispa = { nombre = "Chispa", dano = 2, alcance = 3 },
	bola_de_fuego = { nombre = "Bola de fuego", dano = 5, alcance = 4 },
}
