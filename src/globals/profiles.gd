extends Node
## Who is playing. Everything a player earns belongs to the active profile; volumes and easier colors
## are shared and live in Settings.

## The active profile was switched, or something in it changed.
signal changed

const SLOTS := 4

var active: PlayerProfile

func _ready() -> void:
	active = PlayerProfile.open(Settings.profile_slot)
	if active == null:
		_play_any()

## The profile in a slot from 1 to SLOTS, or null if the slot is free.
func in_slot(slot: int) -> PlayerProfile:
	return active if slot == active.slot else PlayerProfile.open(slot)

## Switches to a slot, starting a new profile if it is free.
func play(slot: int) -> void:
	active = PlayerProfile.open(slot)
	if active == null:
		active = PlayerProfile.create(slot)
	Settings.profile_slot = slot
	changed.emit()

func rename(new_name: String) -> void:
	active.name = new_name
	save()

## Deletes the active profile for good and moves on to another one.
func delete_active() -> void:
	active.delete()
	_play_any()

## Pays out a run. True if it is a new best score.
func finish_run(score: int) -> bool:
	var is_new_best := active.finish_run(score, Settings.easier_colors)
	save()
	return is_new_best

## Buys an item and puts it on. False if there aren't enough points.
func buy(id: String) -> bool:
	if not active.buy(id):
		return false
	wear(id)
	return true

func wear(id: String) -> void:
	active.equip(id)
	save()

func save() -> void:
	active.save()
	changed.emit()

func _play_any() -> void:
	for slot in range(1, SLOTS + 1):
		if PlayerProfile.open(slot):
			play(slot)
			return
	play(1)
