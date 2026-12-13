-- Dernière copie du profil reçue du serveur (lecture seule) + signal de changement.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local State = {}
State.profile = nil
State.inBattle = false
State.Changed = Instance.new("BindableEvent")

function State.start()
	Remotes:WaitForChild("ProfileUpdated").OnClientEvent:Connect(function(view)
		State.profile = view
		State.Changed:Fire(view)
	end)
	task.spawn(function()
		local view = Remotes:WaitForChild("GetProfile"):InvokeServer()
		if view and not State.profile then
			State.profile = view
			State.Changed:Fire(view)
		end
	end)
end

return State
