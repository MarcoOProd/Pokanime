-- Caméra fixe en vue de dessus légèrement inclinée, faible champ de vision :
-- rendu "2D" façon RPG rétro malgré le moteur 3D.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local CameraController = {}

local OFFSET = Vector3.new(0, 95, 55)
local FOV = 22

function CameraController.start()
	local player = Players.LocalPlayer
	local camera = workspace.CurrentCamera
	RunService:BindToRenderStep("PokanimeCamera", Enum.RenderPriority.Camera.Value + 1, function()
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not root then
			return
		end
		camera.CameraType = Enum.CameraType.Scriptable
		camera.FieldOfView = FOV
		local target = (root :: BasePart).Position
		camera.CFrame = CFrame.lookAt(target + OFFSET, target)
	end)
end

return CameraController
