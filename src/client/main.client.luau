-- Point d'entrée client.
local Controllers = script.Parent:WaitForChild("Controllers")

require(Controllers.State).start()
require(Controllers.CameraController).start()
require(Controllers.HudController).start()
require(Controllers.BattleController).start()
