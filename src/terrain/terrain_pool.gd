class_name TerrainPool
extends Resource
## Every terrain that can appear in a run, and how likely each one is.
##
## A weight says how easy a terrain is: easy ones have a high weight and are common at the start.
## Difficulty turns that around bit by bit. Each weight is raised to the power 1 - difficulty, so at
## 0 the weights count as they are, at 1 all terrains are equally likely, and at 2 a terrain with
## weight 1 is five times as likely as one with weight 5.

## Terrain -> weight. 0 keeps a terrain out of runs.
@export var terrains: Dictionary[PackedScene, float] = {}

func pick(difficulty: float) -> PackedScene:
	var odds := chances(difficulty)
	if odds.is_empty():
		push_error("The terrain pool is empty")
		return null
	var roll := randf()
	for terrain: PackedScene in odds:
		roll -= odds[terrain]
		if roll < 0.0:
			return terrain
	return odds.keys().back()  # rounding left a sliver

## Terrain -> its chance of being next, from 0 to 1.
func chances(difficulty: float) -> Dictionary[PackedScene, float]:
	var odds: Dictionary[PackedScene, float] = {}
	var total := 0.0
	for terrain in terrains:
		if terrain == null or terrains[terrain] <= 0.0:
			continue
		odds[terrain] = pow(terrains[terrain], 1.0 - difficulty)
		total += odds[terrain]
	for terrain in odds:
		odds[terrain] /= total
	return odds
