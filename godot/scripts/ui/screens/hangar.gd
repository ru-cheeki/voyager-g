# Voyager — the Hangar: tab buttons (named after their tabs) and the tabs; the open tab updates itself.
extends VBoxContainer

var G: Dictionary:
	get: return State.G

func _ready() -> void:
	for b in %TabButtons.get_children():
		b.pressed.connect(func():
			UI.sel.hangarTab = String(b.name)
			UI.refresh())

func refresh() -> void:
	var tab: String = UI.sel.get("hangarTab", "fleets")
	if tab == "grave" and not Ships.graveyard_on(): tab = "fleets"
	%Summary.text = "%s · hangar %d / %d · upkeep %s⬡/Cycle" % [Txt.plural(G.ships.size(), "ship"), Ships.hangar().size(), Ships.hangar_cap(), U.fmt1(Ships.upkeep())]
	%TabButtons.get_node("grave").visible = Ships.graveyard_on()
	for b in %TabButtons.get_children(): b.theme_type_variation = &"ActiveButton" if b.name == tab else &""
	for t in %Tabs.get_children():
		t.visible = t.name == tab
		if t.visible: t.refresh()
