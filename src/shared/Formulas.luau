--!strict
-- Formules pures (stats, dégâts, capture, XP). Aucune dépendance au monde : testables hors Roblox.
local Creatures = require(script.Parent.Creatures)
local Moves = require(script.Parent.Moves)
local TypeChart = require(script.Parent.TypeChart)
local Config = require(script.Parent.Config)

export type Rng = { NextNumber: (any) -> number, NextInteger: (any, number, number) -> number }

export type Creature = {
	uid: string,
	species: string,
	nickname: string?,
	level: number,
	xp: number,
	hp: number,
	moves: { string },
}

export type Stats = { maxHp: number, atk: number, def: number, spd: number }

local Formulas = {}

function Formulas.stats(c: Creature): Stats
	local s = Creatures[c.species]
	assert(s, "espèce inconnue: " .. tostring(c.species))
	local L = c.level
	return {
		maxHp = math.floor(s.base.hp * 2 * L / 100) + L + 10,
		atk = math.floor(s.base.atk * 2 * L / 100) + 5,
		def = math.floor(s.base.def * 2 * L / 100) + 5,
		spd = math.floor(s.base.spd * 2 * L / 100) + 5,
	}
end

-- Les 4 dernières techniques apprises jusqu'à ce niveau.
function Formulas.movesForLevel(speciesId: string, level: number): { string }
	local s = Creatures[speciesId]
	local learned = {}
	for _, entry in s.learnset do
		if entry.level <= level and not table.find(learned, entry.move) then
			table.insert(learned, entry.move)
		end
	end
	while #learned > Config.MovesPerCreature do
		table.remove(learned, 1)
	end
	return learned
end

function Formulas.xpForLevel(level: number): number
	return level * level * level
end

function Formulas.newCreature(speciesId: string, level: number, uid: string): Creature
	local c: Creature = {
		uid = uid,
		species = speciesId,
		level = level,
		xp = Formulas.xpForLevel(level),
		hp = 0,
		moves = Formulas.movesForLevel(speciesId, level),
	}
	c.hp = Formulas.stats(c).maxHp
	return c
end

export type DamageResult = { damage: number, hit: boolean, effectiveness: number, crit: boolean }

function Formulas.damage(attacker: Creature, defender: Creature, moveId: string, rng: Rng): DamageResult
	local move = Moves[moveId]
	assert(move, "technique inconnue: " .. tostring(moveId))
	if rng:NextInteger(1, 100) > move.accuracy then
		return { damage = 0, hit = false, effectiveness = 1, crit = false }
	end
	local a = Formulas.stats(attacker)
	local d = Formulas.stats(defender)
	local aSpecies = Creatures[attacker.species]
	local dSpecies = Creatures[defender.species]
	local stab = if table.find(aSpecies.types, move.type) then 1.5 else 1
	local eff = TypeChart.multiplier(move.type, dSpecies.types)
	local crit = rng:NextNumber() < 1 / 16
	local base = ((2 * attacker.level / 5 + 2) * move.power * a.atk / d.def) / 50 + 2
	local roll = 0.85 + rng:NextNumber() * 0.15
	local dmg = base * stab * eff * roll * (if crit then 1.5 else 1)
	local final = if eff == 0 then 0 else math.max(1, math.floor(dmg))
	return { damage = final, hit = true, effectiveness = eff, crit = crit }
end

-- Probabilité de capture entre 0 et 1.
function Formulas.captureChance(target: Creature, capsuleBonus: number): number
	local maxHp = Formulas.stats(target).maxHp
	local s = Creatures[target.species]
	local hpFactor = 1 - (2 / 3) * (target.hp / maxHp)
	local chance = hpFactor * (s.catchRate / 255) * capsuleBonus * 1.6
	return math.clamp(chance, 0.02, 1)
end

function Formulas.xpReward(defeated: Creature): number
	return math.floor(Creatures[defeated.species].baseXp * defeated.level / 7)
end

-- Ajoute de l'XP ; renvoie la liste des niveaux gagnés et des techniques apprises.
function Formulas.grantXp(c: Creature, amount: number): { levels: { number }, learned: { string } }
	local result = { levels = {}, learned = {} }
	if c.level >= Config.MaxLevel then
		return result
	end
	c.xp += amount
	while c.level < Config.MaxLevel and c.xp >= Formulas.xpForLevel(c.level + 1) do
		local oldMax = Formulas.stats(c).maxHp
		c.level += 1
		table.insert(result.levels, c.level)
		local newMax = Formulas.stats(c).maxHp
		c.hp = math.min(newMax, c.hp + (newMax - oldMax))
		for _, entry in Creatures[c.species].learnset do
			if entry.level == c.level and not table.find(c.moves, entry.move) then
				if #c.moves >= Config.MovesPerCreature then
					table.remove(c.moves, 1) -- simplifié : oublie la plus ancienne
				end
				table.insert(c.moves, entry.move)
				table.insert(result.learned, entry.move)
			end
		end
	end
	return result
end

function Formulas.pickEncounter(entries: { { species: string, weight: number, minLevel: number, maxLevel: number } }, rng: Rng)
	local total = 0
	for _, e in entries do
		total += e.weight
	end
	local roll = rng:NextNumber() * total
	for _, e in entries do
		roll -= e.weight
		if roll <= 0 then
			return e.species, rng:NextInteger(e.minLevel, e.maxLevel)
		end
	end
	local last = entries[#entries]
	return last.species, last.minLevel
end

return Formulas
