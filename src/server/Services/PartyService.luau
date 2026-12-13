-- Choix du starter, soin au centre, changement de créature de tête.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local Formulas = require(Shared.Formulas)
local Remotes = require(script.Parent.Remotes)
local DataService = require(script.Parent.DataService)
local BattleService = require(script.Parent.BattleService)

local PartyService = {}

local function notify(player: Player, text: string)
	Remotes.Notify:FireClient(player, text)
end

local function hookStation(station: Instance)
	local prompt = station:FindFirstChildWhichIsA("ProximityPrompt", true)
	if not prompt then
		return
	end
	prompt.Triggered:Connect(function(player)
		local profile = DataService.get(player)
		if not profile or BattleService.isInBattle(player) then
			return
		end
		for _, c in profile.party do
			c.hp = Formulas.stats(c).maxHp
		end
		DataService.push(player)
		notify(player, "Ton équipe est en pleine forme !")
	end)
end

function PartyService.start()
	Remotes.ChooseStarter.OnServerEvent:Connect(function(player, speciesId)
		local profile = DataService.get(player)
		if not profile or profile.starterChosen then
			return
		end
		if type(speciesId) ~= "string" or not table.find(Config.StarterSpecies, speciesId) then
			return
		end
		profile.starterChosen = true
		table.insert(profile.party, Formulas.newCreature(speciesId, Config.StarterLevel, DataService.newUid()))
		profile.dex.seen[speciesId] = true
		profile.dex.caught[speciesId] = true
		DataService.push(player)
		notify(player, Creatures[speciesId].name .. " rejoint ton aventure ! Marche dans les hautes herbes pour trouver des créatures.")
	end)

	Remotes.SetLead.OnServerEvent:Connect(function(player, index)
		local profile = DataService.get(player)
		if not profile or BattleService.isInBattle(player) then
			return
		end
		if type(index) ~= "number" or index % 1 ~= 0 or index < 2 or index > #profile.party then
			return
		end
		local c = table.remove(profile.party, index)
		table.insert(profile.party, 1, c)
		DataService.push(player)
	end)

	for _, s in CollectionService:GetTagged("HealStation") do
		hookStation(s)
	end
	CollectionService:GetInstanceAddedSignal("HealStation"):Connect(hookStation)
end

return PartyService
