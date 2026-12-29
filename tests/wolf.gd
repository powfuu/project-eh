extends SceneTree

const Game=preload("res://scripts/game.gd")
const Stage=preload("res://scripts/stage.gd")
const Motion=preload("res://scripts/rival_motion.gd")
const T=Game.Tactics
var breed:int

func _initialize()->void:
 call_deferred("run")

func run()->void:
 var g:Game=load("res://scenes/EchoesOfDawn.tscn").instantiate()
 root.add_child(g)
 g.test_mode=true
 g.dev_max_life=false
 g.spawn()
 g.process_mode=Node.PROCESS_MODE_DISABLED
 var stage:Stage=g.get_node("Stage")
 for id:int in [T.WOLF,T.ELDER_WOLF]:
  breed=id
  if breed==T.ELDER_WOLF: check_openings(g)
  assert(is_equal_approx(Game.wolf_mount(id),2.38*(.72 if id==T.WOLF else 1.105*1.20)))
  for hz:int in [30,60,120]:
   if breed==T.ELDER_WOLF: check_sigil(g,stage,hz)
   check_stride(g,stage,hz,T.TEMPO[breed].x*.81)
   check_stride(g,stage,hz,T.pursuit_speed(breed))
   for side:float in [-1.,1.]: check_leap(g,hz,side)
   for move:int in [T.PRIMARY[breed],T.SECONDARY[breed]]+T.EXTRA[breed]:
    if T.marked(move): continue
    for side:float in [-1.,1.]:
     if breed==T.ELDER_WOLF:
      # Misma prueba a media distancia con el filo entre el pecho y el blanco.
      strike(g,stage,move,side,hz,4.7-T.reach(move,breed)-T.contact_margin(breed,move))
     for offset:float in [-.025,.025]:
      strike(g,stage,move,side,hz,offset)
   check_pursuit(g,hz)
   print("PASS Lobo ",breed,", apoyos y contactos interiores y exteriores a ",hz," Hz")
 g.free()
 quit()

func check_openings(g:Game)->void:
 g.foes.clear()
 g.add_creature(breed,g.tile,-13.)
 var e:Dictionary=g.foes[0]
 var mind:=g.rival_mind(e,breed) as Game.RivalMind
 assert(mind.opening in Game.RivalMind.WOLF_OPENINGS)
 for move:int in Game.RivalMind.WOLF_OPENINGS:
  mind.opening=move
  var reach:float=T.reach(move,breed)
  assert(mind.select(e,reach+.1,false,false,0.,false)==-1)
  assert(mind.select(e,reach,false,false,0.,false)==move)
  for gap:float in [1.8,3.8,4.7]:
   assert(mind.select(e,gap,false,false,0.,false) in [T.Move.CUT,T.Move.LOW])
  assert(mind.select(e,1.8,false,true,0.,false)==T.Move.RISE)

func check_stride(g:Game,stage:Stage,hz:int,speed:float)->void:
 g.foes.clear()
 g.add_creature(breed,g.tile,-13.)
 var e:Dictionary=g.foes[0]
 e.arrival=0.
 e.side=1.
 var m:=Motion.new()
 var last:=PackedVector2Array()
 var planted:=[0,0,0,0]
 var dt:=1./hz
 for tick:int in range(3*hz):
  Game.Gait.advance(e,breed,speed*dt,T.TEMPO[breed].x,Game.ENEMY_HEIGHT[e.kind],dt)
  m.present(e,breed,tick*dt)
  var skin:=stage.posed_rival(breed,m).wolf_skin
  if tick==0:
   # Los cuatro tramos de cada pata comparten una fila de vértices.
   for start:int in [1,5,11,15]:
    for joint:int in range(start+1,start+4):
     var row:=skin.ends[joint]
     for order:PackedInt32Array in [skin.indices,skin.attack_order]:
      var linked:=false
      for k:int in range(0,order.size(),3):
       if order[k]<row and order[k+2]>=row:
        linked=true
        break
      assert(linked,"Unión abierta en la pata %d"%start)
  for i:int in range(4):
   var at:=skin.paws[i]
   assert(at.is_finite() and at.y<=.001)
   # Las plantas lejanas apoyan unos píxeles por encima de las cercanas.
   var ground:float=(skin.SOLES[i].y-skin.BASE.y)/skin.SCALE
   if tick>hz and absf(at.y-ground)<.000001 and absf(last[i].y-ground)<.000001:
    var slip:float=(at.x-last[i].x)*Game.wolf_mount(breed)+speed*dt
    assert(absf(slip)<.002,"Deslizamiento %.4f"%slip)
    planted[i]+=1
  last=skin.paws.duplicate()
 for count:int in planted: assert(count>hz*.25)

