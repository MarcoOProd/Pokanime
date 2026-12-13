-- Point d'entrée serveur.
local Services = script.Parent:WaitForChild("Services")

require(Services.Remotes)
require(Services.WorldBuilder).build()
require(Services.DataService).start()
require(Services.BattleService).start()
require(Services.EncounterService).start()
require(Services.PartyService).start()

print("[Pokanime] serveur prêt")
