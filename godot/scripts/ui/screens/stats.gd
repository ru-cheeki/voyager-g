# Voyager — the Statistics screen: the history of stores, rates and empire figures (DATA.statsPresets).
extends ScrollContainer

var D: Dictionary:
	get: return DB.D

func refresh() -> void:
	var mode: String = UI.sel.get("statsMode", "net")
	var preset: int = mini(UI.sel.get("stats", 0), D.statsPresets.size() - 1)
	Kit.clear(%Presets)
	for i in D.statsPresets.size():
		var b := Kit.btn(D.statsPresets[i][0], func():
			UI.sel.stats = i
			UI.refresh())
		if i == preset: b.theme_type_variation = &"ActiveButton"
		%Presets.add_child(b)
	%Presets.add_child(Kit.btn("Per Cycle" if mode == "net" else "Stored", func():
		UI.sel.statsMode = "res" if mode == "net" else "net"
		UI.refresh(), "", "Switch between change per Cycle and amounts stored"))
	var hist: Array = State.G.history
	var cycles := hist.map(func(snap): return snap.c)
	var series := []
	Kit.clear(%Legend)
	for k in D.statsPresets[preset][1]:
		var name := ""
		var col := Color.WHITE
		var vals := []
		if D.resources.has(k):
			name = D.resources[k].name
			col = Color(D.resources[k].color)
			vals = hist.map(func(snap): return snap[mode].get(k, 0.0))
		elif D.statsEmpire.has(k):
			name = D.statsEmpire[k].name
			col = Color(D.statsEmpire[k].color)
			vals = hist.map(func(snap): return snap.get("emp", {}).get(k))
		series.append([name, col, vals])
		%Legend.add_child(Kit.lbl("■ " + name, col))
	%Chart.plot(cycles, series)
	%Hint.visible = hist.size() < 2
