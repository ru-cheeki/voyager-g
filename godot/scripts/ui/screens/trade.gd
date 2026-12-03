# Voyager — the Trade screen: every trading post found.
extends ScrollContainer

const POST := preload("res://scenes/components/trade_post.tscn")

func _ready() -> void:
	%Intro.text = "Trading posts hide in charted systems. They sell for Crypto Shards ♃ and swap materials at a loss. Stock is restocked every %d Cycles." % int(DB.D.trade.restock)

func refresh() -> void:
	Kit.clear(%Posts)
	%Empty.visible = State.G.trade.is_empty()
	for post in State.G.trade:
		var p := POST.instantiate()
		%Posts.add_child(p)
		p.show_post(post)