func strike(g:Game,stage:Stage,move:int,side:float,hz:int,offset:float)->void:
 var dt:=1./hz
 g.foes.clear()
 g.impacts.clear()
 g.add_creature(breed,g.tile,-13.,Vector2(-23.,-3.))
 var e:Dictionary=g.foes[0]
 e.arrival=0.
 e.side=side
 g.x=e.x+side*(T.reach(move,breed)+T.contact_margin(breed,move)+offset)
 g.life=g.max_life
 g.timers.clear()
 var m:=Motion.new()
 m.present(e,breed,0.)
 T.begin(e,breed,move,g.x,Game.creature_gap(e)+Game.FOE_APPROACH_MARGIN)
 assert(T.can_deflect(breed,move))
 assert(not T.in_arc(e,e.x-.12*side,0.))
 var previous:=PackedVector2Array()
 var widest:=0.
 var released:=false
 var peak:=0.
 for i:int in range(1,3*hz):
  g.update_enemy(e,dt)
  m.present(e,breed,i*dt)
  var skin:=stage.posed_rival(breed,m).wolf_skin
  if move==T.Move.RUSH and not previous.is_empty():
   for j:int in range(4):
    assert(previous[j].distance_to(skin.paws[j])*hz<11.,"Doble zancada en la embestida")
  previous=skin.paws.duplicate()
  peak=maxf(peak,e.lift)
  if e.clock<Game.CLAW_START: widest=maxf(widest,skin.tooth.distance_to(skin.lower))
  if not released and e.clock>=Game.CLAW_START:
   released=true
   var reach:float=skin.edge.x*Game.wolf_mount(breed)
   assert(absf(T.span(move,breed)-reach)<.05,"Alcance %d %.3f"%[move,reach])
   assert(e._flow.edge==skin.edge and e.lift<.001)
   if breed==T.ELDER_WOLF:
    var target:float=(g.x-e.x)*side
    assert(target>skin.tooth.x*Game.wolf_mount(breed)+.2,"El hocico sobrepasó el blanco en %d"%move)
    if offset<0.: assert(target<=reach+T.contact_margin(breed,move)+.01)
    var grip:Vector2=skin.axe.grip
    var blade:Vector2=skin.edge
    var frozen:=Motion.new()
    frozen.sample(breed,Motion.State.DEFEAT,move,0.)
    frozen.last_pose(e._flow,breed,.145)
    var statue:=stage.posed_rival(breed,frozen).wolf_skin
    assert(statue.axe.grip.is_equal_approx(grip) and statue.edge.is_equal_approx(blade))
   if breed==T.WOLF and T.closing(move):
    assert(widest>.055 and skin.tooth.distance_to(skin.lower)<.023)
   else: assert(skin.flash>0.)
  if e.clock<=0.: break
 assert(released and e.clock==0.)
 assert((g.life<g.max_life)==(offset<0.),"Daño %d a %.3f, %d Hz"%[move,offset,hz])
 if move==T.Move.POUNCE: assert(absf(peak-T.strike_shape(breed,move).z)<.012)

func check_pursuit(g:Game,hz:int)->void:
 var dt:=1./hz
 for target:float in [-17.48,-16.,-11.7,-9.,-8.5,-8.01]:
  g.foes.clear()
  g.add_creature(breed,g.tile,-13.7)
  var e:Dictionary=g.foes[0]
  e.arrival=0.
  g.x=target
  g.life=g.max_life
  g.timers.clear()
  var limits:=Game.pursuit_bounds(e)
  # Dejar que la IA elija el ataque y haga todo el recorrido.
  for i:int in range(6*hz):
   g.elapsed+=dt
   g.update_enemy(e,dt)
   assert(e.x>=limits.x and e.x<=limits.y)
   assert(is_equal_approx(g.x,target))
   if g.life<g.max_life: break
   assert(e.clock<Game.CLAW_END,"Falló ante un blanco quieto en %.2f"%target)
  assert(g.life<g.max_life,"No se acercó al blanco en %.2f"%target)
 print("PASS Persecución autónoma en seis posiciones ",hz," Hz")

