-- Crée tous les RemoteEvents/RemoteFunctions dans ReplicatedStorage.Remotes.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EVENTS = {
	"ProfileUpdated", -- S->C
	"BattleStart", -- S->C
	"BattleUpdate", -- S->C
	"BattleEnd", -- S->C
	"Notify", -- S->C
	"ChooseStarter", -- C->S
	"BattleAction", -- C->S
	"SetLead", -- C->S
}
local FUNCTIONS = { "GetProfile" }

local folder = Instance.new("Folder")
folder.Name = "Remotes"

local Remotes = {}
for _, name in EVENTS do
	local e = Instance.new("RemoteEvent")
	e.Name = name
	e.Parent = folder
	Remotes[name] = e
end
for _, name in FUNCTIONS do
	local f = Instance.new("RemoteFunction")
	f.Name = name
	f.Parent = folder
	Remotes[name] = f
end
folder.Parent = ReplicatedStorage

return Remotes
