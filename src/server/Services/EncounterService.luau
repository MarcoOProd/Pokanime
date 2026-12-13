-- Rencontres sauvages calculées côté serveur à partir de la position réelle du personnage.
-- Le client ne peut pas déclencher (ni éviter) une rencontre en trichant.
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Zones = require(Shared.Zones)
local Formulas = require(Shared.Formulas)
local BattleService = require(script.Parent.BattleService)

local EncounterService = {}

local rng = Random.new()
local tracking: { [Player]: { last: Vector3?, walked: number, cooldownUntil: number } } = {}

local function zoneAt(pos: Vector3): string?
	for _, g in CollectionService:GetTagged("TallGrass") do
		if g:IsA("BasePart") then
			local rel = g.CFrame:PointToObjectSpace(pos)
			local half = g.Size / 2
			if math.abs(rel.X) <= half.X and math.abs(rel.Z) <= half.Z and rel.Y <= half.Y + 6 and rel.Y >= -half.Y - 2 then
				return g:GetAttribute("Zone")
			end
		end
	end
	return nil
end

local TICK = 0.2

function EncounterService.start()
	Players.PlayerRemoving:Connect(function(p)
		tracking[p] = nil
	end)
	BattleService.Ended.Event:Connect(function(player)
		local t = tracking[player]
		if t then
			t.cooldownUntil = os.clock() + Config.EncounterCooldownSeconds
			t.walked = 0
			t.last = nil
		end
	end)

	task.spawn(function()
		while true do
			task.wait(TICK)
			for _, player in Players:GetPlayers() do
				local char = player.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				local t = tracking[player]
				if not t then
					t = { last = nil, walked = 0, cooldownUntil = 0 }
					tracking[player] = t
				end
				if not root or BattleService.isInBattle(player) then
					t.last = nil
					continue
				end
				local pos = (root :: BasePart).Position
				local last = t.last
				t.last = pos
				if not last then
					continue
				end
				local flat = Vector3.new(pos.X - last.X, 0, pos.Z - last.Z).Magnitude
				-- Déplacement anormal (téléport / speed hack) : on ignore et on note.
				if flat > Config.MaxSpeedStuds * TICK * 1.5 then
					player:SetAttribute("SpeedFlags", (player:GetAttribute("SpeedFlags") or 0) + 1)
					continue
				end
				if os.clock() < t.cooldownUntil then
					continue
				end
				local zoneName = zoneAt(pos)
				local zone = zoneName and Zones[zoneName]
				if not zone then
					continue
				end
				t.walked += flat
				while t.walked >= Config.EncounterStepStuds do
					t.walked -= Config.EncounterStepStuds
					if rng:NextNumber() < Config.EncounterChance then
						local species, level = Formulas.pickEncounter(zone.entries, rng)
						t.walked = 0
						BattleService.startWild(player, species, level, zoneName)
						break
					end
				end
			end
		end
	end)
end

return EncounterService
