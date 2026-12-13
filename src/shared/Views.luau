--!strict
-- Conversion des données serveur en "vues" envoyées au client (lecture seule côté client).
local Creatures = require(script.Parent.Creatures)
local Moves = require(script.Parent.Moves)
local Formulas = require(script.Parent.Formulas)

local Views = {}

function Views.creature(c: Formulas.Creature)
	local s = Creatures[c.species]
	local st = Formulas.stats(c)
	local moves = {}
	for _, id in c.moves do
		local m = Moves[id]
		table.insert(moves, { id = id, name = m.name, type = m.type, power = m.power, accuracy = m.accuracy })
	end
	local cur = Formulas.xpForLevel(c.level)
	local nxt = Formulas.xpForLevel(c.level + 1)
	return {
		uid = c.uid,
		species = c.species,
		name = c.nickname or s.name,
		types = s.types,
		image = s.image,
		level = c.level,
		hp = c.hp,
		maxHp = st.maxHp,
		atk = st.atk,
		def = st.def,
		spd = st.spd,
		xpProgress = math.clamp((c.xp - cur) / math.max(1, nxt - cur), 0, 1),
		moves = moves,
	}
end

function Views.profile(p: any)
	local party = {}
	for _, c in p.party do
		table.insert(party, Views.creature(c))
	end
	local caught = 0
	for _ in p.dex.caught do
		caught += 1
	end
	return {
		money = p.money,
		items = table.clone(p.items),
		party = party,
		boxCount = #p.box,
		starterChosen = p.starterChosen,
		dexCaught = caught,
	}
end

return Views
