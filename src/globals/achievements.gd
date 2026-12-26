extends Node
## Hands out achievements. They belong to the active profile and are never taken back.
##
## Other systems only report what happened; the rules are all in LIST. Its ids are saved in profiles
## and are meant to be the achievement names on Steam too, so never rename one.

signal unlocked(id: String)

## Each has one rule: buying an item of a `kind`, passing the end of a `stage`, or reaching a `score`
## in a single run.
const LIST := {
	"first_skin": {"name": "Fresh Paint", "text": "Buy your first skin", "kind": Cosmetics.SKIN},
	"first_shape": {"name": "In Good Shape", "text": "Buy your first shape", "kind": Cosmetics.SHAPE},
	"first_trail": {"name": "Leave a Mark", "text": "Buy your first trail", "kind": Cosmetics.TRAIL},
	"first_destruction": {"name": "Clean Break", "text": "Buy your first smash effect", "kind": Cosmetics.DESTRUCTION},
	"stage_1": {"name": "Warmed Up", "text": "Reach the end of stage 1", "stage": 1},
	"stage_2": {"name": "Eyes Open", "text": "Reach the end of stage 2", "stage": 2},
	"stage_3": {"name": "Beyond Belief", "text": "Reach the end of stage 3", "stage": 3},
	"score_100": {"name": "Triple Digits", "text": "100 points in one run", "score": 100},
	"score_500": {"name": "Seeing Clearly", "text": "500 points in one run", "score": 500},
	"score_1000": {"name": "Word Is Truth", "text": "1000 points in one run", "score": 1000},
}

## Unlocked but not shown yet. Kept here because a restart reloads the interface.
var _news: Array[String] = []

func _ready() -> void:
	Profiles.changed.connect(_check_profile)
	_check_profile()

## The run's score so far.
func report_score(score: int) -> void:
	_unlock_where(func(rule: Dictionary) -> bool: return rule.has("score") and score >= rule.score)

## The player went through the gate at the end of a stage.
func report_stage_end(stage: int) -> void:
	_unlock_where(func(rule: Dictionary) -> bool: return rule.get("stage") == stage)

## The next one to show, or "" if there is nothing new.
func take_news() -> String:
	return "" if _news.is_empty() else _news.pop_front()

func count_unlocked() -> int:
	return LIST.keys().filter(Profiles.active.has_achievement).size()

## Purchases, and whatever a profile had already done before achievements existed.
func _check_profile() -> void:
	var profile := Profiles.active
	_unlock_where(func(rule: Dictionary) -> bool: return rule.has("kind") and profile.has_bought(rule.kind))
	report_score(maxi(profile.best_score(false), profile.best_score(true)))

func _unlock_where(is_met: Callable) -> void:
	var fresh: Array[String] = []
	for id: String in LIST:
		if not Profiles.active.has_achievement(id) and is_met.call(LIST[id]):
			Profiles.active.add_achievement(id)
			fresh.append(id)
	if fresh.is_empty():
		return
	_news.append_array(fresh)
	Profiles.save()
	for id in fresh:
		unlocked.emit(id)
