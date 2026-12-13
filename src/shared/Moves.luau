--!strict
-- Techniques. power = puissance de base, accuracy = précision (0-100).
export type Move = { id: string, name: string, type: string, power: number, accuracy: number, description: string }

local list: { Move } = {
	{ id = "coup_de_tete", name = "Coup de Tête", type = "Neutre", power = 40, accuracy = 100, description = "Une charge simple." },
	{ id = "griffe_vive", name = "Griffe Vive", type = "Neutre", power = 50, accuracy = 95, description = "Un coup de griffe rapide." },
	{ id = "etincelle_renard", name = "Étincelle Renarde", type = "Braise", power = 45, accuracy = 100, description = "Une flammèche jaillit de la queue." },
	{ id = "danse_brasier", name = "Danse du Brasier", type = "Braise", power = 75, accuracy = 90, description = "Un tourbillon de flammes." },
	{ id = "jet_maree", name = "Jet de Marée", type = "Onde", power = 45, accuracy = 100, description = "Un jet d'eau précis." },
	{ id = "lame_ecume", name = "Lame d'Écume", type = "Onde", power = 75, accuracy = 90, description = "Une lame d'eau tranchante." },
	{ id = "fouet_lierre", name = "Fouet de Lierre", type = "Seve", power = 45, accuracy = 100, description = "Des lianes fouettent l'ennemi." },
	{ id = "tempete_petales", name = "Tempête de Pétales", type = "Seve", power = 75, accuracy = 90, description = "Une nuée de pétales coupants." },
	{ id = "decharge", name = "Décharge", type = "Volt", power = 45, accuracy = 100, description = "Une petite décharge." },
	{ id = "eclair_crocs", name = "Crocs Éclair", type = "Volt", power = 70, accuracy = 95, description = "Une morsure électrisante." },
	{ id = "jet_galets", name = "Jet de Galets", type = "Roc", power = 50, accuracy = 90, description = "Lance des pierres." },
	{ id = "poing_montagne", name = "Poing Montagne", type = "Roc", power = 80, accuracy = 85, description = "Un coup lourd comme un rocher." },
	{ id = "rafale", name = "Rafale", type = "Vent", power = 45, accuracy = 100, description = "Un souffle violent." },
	{ id = "lame_zephyr", name = "Lame Zéphyr", type = "Vent", power = 70, accuracy = 95, description = "Une coupe d'air invisible." },
	{ id = "griffe_nocturne", name = "Griffe Nocturne", type = "Ombre", power = 55, accuracy = 95, description = "Frappe depuis l'ombre." },
	{ id = "eclipse", name = "Éclipse", type = "Ombre", power = 80, accuracy = 85, description = "Plonge l'ennemi dans le noir." },
	{ id = "lueur_lanterne", name = "Lueur de Lanterne", type = "Esprit", power = 50, accuracy = 100, description = "Une lumière qui brûle l'âme." },
	{ id = "chant_astral", name = "Chant Astral", type = "Esprit", power = 80, accuracy = 85, description = "Une mélodie venue des étoiles." },
}

local Moves: { [string]: Move } = {}
for _, m in list do
	Moves[m.id] = m
end

return Moves