# Una esquiva tras el despegue no puede acortar ni redirigir el salto.
func check_leap(g:Game,hz:int,side:float)->void:
 g.foes.clear()
 g.add_creature(breed,g.tile,-13.,Vector2(-23.,-3.))
 var e:Dictionary=g.foes[0]
 e.arrival=0.
 e.side=side
 e.cool=0.
 e.velocity=side*T.pursuit_speed(breed)
 if breed==T.ELDER_WOLF:
  var mind:=g.rival_mind(e,breed) as Game.RivalMind
  mind.opening=T.Move.POUNCE
 g.x=e.x+side*(T.reach(T.Move.POUNCE,breed)-.07)
 g.timers.clear()
 g.life=g.max_life
 var airborne:=0
 for i:int in range(2*hz):
  g.update_enemy(e,1./hz)
  if e.lift>0.:
   airborne+=1
   g.x=e.origin-side*2.
   g.timers.dash=.15
  if e.clock>=Game.CLAW_START:
   assert(e.move==T.Move.POUNCE and e.side==side)
   assert(absf((e.x-e.origin)*side-T.strike_shape(breed,T.Move.POUNCE).w)<.01,"Salto %.3f de %.3f"%[(e.x-e.origin)*side,e.lunge])
   g.timers.clear()
   assert(absf(float(airborne)/hz-.32)<=1./hz)
   assert(g.life==g.max_life)
   return
 assert(false,"Sin salto largo")

func check_sigil(g:Game,stage:Stage,hz:int)->void:
 check_fault(g,stage,hz)
 check_rituals(g,hz)
 assert(Game.rank_for(T.ELDER_WOLF)=="X" and Game.rank_for(T.SENTINEL)=="S")
 var hud:=stage.boss_display
 var dt:=1./hz
 for dodge:bool in [false,true]:
  g.foes.clear()
  g.timers.clear()
  g.life=g.max_life
  g.add_creature(breed,g.tile,-13.,Vector2(-22.,-4.))
  var e:Dictionary=g.foes[0]
  e.arrival=0.
  e.side=1.
  g.x=-9.
  e.step=3
  var mind:=g.rival_mind(e,breed) as Game.RivalMind
  var move:=mind.select(e,4.,false,false,0.,false)
  assert(move==T.Move.SIGIL and not T.can_deflect(breed,move))
  T.begin(e,breed,move,g.x,Game.creature_gap(e)+Game.FOE_APPROACH_MARGIN)
  if dodge: g.x+=.85
  for i:int in range(2*hz):
   g.update_enemy(e,dt)
   hud.advance(g,dt)
   assert(e.mark==-9.)
   if e.clock<Game.CLAW_START: assert(g.life==g.max_life)
   if e.clock>=Game.CLAW_END: break
  assert((g.life==g.max_life)==dodge)
  assert(hud.opacity==1. and is_same(hud.target,e))
  e.hp=e.max/2
  hud.advance(g,dt)
  assert(hud.meter.target_hp==.5 and hud.meter.trail>hud.meter.hp and hud.meter.hp>.5)
  e.hp=0
  for i:int in range(3*hz): hud.advance(g,dt)
  assert(hud.target.is_empty() and hud.opacity==0.)
 print("PASS Sello fijo, esquiva y barra de jefe a ",hz," Hz")

