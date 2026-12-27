extends RefCounted
# Touch-only check. Tests actual simultaneous contacts, never the combat buffer.
const T = preload("res://src/input/touch.gd")
const C = preload("res://src/input/commands.gd")
const DIRECTIONS = [2,10,8,9,1,5,4,6]
const LABELS = ["","P","K","S","G","X","","MP","MK","HP","HK","A","T"]

static func create(pad):
	var tasks = []
	for i in range(1,T.layout(pad).size()):
		if i != 6:
			var slot = T.slot(pad,i)
			tasks.append([T.MASK[slot],"Pulsa "+LABELS[slot]])
	tasks.append([C.P|C.K,"Pulsa P + K a la vez"])
	tasks.append([C.D|C.G,"Mantén abajo y pulsa G"])
	tasks.append([C.R|C.S,"Mantén derecha y pulsa S"])
	tasks.append([C.U|C.K,"Mantén arriba y pulsa K"])
	return {"tasks":tasks,"seen":0,"directions":0,"task":0,"rest":false,"peak":0,"presses":0,
		"misses":0,"other":0,"interruptions":0}

static func target(state):
	if state.directions < 8 or state.rest or state.task >= state.tasks.size():
		return 0
	return state.tasks[state.task][0]

static func title(state):
	if state.rest:
		return "Suelta los controles"
	if state.directions < 8:
		return "Recorre las 8 direcciones"
	if state.task < state.tasks.size():
		return state.tasks[state.task][1]
	return "Pulsa pausa para terminar"

static func sample(state,touch,phase,chosen,pad):
	var active = touch.digits.keys().size()
	state.peak = maxi(state.peak,active)
	if phase == 1:
		state.presses += 1
		if chosen < 0:
			state.misses += 1
		elif chosen > 0:
			var button = T.MASK[T.slot(pad,chosen)]
			if (button & target(state)) == 0:
				state.other += 1
	if phase == 3:
		state.interruptions += 1
	if state.rest:
		if active == 0:
			state.rest = false
		return false
	if phase not in [1,2]:
		return false
	if state.directions < 8:
		if active != 1:
			return false
		for i in range(8):
			if touch.stick == DIRECTIONS[i] and (state.seen & (1 << i)) == 0:
				state.seen |= 1 << i
				state.directions += 1
				state.rest = state.directions == 8
				return true
		return false
	var expected = target(state)
	if expected == 0 or touch.pressed != expected:
		return false
	# A single held button combined with a centered floating stick should
	# not validate the one-thumb task until it is performed separately.
	var count = 2 if state.task >= state.tasks.size()-4 else 1
	if active != count:
		return false
	state.task += 1
	state.rest = true
	return true
