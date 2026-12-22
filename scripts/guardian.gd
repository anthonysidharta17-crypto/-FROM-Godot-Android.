extends Node
const CAPACITY = 8
var rounds: int = CAPACITY
var reserve: int = 0
func fire_at(target: Node) -> bool:
	if rounds <= 0:
		return false
	rounds -= 1
	if is_instance_valid(target) and target.has_method("stun"):
		target.stun(15.0)
	return true
func reload():
	var count = mini(CAPACITY - rounds, reserve)
	rounds += count
	reserve -= count
