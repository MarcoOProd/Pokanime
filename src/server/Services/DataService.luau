-- Sauvegarde des joueurs (DataStore) avec verrou de session pour éviter la duplication
-- de créatures entre serveurs. En Studio sans accès API, bascule en mémoire.
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Views = require(Shared.Views)
local Remotes = require(script.Parent.Remotes)

local PROFILE_VERSION = 1

local DataService = {}
DataService.Loaded = Instance.new("BindableEvent") -- (player)

local profiles: { [Player]: any } = {}
local store: DataStore? = nil
local memoryMode = false

do
	local ok, result = pcall(function()
		local s = DataStoreService:GetDataStore(Config.DataStoreName)
		s:GetAsync("__probe") -- échoue en Studio si l'accès API est désactivé
		return s
	end)
	if ok then
		store = result
	else
		memoryMode = true
		warn("[DataService] DataStore indisponible, sauvegarde en mémoire uniquement :", result)
	end
end

local function template()
	return {
		version = PROFILE_VERSION,
		money = Config.StartingMoney,
		items = table.clone(Config.StartingItems),
		party = {},
		box = {},
		dex = { seen = {}, caught = {} },
		starterChosen = false,
		createdAt = os.time(),
	}
end

-- Ajoute les champs manquants (migrations simples quand on ajoute des données).
local function reconcile(data, tmpl)
	for k, v in tmpl do
		if data[k] == nil then
			data[k] = if type(v) == "table" then table.clone(v) else v
		elseif type(v) == "table" and type(data[k]) == "table" and next(v) ~= nil and #v == 0 then
			reconcile(data[k], v)
		end
	end
	data.version = PROFILE_VERSION
	return data
end

local function keyFor(player: Player)
	return "u_" .. player.UserId
end

local function loadRecord(player: Player)
	if memoryMode or not store then
		return template()
	end
	local attempts = 0
	while true do
		attempts += 1
		local data, locked
		local force = attempts > 6
		local ok, err = pcall(function()
			store:UpdateAsync(keyFor(player), function(record)
				record = record or { data = template() }
				local lock = record.lock
				if not force and lock and lock.jobId ~= game.JobId and os.time() - lock.time < Config.SessionLockSeconds then
					locked = true
					return nil -- annule l'écriture
				end
				locked = false
				record.lock = { jobId = game.JobId, time = os.time() }
				data = record.data
				return record
			end)
		end)
		if ok and data then
			return reconcile(data, template())
		end
		if not ok then
			warn("[DataService] erreur de chargement", player.Name, err)
		end
		if attempts >= 8 or not player.Parent then
			return nil
		end
		task.wait(if locked then 5 else 2)
	end
end

local function saveRecord(player: Player, release: boolean)
	local data = profiles[player]
	if not data or memoryMode or not store then
		return
	end
	for attempt = 1, 3 do
		local ok, err = pcall(function()
			store:UpdateAsync(keyFor(player), function(record)
				record = record or {}
				if record.lock and record.lock.jobId ~= game.JobId then
					return nil -- un autre serveur possède la session : on n'écrase pas
				end
				record.data = data
				record.lock = if release then nil else { jobId = game.JobId, time = os.time() }
				return record
			end)
		end)
		if ok then
			return
		end
		warn("[DataService] erreur de sauvegarde", player.Name, attempt, err)
		task.wait(1)
	end
end

function DataService.get(player: Player)
	return profiles[player]
end

function DataService.newUid(): string
	return HttpService:GenerateGUID(false)
end

function DataService.push(player: Player)
	local p = profiles[player]
	if p then
		Remotes.ProfileUpdated:FireClient(player, Views.profile(p))
	end
end

function DataService.isMemoryMode()
	return memoryMode
end

local function onPlayerAdded(player: Player)
	local data = loadRecord(player)
	if not player.Parent then
		return
	end
	if not data then
		player:Kick("Impossible de charger ta sauvegarde, réessaie dans un instant.")
		return
	end
	profiles[player] = data
	player:SetAttribute("ProfileLoaded", true)
	DataService.Loaded:Fire(player)
	DataService.push(player)
end

local function onPlayerRemoving(player: Player)
	if profiles[player] then
		saveRecord(player, true)
		profiles[player] = nil
	end
end

function DataService.start()
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, p in Players:GetPlayers() do
		task.spawn(onPlayerAdded, p)
	end
	Players.PlayerRemoving:Connect(onPlayerRemoving)

	Remotes.GetProfile.OnServerInvoke = function(player)
		local p = profiles[player]
		return if p then Views.profile(p) else nil
	end

	task.spawn(function()
		while true do
			task.wait(Config.AutosaveSeconds)
			for player in profiles do
				task.spawn(saveRecord, player, false)
			end
		end
	end)

	game:BindToClose(function()
		if RunService:IsStudio() and memoryMode then
			return
		end
		local pending = 0
		for player in profiles do
			pending += 1
			task.spawn(function()
				saveRecord(player, true)
				pending -= 1
			end)
		end
		local t = os.clock()
		while pending > 0 and os.clock() - t < 25 do
			task.wait(0.1)
		end
	end)
end

return DataService
