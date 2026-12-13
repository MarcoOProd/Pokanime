# Pokanime

Jeu Roblox de capture de créatures, vue de dessus façon RPG 2D, ambiance animé.
Toutes les créatures, techniques, types et noms sont originaux.

## Démarrage rapide (sans rien installer d'autre que Studio)

1. Installer **Roblox Studio** : https://create.roblox.com/
2. Générer la place avec `rojo build -o Pokanime.rbxl` (le `.rbxl` n'est pas versionné), puis l'ouvrir dans Studio.
3. Appuyer sur **Play** (F5). Choisir un starter, marcher dans les hautes herbes vertes à l'est (Prairie) ou au nord après les torii (Forêt).
4. Pour tester la sauvegarde en Studio : *Game Settings → Security → Enable Studio Access to API Services* (le jeu doit d'abord être publié). Sinon la sauvegarde reste en mémoire.

## Développement avec Rojo (recommandé)

1. Installer Rojo 7.7 (https://rojo.space/docs/v7/getting-started/installation/) et le plugin Rojo dans Studio.
2. `rojo serve` dans ce dossier, puis *Connect* dans le plugin Rojo.
3. Toute modification des fichiers `src/` est synchronisée en direct dans Studio.
4. Regénérer la place : `rojo build -o Pokanime.rbxl`

Tests hors Roblox (avec [Lune](https://lune-org.github.io/docs)) :

```
lune run tests/syntax.luau
lune run tests/formulas.luau
```

## Structure

| Dossier | Contenu |
|---|---|
| `src/shared` | Données et règles pures : `Creatures`, `Moves`, `TypeChart`, `Zones`, `Formulas`, `Config`, `Views` |
| `src/server/Services` | `DataService` (sauvegarde + verrou de session), `BattleService` (combats serveur), `EncounterService` (rencontres), `PartyService` (starter, soin), `WorldBuilder` (carte de démo) |
| `src/client/Controllers` | Caméra 2D, HUD, écran de combat |

## Remplacer la carte de démo

Créer un dossier `Workspace.Map` dans Studio : le générateur ne s'exécute plus.
Taguer (Tag Editor) les parts d'herbes `TallGrass` avec l'attribut `Zone` (`Prairie`, `Foret` ou une nouvelle zone de `Zones.luau`),
et le comptoir de soin `HealStation` (avec un `ProximityPrompt`).

## Ajouter des illustrations

Importer les images (Asset Manager), puis renseigner `image = "rbxassetid://…"` dans `src/shared/Creatures.luau`.
