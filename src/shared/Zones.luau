--!strict
-- Tables de rencontre par zone de hautes herbes (attribut "Zone" des parts taggées "TallGrass").
export type Entry = { species: string, weight: number, minLevel: number, maxLevel: number }

local Zones: { [string]: { name: string, entries: { Entry } } } = {
	Prairie = {
		name = "Prairie des Lucioles",
		entries = {
			{ species = "denkoro", weight = 30, minLevel = 2, maxLevel = 5 },
			{ species = "kazemaru", weight = 35, minLevel = 2, maxLevel = 5 },
			{ species = "iwabo", weight = 20, minLevel = 3, maxLevel = 5 },
			{ species = "sakurin", weight = 15, minLevel = 3, maxLevel = 6 },
		},
	},
	Foret = {
		name = "Forêt des Torii",
		entries = {
			{ species = "yamineko", weight = 30, minLevel = 5, maxLevel = 9 },
			{ species = "chochin", weight = 30, minLevel = 5, maxLevel = 9 },
			{ species = "sakurin", weight = 25, minLevel = 6, maxLevel = 9 },
			{ species = "ryuuka", weight = 3, minLevel = 8, maxLevel = 10 },
			{ species = "iwabo", weight = 12, minLevel = 6, maxLevel = 9 },
		},
	},
}

return Zones
