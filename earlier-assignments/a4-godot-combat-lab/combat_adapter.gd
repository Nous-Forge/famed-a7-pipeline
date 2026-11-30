extends RefCounted
## Equivalent provisional combat adapter. Source engine: ../snippets/combat-engine.js.
const MASK = 0xffffffff
var s: Dictionary

func random_value() -> float:
	s.rngState = (int(s.rngState) + 0x6d2b79f5) & MASK
	var t: int = int(s.rngState)
	t = ((t ^ (t >> 15)) * (t | 1)) & MASK
	t = (t ^ ((t + (((t ^ (t >> 7)) * (t | 61)) & MASK)) & MASK)) & MASK
	return float((t ^ (t >> 14)) & MASK) / 4294967296.0

func shuffled(a: Array) -> Array:
	for i in range(a.size() - 1, 0, -1):
		var j = int(random_value() * (i + 1))
		var temp = a[i]
		a[i] = a[j]
		a[j] = temp
	return a

func note(tab: String, text: String) -> void:
	s.log.append({"n":s.log.size()+1,"round":s.round,"tab":tab,"text":text})

func draw(m: Dictionary, n: int) -> void:
	for _i in range(maxi(0,n)):
		if m.draw.is_empty():
			if m.discard.is_empty(): return
			m.draw = shuffled(m.discard)
			m.discard = []
			note("rules",m.name + " reshuffles discard.")
		m.hand.append(m.draw.pop_front())

func create(data: Dictionary, demo: String, seed_value: int, scenarios: Dictionary = {}) -> Dictionary:
	var variant: Dictionary = data.rules
	for row in scenarios.get("scenarios",[]):
		if row.id == demo: variant = row
	s = {"version":1,"rngState":seed_value & MASK,"handSize":variant.get("handSize",data.rules.handSize),"energyPerTurn":variant.get("energy",data.rules.energy),"round":1,"phase":"crew","over":false,"winner":null,"cards":{},"crew":[],"boss":{},"log":[],"last":{"ok":true}}
	for c in data.cards: s.cards[c.id] = c.duplicate(true)
	for i in range(data.crew.size()):
		var c = data.crew[i]
		var hp = int(floor(c.hp * variant.get("crewHpScale",1) + 0.5))
		s.crew.append({"seat":i,"name":c.name,"role":c.role,"hp":hp,"maxHp":hp,"block":0,"energy":s.energyPerTurn,"deck":c.deck.duplicate(),"draw":shuffled(c.deck.duplicate()),"hand":[],"discard":[]})
	var hp = variant.get("hpPerSeat",data.boss.hpPerSeat) * data.crew.size()
	s.boss = {"name":data.boss.name,"hp":hp,"maxHp":hp,"block":0,"pattern":variant.get("pattern",data.boss.pattern).duplicate(true),"patternIndex":0,"intent":null}
	for m in s.crew: draw(m,s.handSize)
	intent()
	return s

func intent() -> void:
	s.boss.intent = s.boss.pattern[s.boss.patternIndex].duplicate(true)
	note("policy",s.boss.name + " telegraphs " + s.boss.intent.name + ": " + JSON.stringify(s.boss.intent))

func hit(unit: Dictionary, damage: int) -> void:
	var blocked = mini(int(unit.block),damage)
	unit.block -= blocked
	unit.hp = maxi(0,int(unit.hp) - (damage-blocked))
	note("combat",unit.name + " takes " + str(damage-blocked) + " (" + str(blocked) + " blocked). HP " + str(unit.hp))

func alive() -> Array:
	return s.crew.filter(func(m): return m.hp > 0)

func check_end() -> void:
	if s.boss.hp <= 0:
		s.over = true
		s.winner = "crew"
	elif alive().is_empty():
		s.over = true
		s.winner = "boss"
	if s.over: note("policy","Result: " + s.winner + " wins.")

func fail(reason: String) -> bool:
	s.last = {"ok":false,"reason":reason}
	note("rules","Illegal action: " + reason)
	return false

func play(seat: int, card_id: String, target = null) -> bool:
	if s.over: return fail("fight is over")
	if seat < 0 or seat >= s.crew.size(): return fail("unknown seat")
	var m = s.crew[seat]
	if s.phase != "crew" or m.hp <= 0: return fail("inactive seat")
	if not card_id in m.hand: return fail("card is not in hand")
	var c = s.cards[card_id]
	if c.cost > m.energy: return fail("insufficient energy")
	var recipients: Array = []
	match c.target:
		"enemy":
			if target != null and (not target is String or target != "boss"): return fail("enemy card must target boss")
		"self": recipients = [m]
		"allies": recipients = alive()
		"ally":
			if target == null: target = seat
			if not (target is int or target is float): return fail("invalid ally")
			target = int(target)
			if target < 0 or target >= s.crew.size() or s.crew[target].hp <= 0: return fail("invalid ally")
			recipients = [s.crew[target]]
		_: return fail("unknown card target")
	m.energy -= c.cost
	m.hand.remove_at(m.hand.find(card_id))
	m.discard.append(card_id)
	note("combat",m.name + " plays " + c.name + ": " + c.text)
	var e = c.effect
	if e.get("damage",0):
		for r in ([s.boss] if c.target == "enemy" else recipients): hit(r,int(e.damage))
	for r in ([m] if c.target == "enemy" else recipients):
		r.block += e.get("block",0)
		r.hp = mini(int(r.maxHp),int(r.hp + e.get("heal",0)))
	if e.get("draw",0): draw(m,int(e.draw))
	check_end()
	s.last = {"ok":true}
	return true

func end() -> bool:
	if s.over: return fail("fight is over")
	if s.phase != "crew": return fail("not crew phase")
	for m in s.crew:
		m.discard.append_array(m.hand)
		m.hand = []
	s.phase = "boss"
	s.boss.block = 0
	var move = s.boss.intent
	note("combat",s.boss.name + " uses " + move.name)
	s.boss.block += move.get("block",0)
	s.boss.hp = mini(int(s.boss.maxHp),int(s.boss.hp + move.get("heal",0)))
	var targets = alive()
	if move.get("damage",0) and not targets.is_empty():
		if move.target == "random": targets = [targets[int(random_value() * targets.size())]]
		elif move.target == "lowest" or move.target == "highest":
			targets.sort_custom(func(a,b): return a.hp < b.hp if move.target == "lowest" else a.hp > b.hp)
			targets = [targets[0]]
		for m in targets: hit(m,int(move.damage))
	check_end()
	if not s.over:
		s.boss.patternIndex = (int(s.boss.patternIndex) + 1) % s.boss.pattern.size()
		s.round += 1
		s.phase = "crew"
		for m in s.crew:
			m.block = 0
			if m.hp > 0:
				m.energy = s.energyPerTurn
				draw(m,int(s.handSize)-m.hand.size())
		intent()
	s.last = {"ok":true}
	return true

func canonical(value) -> String:
	if value is float and value == floor(value): return str(int(value))
	if value is Dictionary:
		var keys = value.keys()
		keys.sort()
		var parts = PackedStringArray()
		for key in keys: parts.append(JSON.stringify(str(key)) + ":" + canonical(value[key]))
		return "{" + ",".join(parts) + "}"
	if value is Array:
		var parts = PackedStringArray()
		for item in value: parts.append(canonical(item))
		return "[" + ",".join(parts) + "]"
	return JSON.stringify(value)

func state_hash() -> String:
	var state = s.duplicate(true)
	state.erase("log")
	state.erase("last")
	var h: int = 2166136261
	for b in canonical(state).to_utf8_buffer(): h = ((h ^ b) * 16777619) & MASK
	return "%08x" % h
