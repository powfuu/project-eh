extends SceneTree

const Resolve=preload("res://scripts/anime_resolve.gd")

func _initialize()->void:
 run.call_deferred()

func run()->void:
 var stage:Node2D=Node2D.new()
 var resolve:Resolve=Resolve.new()
 root.add_child(stage)
 stage.add_child(resolve)
 resolve.present(.016,true)
 assert(resolve.active and resolve.target.size==root.size*2)
 resolve.present(.016,false)
 assert(not resolve.active)
 for frame:int in 180: resolve.present(1./60.,true)
 assert(resolve.active)
 for frame:int in 60: resolve.present(1./30.,true)
 assert(not resolve.active and resolve.limited)
 resolve._resize()
 resolve.present(.016,true)
 assert(resolve.active)
 resolve.present(.016,false)
 quit()
