extends SceneTree

const Game=preload("res://scripts/game.gd")

func _initialize()->void:
 var g:Game=Game.new()
 assert(g.drinks==3)
 g.drinks=5
 assert(g.drinks==3)
 g.selected_blessing=Game.Blessing.EXTRA_FLASKS
 g.toggle_blessing()
 assert(g.drink_capacity==5 and g.drinks==3)
 g.refill_drinks()
 assert(g.drinks==5)
 g.blessing_cursor=2
 g.toggle_blessing()
 assert(g.drinks==5 and g.equipped_blessings.count(g.selected_blessing)==1)
 g.toggle_blessing()
 assert(g.drinks==3 and g.drink_capacity==3)
 g.drinks=0
 g.toggle_blessing()
 assert(g.drinks==0)
 g.selected_blessing=Game.Blessing.DASH
 g.toggle_blessing()
 assert(g.drink_capacity==3)
 g.dev_max_potions=true
 assert(g.drinks==3)
 g.selected_blessing=Game.Blessing.EXTRA_FLASKS
 g.toggle_blessing()
 assert(g.drinks==5)
 g.toggle_blessing()
 assert(g.drinks==3)
 g.dev_max_potions=false
 assert(g.drinks==0)
 g.free()
 quit(0)
