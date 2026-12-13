--!strict
-- Réglages globaux du jeu. Modifier ici pour équilibrer.
local Config = {
	DataStoreName = "Pokanime_Players_v1",
	AutosaveSeconds = 90,
	SessionLockSeconds = 1800, -- un verrou plus vieux que ça est considéré abandonné

	MaxPartySize = 6,
	MaxLevel = 50,
	MovesPerCreature = 4,

	StarterSpecies = { "hinokko", "mizuru", "mokuri" },
	StarterLevel = 5,

	StartingMoney = 500,
	StartingItems = { capsule = 10, potion = 5 },
	PotionHeal = 20,
	CapsuleBonus = 1.0,

	-- Rencontres : un jet tous les EncounterStepStuds parcourus dans les hautes herbes
	EncounterStepStuds = 6,
	EncounterChance = 0.18,
	EncounterCooldownSeconds = 3,

	-- Anti-triche
	MaxActionsPerSecond = 4,
	MaxSpeedStuds = 40, -- vitesse max tolérée (studs/s) avant de soupçonner un téléport

	RunChance = 0.6,
	MoneyPerWinPerLevel = 6,
}

return Config
