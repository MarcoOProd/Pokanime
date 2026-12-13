--!strict
-- Créatures originales d'inspiration animé (folklore japonais, shōnen, magical girl...).
-- image : remplacer par un "rbxassetid://..." une fois les illustrations importées sur Roblox.
export type Species = {
	id: string,
	name: string,
	types: { string },
	base: { hp: number, atk: number, def: number, spd: number },
	catchRate: number, -- 1 (très dur) à 255 (très facile)
	baseXp: number,
	learnset: { { level: number, move: string } },
	description: string,
	image: string,
}

local list: { Species } = {
	{
		id = "hinokko", name = "Hinokko", types = { "Braise" },
		base = { hp = 44, atk = 54, def = 42, spd = 60 }, catchRate = 45, baseXp = 64,
		learnset = { { level = 1, move = "coup_de_tete" }, { level = 1, move = "etincelle_renard" }, { level = 9, move = "griffe_vive" }, { level = 16, move = "danse_brasier" } },
		description = "Petit renard dont la queue s'embrase quand il est fier de lui.", image = "",
	},
	{
		id = "mizuru", name = "Mizuru", types = { "Onde" },
		base = { hp = 50, atk = 48, def = 52, spd = 48 }, catchRate = 45, baseXp = 64,
		learnset = { { level = 1, move = "coup_de_tete" }, { level = 1, move = "jet_maree" }, { level = 9, move = "griffe_vive" }, { level = 16, move = "lame_ecume" } },
		description = "Loutre qui manie un coquillage comme un sabre.", image = "",
	},
	{
		id = "mokuri", name = "Mokuri", types = { "Seve" },
		base = { hp = 54, atk = 46, def = 54, spd = 44 }, catchRate = 45, baseXp = 64,
		learnset = { { level = 1, move = "coup_de_tete" }, { level = 1, move = "fouet_lierre" }, { level = 9, move = "jet_galets" }, { level = 16, move = "tempete_petales" } },
		description = "Tanuki couvert de mousse, il dort sous les racines.", image = "",
	},
	{
		id = "denkoro", name = "Denkoro", types = { "Volt" },
		base = { hp = 38, atk = 52, def = 36, spd = 70 }, catchRate = 150, baseXp = 50,
		learnset = { { level = 1, move = "coup_de_tete" }, { level = 3, move = "decharge" }, { level = 12, move = "eclair_crocs" } },
		description = "Chiot hyperactif ; ses oreilles crépitent par temps d'orage.", image = "",
	},
	{
		id = "iwabo", name = "Iwabo", types = { "Roc" },
		base = { hp = 55, atk = 58, def = 70, spd = 20 }, catchRate = 140, baseXp = 56,
		learnset = { { level = 1, move = "coup_de_tete" }, { level = 4, move = "jet_galets" }, { level = 14, move = "poing_montagne" } },
		description = "Petit golem qui médite immobile pendant des années.", image = "",
	},
	{
		id = "kazemaru", name = "Kazemaru", types = { "Vent" },
		base = { hp = 40, atk = 50, def = 38, spd = 72 }, catchRate = 190, baseXp = 48,
		learnset = { { level = 1, move = "griffe_vive" }, { level = 3, move = "rafale" }, { level = 13, move = "lame_zephyr" } },
		description = "Hirondelle masquée, rapide comme un ninja.", image = "",
	},
	{
		id = "yamineko", name = "Yamineko", types = { "Ombre" },
		base = { hp = 45, atk = 60, def = 40, spd = 62 }, catchRate = 90, baseXp = 60,
		learnset = { { level = 1, move = "griffe_vive" }, { level = 5, move = "griffe_nocturne" }, { level = 18, move = "eclipse" } },
		description = "Chat noir à deux queues qui disparaît dans les ombres.", image = "",
	},
	{
		id = "chochin", name = "Chōchin", types = { "Esprit" },
		base = { hp = 50, atk = 55, def = 45, spd = 45 }, catchRate = 90, baseXp = 60,
		learnset = { { level = 1, move = "coup_de_tete" }, { level = 5, move = "lueur_lanterne" }, { level = 18, move = "chant_astral" } },
		description = "Lanterne de papier animée qui guide les voyageurs égarés.", image = "",
	},
	{
		id = "sakurin", name = "Sakurin", types = { "Seve", "Esprit" },
		base = { hp = 42, atk = 50, def = 42, spd = 58 }, catchRate = 120, baseXp = 55,
		learnset = { { level = 1, move = "fouet_lierre" }, { level = 6, move = "lueur_lanterne" }, { level = 15, move = "tempete_petales" } },
		description = "Papillon aux ailes de cerisier, symbole du printemps.", image = "",
	},
	{
		id = "ryuuka", name = "Ryūka", types = { "Braise", "Vent" },
		base = { hp = 58, atk = 70, def = 55, spd = 65 }, catchRate = 25, baseXp = 110,
		learnset = { { level = 1, move = "etincelle_renard" }, { level = 1, move = "rafale" }, { level = 10, move = "lame_zephyr" }, { level = 20, move = "danse_brasier" } },
		description = "Dragonnet céleste très rare, aperçu au-dessus des forêts.", image = "",
	},
}

local Creatures: { [string]: Species } = {}
for _, s in list do
	Creatures[s.id] = s
end

return Creatures
