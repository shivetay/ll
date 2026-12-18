@tool
extends RefCounted

const Level = preload("res://addons/ll_levels/level.gd")
const Prep = preload("preparation.gd")
const Frontier = preload("frontier.gd")
const Evidence = preload("evidence.gd")
const DEFAULT_BUDGET := 480
const MAX_CANDIDATES := 14

var frontier: Frontier
var contexts := []
var confirmed := {}
var attempts := {}
var current := {}
var context: Dictionary
var budget: int
var cap: int
var rank: int
var report := {}


static func solve(data: Dictionary, limit := DEFAULT_BUDGET, k := 1, count := 5) -> Dictionary:
	var search := new()
	search.start(data, limit, k, count)
	while search.report.code == "":
		search.advance()
	return search.report


func _finish(reason: String) -> void:
	report.code = reason if report.plans.is_empty() else "SOLVED"
	report.limited = reason == "SEARCH_LIMIT"
	report.threshold = Evidence.threshold(report.plans, rank)


## Dowód przez graf z ułatwieniami. Nawet przy dowolnej liczbie wejść po linie
## każde obowiązkowe miejsce musi być osiągalne i mieć drogę do wyjścia.
static func _connected(graph: Level.Castle.Graph, a: String, b: String) -> bool:
	if graph.route(a, b).code == "OK":
		return true
	return graph.can_climb("south", "seal") and graph.route(a, "south").code == "OK" \
		and graph.route("seal", b).code == "OK"


static func _possible(data: Dictionary) -> bool:
	var loc: Dictionary = data.location
	var graph := Level.Castle.execution(data)
	for entry: String in loc.entries:
		if not _connected(graph, entry, loc.exit):
			continue
		var ok := true
		for obj: Dictionary in loc.objects:
			if obj.id in ["desk", "ledger"] and (not _connected(graph, entry, obj.point) \
					or not _connected(graph, obj.point, loc.exit)):
				ok = false
		if ok:
			return true
	return false


func start(data: Dictionary, limit := DEFAULT_BUDGET, k := 1, count := 5) -> void:
	frontier = Frontier.new()
	contexts = []
	confirmed = {}
	attempts = {}
	current = {}
	context = {}
	report = {"code": "", "plans": [], "expanded": 0, "checked": 0, "limited": false}
	budget = limit
	rank = k
	cap = count
	## Godzina szkicu może pochodzić sprzed ostatniej czynności. Nie przesuwaj przyszłego startu.
	if data.get("plan") is Dictionary and data.get("world") is Dictionary \
			and data.plan.get("start_min") is int and data.world.get("minute") is int \
			and data.plan.start_min >= 0 and data.plan.start_min < data.world.minute:
		data = data.duplicate(true)
		data.plan.start_min = data.world.minute
	report.errors = Level.validate(data, false)
	if k < 1 or k > 30 or count < 1 or count > 5 or limit < 0:
		_finish("INVALID_DATA")
		return
	if not report.errors.is_empty():
		for error: Dictionary in report.errors:
			if error.code not in ["VISIT_DEADLINE", "UNKNOWN_TARGET"]:
				_finish("INVALID_DATA")
				return
		_finish("NO_PLAN" if report.errors[0].code == "VISIT_DEADLINE" else "INSUFFICIENT_KNOWLEDGE")
		return
	if not _possible(data):
		_finish("NO_PLAN")
		return
	if limit == 0:
		_finish("SEARCH_LIMIT")
		return
	contexts = Prep.options(data)
	for i in contexts.size():
		var option: Dictionary = contexts[i]
		var view: Level.Castle.View = option.view
		for entry: String in view.entries:
			if entry in data.location.blocked:
				continue
			var cost: int = option.gold + option.minutes / 60
			if view.rules.has("courtyard") and not view.rules.has("observed"):
				cost += 15
			if entry == "south" and Prep.proof_id(view, "wire", option.start * 60, option.start * 60 + 1) == "":
				cost += 80
			frontier.add(i, view, entry, option.start, cost)
	if frontier.queue.is_empty():
		_finish("INSUFFICIENT_KNOWLEDGE")


## Jedno rozwinięcie A* albo jedno rzeczywiste wykonanie. Edytor oddaje sterowanie między porcjami.
func advance() -> void:
	if report.code != "":
		return
	if not current.is_empty():
		Evidence.sample(context, current)
		if current.samples.back().code == "INVALID":
			_finish("INVALID_DATA")
			return
		if current.samples.size() == Evidence.COUNT:
			report.checked += 1
			if current.hits >= Evidence.REQUIRED:
				confirmed[current.method] = true
				report.plans.append(current)
				if confirmed.size() == cap:
					_finish("SOLVED")
			current = {}
		return
	if report.expanded >= budget or report.checked >= MAX_CANDIDATES:
		_finish("SEARCH_LIMIT")
		return
	if frontier.queue.is_empty():
		## Zbiór kart i oczekiwań jest ograniczony. Sam koniec kolejki nie dowodzi niemożliwości.
		_finish("INSUFFICIENT_KNOWLEDGE" if frontier.missing else "SEARCH_LIMIT")
		return
	var node: Dictionary = frontier.queue.pop_back()
	report.expanded += 1
	context = contexts[node.context]
	if not node.finished:
		frontier.expand(node, context.view, context.start)
	else:
		var method := Evidence.method(node)
		## Zwiad lub odpoczynek zmieniają wykonalność, ale nie są nową metodą.
		var key := [method, node.context]
		if confirmed.has(method) or attempts.get(key, 0) >= 2:
			return
		current = Evidence.pack(context, node)
		if current.has("missing"):
			frontier.missing = true
			current = {}
		elif not current.is_empty():
			attempts[key] = attempts.get(key, 0) + 1
