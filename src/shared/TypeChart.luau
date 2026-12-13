--!strict
-- Table des types (100 % originale). Attaquant -> Défenseur -> multiplicateur (1 par défaut).
local TypeChart = {}

TypeChart.Types = {
	Neutre = { color = Color3.fromRGB(170, 165, 150), label = "Neutre" },
	Braise = { color = Color3.fromRGB(235, 95, 55), label = "Braise" },
	Onde = { color = Color3.fromRGB(70, 140, 235), label = "Onde" },
	Seve = { color = Color3.fromRGB(85, 190, 90), label = "Sève" },
	Volt = { color = Color3.fromRGB(245, 205, 50), label = "Volt" },
	Roc = { color = Color3.fromRGB(165, 130, 85), label = "Roc" },
	Vent = { color = Color3.fromRGB(150, 210, 225), label = "Vent" },
	Ombre = { color = Color3.fromRGB(95, 70, 130), label = "Ombre" },
	Esprit = { color = Color3.fromRGB(240, 150, 200), label = "Esprit" },
}

local chart: { [string]: { [string]: number } } = {
	Braise = { Seve = 2, Vent = 2, Onde = 0.5, Roc = 0.5, Braise = 0.5 },
	Onde = { Braise = 2, Roc = 2, Seve = 0.5, Onde = 0.5 },
	Seve = { Onde = 2, Roc = 2, Braise = 0.5, Vent = 0.5, Seve = 0.5 },
	Volt = { Onde = 2, Vent = 2, Roc = 0.5, Volt = 0.5 },
	Roc = { Volt = 2, Braise = 2, Seve = 0.5 },
	Vent = { Seve = 2, Esprit = 2, Volt = 0.5, Roc = 0.5 },
	Ombre = { Esprit = 2, Ombre = 0.5 },
	Esprit = { Ombre = 2, Esprit = 0.5 },
}

function TypeChart.multiplier(attackType: string, defenderTypes: { string }): number
	local row = chart[attackType]
	local m = 1
	if row then
		for _, t in defenderTypes do
			m *= row[t] or 1
		end
	end
	return m
end

return TypeChart
