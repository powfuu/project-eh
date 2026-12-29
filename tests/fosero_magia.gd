extends SceneTree
const G=preload("res://scripts/game.gd")
const T=G.Tactics
func _init()->void:
 for side:int in [-1,1]:
  for move:int in [T.Move.SIGIL,T.Move.WAVE]:
   for evade:bool in [false,true]:
    var g:=G.new()
    g.test_mode=true
    g.tile=0
    g.add_creature(30,0,-13.,Vector2(-24.,-2.))
    var e:Dictionary=g.foes[0]
    e.arrival=0.
    e.side=side
    e.read.side=side
    g.x=e.x+side*3.6
    g.life=g.max_life
    g.timers.clear()
    T.begin(e,30,move,g.x,1.3)
    var mark:float=g.x
    for i:int in 122:
     if i==10: g.x+=side*.55
     if i==44: mark=e.mark
     if i==47 and evade: g.x+=side*1.7
     g.update_enemy(e,1./60.)
     if move==T.Move.SIGIL and i==70:
      if absf(mark-e.x-side*4.15)>=.02 or not is_equal_approx(mark,e.mark):
       g.free()
       push_error("La marca del Fosero no sigue o no se fija a tiempo")
       quit(1)
       return
    if (g.life==g.max_life)!=evade:
     g.free()
     push_error("Contacto incorrecto en el hechizo %d, lado %d" % [move,side])
     quit(1)
     return
    g.free()
 quit()