func check_rituals(g:Game,hz:int)->void:
 g.foes.clear()
 g.add_creature(breed,g.tile,-13.,Vector2(-23.,-3.))
 var boss:Dictionary=g.foes[0]
 boss.side=1.
 boss.arrival=0.
 var ai:=g.rival_mind(boss,breed) as Game.RivalMind
 var seen:Dictionary={}
 for n:int in range(4):
  boss.move=T.Move.CUT
  boss.step+=4
  var move:=ai.select(boss,4.,false,false,0.,false)
  assert(move==T.Move.SIGIL)
  T.begin(boss,breed,move,-9.,1.)
  assert(not seen.has(boss.spell))
  seen[boss.spell]=true
 for style:int in [T.Magic.Art.TIDE,T.Magic.Art.RAIN,T.Magic.Art.PINCER]:
  for safe:bool in [false,true]:
   g.foes.clear()
   g.timers.clear()
   g.life=g.max_life
   g.add_creature(breed,g.tile,-13.,Vector2(-23.,-3.))
   var e:Dictionary=g.foes[0]
   e.arrival=0.
   e.hp=e.max/2
   e.side=1.
   e.next_spell=style
   T.begin(e,breed,T.Move.SIGIL,-9.,1.)
   g.x=-9.
   match style:
    T.Magic.Art.TIDE:
     g.x+=4.9 if safe else 2.
     assert(not T.in_arc(e,-9.+2.125,.7,.5))
    T.Magic.Art.RAIN:
     assert(T.Magic.count(e)==5)
     g.x+=.73 if safe else 2.96
    T.Magic.Art.PINCER:
     if safe: g.x-=3.5
     assert(not T.in_arc(e,-9.,0.,.1))
   for tick:int in range(3*hz):
    g.update_enemy(e,1./hz)
    if e.clock<Game.CLAW_START: assert(g.life==g.max_life)
    if e.clock>=Game.CLAW_END: break
   assert(safe==(g.life==g.max_life),"Hechizo %d, fuera %s"%[style,safe])
 print("PASS Cuatro hechizos, rotación y zonas seguras a ",hz," Hz")

func check_fault(g:Game,stage:Stage,hz:int)->void:
 for side:int in [-1,1]:
  for inside:bool in [false,true]:
   g.foes.clear()
   g.timers.clear()
   g.impacts.clear()
   g.life=g.max_life
   g.add_creature(breed,g.tile,-13.,Vector2(-23.,-3.))
   var e:Dictionary=g.foes[0]
   e.side=side
   e.arrival=0.
   e.step=4
   g.x=e.x+side*6.4
   var ai:=g.rival_mind(e,breed) as Game.RivalMind
   var move:=ai.select(e,6.4,false,false,0.,false)
   var m:=Motion.new()
   m.present(e,breed,0.)
   T.begin(e,breed,move,g.x,Game.creature_gap(e)+Game.FOE_APPROACH_MARGIN)
   assert(move==T.Move.SIGIL and e.spell==T.Magic.Art.FAULT)
   if inside: g.x=e.x+side*2.7
   var landed:=false
   for tick:int in range(3*hz):
    g.update_enemy(e,1./hz)
    m.present(e,breed,tick/float(hz))
    if e.clock<Game.CLAW_START:
     assert(g.impacts.traces.is_empty() and g.life==g.max_life)
     continue
    if not landed:
     landed=true
     var tip:Vector2=stage.posed_rival(breed,m).wolf_skin.edge*Game.wolf_mount(breed)
     assert(absf(tip.x-T.Magic.BITE)<.06 and absf(tip.y)<.06,"Filo %s"%tip)
     assert(e.fault_side==(-side if inside else side))
     var trace:=g.impacts.traces.back() as Game.ImpactField.Trace
     assert(trace.fault and trace.fractures)
     assert(is_equal_approx(trace.x-trace.side*trace.span,e.mark))
     assert(is_equal_approx(trace.x+trace.side*trace.span,T.Magic.front(e,1.)))
     assert(not T.in_arc(e,g.x,0.,0.))
     assert(not T.in_arc(e,T.Magic.front(e,.5),1.2,.5))
    if g.life<g.max_life:
     var progress:float=(e.clock-Game.CLAW_START)/(Game.CLAW_END-Game.CLAW_START)
     assert(absf(g.x-T.Magic.front(e,progress))<=T.Magic.RADIUS[e.spell])
     break
    if e.clock>=Game.CLAW_END: break
   assert(landed and g.life<g.max_life)
 print("PASS Filo, fractura y dirección de la grieta a ",hz," Hz")
