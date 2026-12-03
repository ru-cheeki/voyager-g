# Voyager — the battle report: outcome, ships destroyed and lost, salvage, blueprints, maintenance, relief.
class_name ReportDialog
extends VBoxContainer

const SCENE := "res://scenes/dialogs/battle_report.tscn"
var report: Dictionary     # the battle's own report (maintenance, relief)
var summary: Dictionary    # the entry in G.reports (outcome text)

static func open(r: Dictionary) -> void:
	if State.G.reports.is_empty(): return
	var d: ReportDialog = load(SCENE).instantiate()
	d.report = r
	d.summary = State.G.reports[0]
	UI.modal("Battle report", d, [["OK", func(): pass]])

func _ready() -> void:
	var rep := summary
	%Versus.text = "%s vs %s" % [rep.sys, rep.enemy]
	%Outcome.text = rep.outcome
	%Outcome.add_theme_color_override("font_color", Kit.C_GOOD if rep.won else Kit.C_BAD)
	_line(%Destroyed, "Destroyed: " + ", ".join(rep.theirLost), rep.theirLost.size() > 0)
	_line(%Lost, "Lost: " + ", ".join(rep.myLost), rep.myLost.size() > 0)
	var gains := []
	for k in rep.get("gains", {}):
		if rep.gains[k] > 0: gains.append("%s%s" % [DB.D.resources[k].icon, U.amount(k, rep.gains[k])])
	_line(%Salvage, "Salvage: " + " ".join(gains), gains.size() > 0)
	_line(%Blueprints, "Blueprints: " + Ships.bp_text(rep.get("blueprints", {})), rep.get("blueprints", {}).size() > 0)
	%Blueprints.add_theme_color_override("font_color", Color("#b07ae0"))
	_line(%Maint, "In maintenance (Cycles): " + ", ".join(report.get("maint", [])), report.get("maint", []).size() > 0)
	var relief = report.get("relief")
	_line(%Relief, "Relief fleet arrives: " + (", ".join(relief) if relief else ""), relief != null and relief.size() > 0)

func _line(l: Label, text: String, show: bool) -> void:
	l.text = text
	l.visible = show
