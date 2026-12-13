-- Tests des règles de jeu hors Roblox.  Usage : lune run tests/formulas.luau
local fs = require("@lune/fs")
local luau = require("@lune/luau")

-- Simule les globals Roblox nécessaires aux modules partagés.
local cache = {}
local function fakeScript(name)
	return { Name = name, Parent = setmetatable({}, { __index = function(_, k) return { __module = k } end }) }
end
local function load(name)
	if cache[name] then
		return cache[name]
	end
	local env = setmetatable({
		script = fakeScript(name),
		require = function(m) return load(m.__module) end,
		Color3 = { fromRGB = function(r, g, b) return { r, g, b } end },
	}, { __index = _G })
	local fn = luau.load(fs.readFile("src/shared/" .. name .. ".luau"), { debugName = name, environment = env })
	cache[name] = fn()
	return cache[name]
end

local Formulas = load("Formulas")
local Creatures = load("Creatures")
local Moves = load("Moves")
local Zones = load("Zones")
local TypeChart = load("TypeChart")

-- RNG déterministe
local seed = 12345
local rng = {}
function rng:NextNumber()
	seed = (seed * 1103515245 + 12345) % 2147483648
	return seed / 2147483648
end
function rng:NextInteger(a, b)
	return a + math.floor(self:NextNumber() * (b - a + 1))
end

local passed, failed = 0, 0
local function check(cond, msg)
	if cond then passed += 1 else failed += 1; print("ÉCHEC:", msg) end
end

-- Données cohérentes
local count = 0
for id, s in Creatures do
	count += 1
	check(s.id == id, "id " .. id)
	for _, t in s.types do check(TypeChart.Types[t] ~= nil, id .. " type " .. t) end
	for _, e in s.learnset do check(Moves[e.move] ~= nil, id .. " move " .. e.move) end
end
check(count == 10, "10 créatures")
for zid, z in Zones do
	for _, e in z.entries do check(Creatures[e.species] ~= nil, zid .. " " .. e.species) end
end
for id, m in Moves do check(TypeChart.Types[m.type] ~= nil, "move type " .. id) end

-- Création et stats
local c = Formulas.newCreature("hinokko", 5, "a")
check(c.hp == Formulas.stats(c).maxHp and c.hp > 0, "pv pleins")
check(#c.moves == 2, "hinokko N5 connaît 2 techniques")

-- Efficacité des types
check(TypeChart.multiplier("Braise", { "Seve" }) == 2, "Braise > Sève")
check(TypeChart.multiplier("Onde", { "Braise" }) == 2, "Onde > Braise")
check(TypeChart.multiplier("Braise", { "Seve", "Esprit" }) == 2, "double type")

-- Dégâts : toujours >= 1 si touché, super efficace > normal en moyenne
local target = Formulas.newCreature("mokuri", 5, "b")
local sumFire, sumNeutral = 0, 0
for _ = 1, 500 do
	local r1 = Formulas.damage(c, target, "etincelle_renard", rng)
	local r2 = Formulas.damage(c, target, "coup_de_tete", rng)
	if r1.hit then check(r1.damage >= 1, "dégâts >= 1") end
	sumFire += r1.damage
	sumNeutral += r2.damage
end
check(sumFire > sumNeutral * 1.5, "super efficace frappe plus fort")

-- Capture : plus facile quand PV bas
local wild = Formulas.newCreature("denkoro", 4, "w")
local full = Formulas.captureChance(wild, 1)
wild.hp = 1
local low = Formulas.captureChance(wild, 1)
check(low > full, "capture plus facile à PV bas")
check(full >= 0.02 and low <= 1, "bornes capture")

-- XP / niveaux / techniques
local lvl = Formulas.newCreature("hinokko", 8, "x")
local res = Formulas.grantXp(lvl, Formulas.xpForLevel(9) - lvl.xp)
check(lvl.level == 9 and #res.levels == 1, "montée N9")
check(table.find(lvl.moves, "griffe_vive") ~= nil, "apprend Griffe Vive au N9")
local cap = Formulas.newCreature("hinokko", 49, "y")
Formulas.grantXp(cap, 10 ^ 9)
check(cap.level == 50, "niveau max 50")
check(#cap.moves <= 4, "4 techniques max")

-- Rencontres
local seen = {}
for _ = 1, 2000 do
	local s, l = Formulas.pickEncounter(Zones.Foret.entries, rng)
	seen[s] = true
	check(l >= 5 and l <= 10, "niveau de zone")
end
check(seen.ryuuka == true, "créature rare possible")

print(string.format("%d tests OK, %d échec(s)", passed, failed))
if failed > 0 then error("tests") end
