class_name DefenseSystem
extends RefCounted
## Spec: features/defenses.feature
## Pure rules for the alternating ink/camouflage defenses and their cooldown.
## Time is passed in as `now` (seconds) so the rules can be tested without
## a running game.

enum Defense { NONE, INK, CAMOUFLAGE }

var ink_charges: int = Tuning.MAX_INK_CHARGES
var last_used: Defense = Defense.NONE
var current_cooldown: float = 0.0

var _last_deploy_time: float = -INF
var _camouflage_ends_at: float = -INF


## The defense the next defense button press will try to deploy. Ink comes first in a level.
func next_defense() -> Defense:
	return Defense.CAMOUFLAGE if last_used == Defense.INK else Defense.INK


func is_ready(now: float) -> bool:
	return cooldown_remaining(now) <= 0.0


func cooldown_remaining(now: float) -> float:
	return maxf(0.0, (_last_deploy_time + current_cooldown) - now)


func is_camouflaged(now: float) -> bool:
	return now < _camouflage_ends_at


func add_ink(amount: int = 1) -> void:
	ink_charges = mini(ink_charges + amount, Tuning.MAX_INK_CHARGES)


## Called when the defense button (or the Left arrow) is pressed. Returns the defense deployed, or NONE during cooldown.
func try_deploy(now: float) -> Defense:
	if not is_ready(now):
		return Defense.NONE

	var defense := next_defense()
	if defense == Defense.INK and ink_charges <= 0:
		defense = Defense.CAMOUFLAGE

	current_cooldown = _cooldown_for_deploy_at(now)
	_last_deploy_time = now
	last_used = defense

	if defense == Defense.INK:
		ink_charges -= 1
	else:
		_camouflage_ends_at = now + Tuning.CAMOUFLAGE_SECONDS

	return defense


func _cooldown_for_deploy_at(now: float) -> float:
	var used_recently := now - _last_deploy_time <= Tuning.RAPID_USE_WINDOW
	if used_recently:
		return current_cooldown * Tuning.COOLDOWN_GROWTH
	return Tuning.BASE_DEFENSE_COOLDOWN
