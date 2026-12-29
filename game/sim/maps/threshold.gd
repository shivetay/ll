@tool
extends RefCounted

const COUNT := 32
const REQUIRED := 23


static func threshold(plans: Array, k: int) -> Dictionary:
	var methods := maxi(1, 4 - k / 10)
	var minutes := maxi(1, 5 - k / 8)
	var eligible := 0
	for plan: Dictionary in plans:
		if plan.hits >= REQUIRED and plan.margin_s >= minutes * 60:
			eligible += 1
	var target := 10 + 6 * k
	return {"k": k, "methods": methods, "minutes": minutes, "eligible": eligible, "met": eligible >= methods,
		"target": target, "minimum": (9 * target + 9) / 10, "maximum": 11 * target / 10}
