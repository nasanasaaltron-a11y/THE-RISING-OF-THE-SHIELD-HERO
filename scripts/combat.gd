extends RefCounted
## Pure combat rules, shared by the game and headless regression tests.

enum State { MOVE, GUARD, PARRY, BASH, STUN, CAST }
var state: State = State.MOVE
var hp := 180.0
var max_hp := 180.0
var sp := 100.0
var guard_age := 99.0
var guard_held := false
var parry_window := 0.22
var recovery := 0.0
var synergy := 0.0
var parries := 0
var blocks := 0

func tick(dt: float) -> void:
	guard_age += dt
	recovery = maxf(0.0, recovery - dt)
	sp = minf(100.0, sp + dt * (2.0 if guard_held else 8.0))
	if recovery <= 0:
		state = State.PARRY if guard_held and guard_age <= parry_window else (State.GUARD if guard_held else State.MOVE)

func guard(pressed: bool) -> void:
	if pressed and not guard_held and recovery <= 0:
		guard_age = 0.0
	guard_held = pressed

func receive(damage: float, frontal_dot: float, reduction: float, defense: float = 0.0) -> String:
	if guard_held and frontal_dot > 0.3 and recovery <= 0:
		if guard_age <= parry_window:
			sp = minf(100.0, sp + 15.0)
			synergy = minf(100.0, synergy + 25.0)
			parries += 1
			return "parry"
		if sp >= 8.0:
			sp -= 8.0
			hp = maxf(0.0, hp - maxf(1.0, damage - defense * 0.15) * (1.0 - reduction))
			blocks += 1
			return "block"
		state = State.STUN
		recovery = 0.8
	hp = maxf(0.0, hp - maxf(1.0, damage - defense * 0.15))
	return "hit"

func spend(cost: float) -> bool:
	if sp < cost or recovery > 0 or hp <= 0:
		return false
	sp -= cost
	return true
