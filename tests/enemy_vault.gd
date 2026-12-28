extends SceneTree

const Game=preload("res://scripts/game.gd")
var g:=Game.new()
const Tactics=Game.Tactics
var foe:Dictionary

# Coloca al personaje en el aire con el doble salto ya gastado y pendiente de apoyo.
func setup(kind:int,offset:float,height:float,speed:float)->void:
 g.spawn()
 g.x=-13.
 g.foes.clear()
 g.add_minion(kind,0,g.x+offset)
 foe=g.foes[0]
 foe.arrival=0.
 foe.stun=5.
 g.grounded=false
 g.y=height
 g.vy=speed
 g.jump_peak=height
 g.vault_flash_pending=true

func marks()->int:
 var count:int=0
 for event:Dictionary in g.fx: count+=int(event.kind==Game.Feedback.VAULT)
 return count

# El golpe anunciado conserva su dirección al saltar por encima y el rival se gira al recogerlo.
func cross_during_strike(id:int,move:int,facing:int,dt:float)->void:
 setup(id/3,-facing*.5,Game.ENEMY_HEIGHT[id/3]*Game.VAULT_CROWN+.15,-1.)
 foe.form=id%3
 foe.stun=0.
 foe.side=facing
 Tactics.begin(foe,id,move,g.x,Game.body_gap(foe.kind)+.22)
 # El impacto llega cuando el personaje ya ha pasado al otro lado.
 foe.clock=Game.CLAW_START*(1.-.30/foe.wind)
 g.auto_move=-facing
 var life:int=g.life
 var crossed:bool=false
 var struck:bool=false
 for tick:int in range(ceili(2./dt)):
  g._physics_process(dt)
  if foe.step!=1 or foe.clock<=0. or foe.clock>=Game.CLAW_END: break
  assert(foe.side==facing)
  if (g.x-foe.x)*facing< -.09: crossed=true
  if crossed and foe.clock>=Game.CLAW_START: struck=true
 assert(crossed and struck and g.life==life)
 for tick:int in range(3):
  if foe.side!=facing: break
  g._physics_process(dt)
 assert(foe.side==-facing)
 g.auto_move=0

func _init()->void:
 g.test_mode=true
 g.female=true
 g.hero=0
 var look:Array=Game.BASE_LOOK.duplicate()
 look[0]=1
 g.profile={"look":look,"mfu_base":look.duplicate()}
 g.equipped_blessings[1]=Game.Blessing.DOUBLE_JUMP
 for hz:int in [30,60,120]:
  var dt:float=1./hz
  for side:int in [-1,1]:
   setup(Tactics.ELDER_WOLF/3,side*2.0,2.4,-1.)
   foe.form=Tactics.ELDER_WOLF%3
   g.moving=side
   assert(not g.start_vault(foe))
   foe.x=g.x+side*.95
   assert(g.start_vault(foe))
   var entry:float=g.x
   g.timers.vault=Game.VAULT_HOLD_SECONDS*.5
   g.advance_vault()
   assert(absf(g.x-entry)<=.48)
   g.cancel_vault()
   g.moving=0
  for kind:int in range(Game.ENEMY_HEIGHT.size()):
   var crown:float=Game.ENEMY_HEIGHT[kind]*Game.VAULT_CROWN
   for side:int in [-1,1]:
    setup(kind,side*.5,crown+.15,-1.)
    var hp:int=foe.hp
    g._physics_process(dt)
    assert(g.vaulting() and not g.vault_flash_pending)
    var previous:Vector2=Vector2(g.x,g.y)
    var ticks:int=0
    while g.vaulting():
     g._physics_process(dt)
     ticks+=1
     assert(ticks<=ceili(Game.VAULT_SECONDS*hz)+1)
     assert(Vector2(g.x,g.y).distance_to(previous)<=.5)
     previous=Vector2(g.x,g.y)
    # Sale desde la cabeza, con el impulso completo y sin dañar al rival.
    assert(absf(g.y-foe.lift-crown)<.01 and g.vy==Game.MFU_JUMP_SPEED)
    assert(marks()==1 and foe.hp==hp)
    g._physics_process(dt)
    assert(g.y>previous.y and not g.vaulting())
    var landed:int=0
    while not g.grounded and landed<3*hz:
     g._physics_process(dt)
     landed+=1
    # Un solo apoyo por salto.
    assert(g.grounded and marks()<=1 and not g.vault_flash_pending)
  # Pasar muy por encima o lejos no atrae al personaje.
  setup(0,.3,Game.ENEMY_HEIGHT[0]+1.2,5.)
  g._physics_process(dt)
  assert(not g.vaulting() and g.vault_flash_pending)
  setup(0,2.4,Game.ENEMY_HEIGHT[0],-1.)
  g._physics_process(dt)
  assert(not g.vaulting())
  for facing:int in [-1,1]:
   for id:int in [0,4,10]: cross_during_strike(id,Tactics.PRIMARY[id],facing,dt)
   cross_during_strike(Tactics.HOMUNCULUS,Tactics.Move.SWEEP,facing,dt)
  # Desde el borde se apoya al avanzar hacia el rival, no al alejarse.
  for axis:int in [-1,1]:
   setup(3,Game.body_gap(3),Game.ENEMY_HEIGHT[3]*.85,5.)
   g.auto_move=axis
   g._physics_process(dt)
   assert(g.vaulting()==(axis==1))
  g.auto_move=0
  # Sin doble salto pendiente no hay apoyo.
  setup(0,.3,Game.ENEMY_HEIGHT[0],-1.)
  g.vault_flash_pending=false
  g._physics_process(dt)
  assert(not g.vaulting())
  # La muerte del rival, el dash y el reinicio no dejan el apoyo a medias.
  setup(0,.3,Game.ENEMY_HEIGHT[0],-1.)
  g._physics_process(dt)
  foe.hp=0
  for tick:int in range(hz): g._physics_process(dt)
  assert(not g.vaulting())
  setup(0,.3,Game.ENEMY_HEIGHT[0],-1.)
  g._physics_process(dt)
  g.timers.dash=.3
  g._physics_process(dt)
  assert(not g.vaulting())
  setup(0,.3,Game.ENEMY_HEIGHT[0],-1.)
  g._physics_process(dt)
  g.spawn()
  assert(not g.vaulting() and g.remaining("vault")==0.)
  print("PASS Apoyo sobre los rivales a %d Hz"%hz)
 g.free()
 quit()
