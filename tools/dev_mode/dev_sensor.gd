extends ObstacleSensor
## Takes the place of the player's sensor while dev mode cheats.

## Every color counts as the right one.
var takes_all := false
## Obstacles the player passes through.
var ghosts := {}

func nearby() -> Array[Obstacle]:
	return super().filter(func(obstacle: Obstacle) -> bool: return not ghosts.has(obstacle))

func contact_with(obstacle: Obstacle, player_color: String, heading: int) -> Contact:
	return super(obstacle, obstacle.color_name if takes_all else player_color, heading)

## The player compares colors itself after a slam, so the wrong ones are broken here.
func under_feet() -> Array[Obstacle]:
	var landed_on := super()
	if not takes_all:
		return landed_on
	var player: Player = Game.player
	var matching: Array[Obstacle] = []
	for obstacle in landed_on:
		if obstacle.color_name == player.current_color:
			matching.append(obstacle)
		else:
			player._destroy_obstacle(obstacle, true)
	return matching
