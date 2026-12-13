# Pokanime — Game design (v0.1)

## Boucle de jeu
Explorer → rencontre sauvage dans les hautes herbes → combat au tour par tour → affaiblir puis capturer →
gagner XP/argent → renforcer l'équipe (6 max, surplus en boîte) → zones plus difficiles.

## Types (8 + Neutre)
Braise, Onde, Sève, Volt, Roc, Vent, Ombre, Esprit. ×2 / ×0,5 selon `TypeChart.luau`. STAB ×1,5.

## Créatures (10)
| Nom | Type | Rôle |
|---|---|---|
| Hinokko | Braise | Starter, renard |
| Mizuru | Onde | Starter, loutre samouraï |
| Mokuri | Sève | Starter, tanuki moussu |
| Denkoro | Volt | Prairie |
| Iwabo | Roc | Prairie/Forêt |
| Kazemaru | Vent | Prairie |
| Sakurin | Sève/Esprit | Prairie/Forêt |
| Yamineko | Ombre | Forêt |
| Chōchin | Esprit | Forêt |
| Ryūka | Braise/Vent | Forêt, rare (3 %) |

## Combat
Ordre selon la Vitesse. Dégâts : `((2N/5+2)·Puissance·Atk/Déf)/50+2` × STAB × type × aléatoire 0,85–1 × critique (1/16, ×1,5).
Actions : Attaque, Capsule, Potion (+20 PV), Changement, Fuite (60 %).
Défaite : équipe soignée, retour au centre, −10 % d'argent.

## Capture
Chance = (1 − 2/3·PV/PVmax) × taux/255 × bonus × 1,6 (bornée 2–100 %), 3 secousses.

## Progression
XP pour le niveau N = N³. Niveau max 50. Nouvelles techniques selon le niveau (4 max).

## Sécurité / anti-triche
- Le serveur décide de tout : rencontres (position réelle), dégâts, captures, XP, argent.
- Le client n'envoie que des intentions validées (type, bornes, tour en cours) avec limite de débit.
- Détection des déplacements anormaux (attribut `SpeedFlags`).
- Sauvegarde DataStore avec verrou de session (pas de duplication entre serveurs), autosave 90 s, sauvegarde à la fermeture.

## Feuille de route
1. Illustrations des 10 créatures + carte faite main (tuiles style pixel-art).
2. Évolutions, statuts (brûlure, sommeil…), objets tenus.
3. PNJ dresseurs et 1re arène.
4. Échanges entre joueurs (double confirmation serveur) et combats PvP.
5. Boutique (Robux : cosmétiques uniquement), classements, événements saisonniers.
