extends "res://tests/combat_duels.gd"

# Comparar decisiones con latencia y tres semillas. Una derrota es un dato.
# Un combate que no termina, un rival inactivo o las ayudas sí son errores.
enum Style { LIGHT, GUARD, AGILE, HEAVY }
const HZ:int=120
const DT:float=1./HZ
var style:Style
var seconds:float
var warning:float
var reaction:float
var drank:bool
var decisions:=RandomNumberGenerator.new()
var results:Dictionary[String,Vector4i]={}

func on_cue(key:StringName,_pitch:float)->void:
 if key!=&"warn": return
 warning=seconds
 reaction=decisions.randf_range(.12,.26) if style==Style.GUARD else decisions.randf_range(.10,.21)

func respond(id:int,dt:float)->void:
 wait-=dt
 var d:float=absf(e.x-g.x)
 var toward:int=int(signf(e.x-g.x))
 var close:float=maxf(1.46,Game.creature_gap(e)+.19)
 g.auto_move=toward if d>close else 0
 if wait>0. or g.remaining("freeze")+g.remaining("flinch")>0.: return
 if style==Style.LIGHT:
  if d<2.10 or d<close+.38:
   press(&"light_attack")
   wait=.19
  return
 if style==Style.HEAVY:
  if d<3. or d<close+1.:
   press(&"heavy_attack")
   wait=.48
  return
 if g.remaining("counter")>0. and d<4.2:
  press(&"heavy_attack")
  return
 if warning>0. and seconds-warning>=reaction and g.grounded:
  if style==Style.AGILE and T.strike_shape(id,e.move).y<1.17 and decisions.randf()<.52:
   press(&"jump")
  elif T.can_deflect(id,e.move,e.get("warden",false)) and g.remaining("parry_cd")<=.04:
   press(&"parry")
  else:
   g.auto_move=toward
   press(&"dodge_roll")
  warning=-10.
  return
 if seconds-warning<reaction or e.step==0: return
 if g.life<g.max_life*.32 and g.drinks>0 and not drank and e.clock==0. and d>2.3:
  drank=true
  press(&"use_flask")
  return
 if e.clock>0. and e.clock<Game.CLAW_END and not e.spent: return
 if (d<close+.73 or (d<2.86 and not g.grounded)) and g.energy>=g.attack_cost(false):
  press(&"light_attack")
  wait=decisions.randf_range(.165,.23)

func match_up(id:int,side:int,trial:int,region:int=-1,reserve:Vector2i=Vector2i(-1,-1))->Vector2i:
 setup(id,side,region)
 if reserve.x>=0:
  g.life=reserve.x
  g.drinks=reserve.y
 warning=-10.
 reaction=0.
 drank=false
 decisions.seed=738426+id+trial*325
 g.rival_mind(e,id).rng.seed=927+id+trial*1465
 g.combat_sound.connect(on_cue)
 var taken:int=0
 for tick:int in 42*HZ:
  seconds=tick*DT
  var life:int=g.life
  respond(id,DT)
  g._physics_process(DT)
  if g.life<life: taken+=1
  if e.hp<=0 or g.life<=0 or e not in g.foes: break
 var group:String="Bóveda" if region>=0 else Game.rank_for(id)
 var record:Vector4i=results.get(group,Vector4i.ZERO)
 results[group]=record+Vector4i(1,int(e.hp<=0),g.life,taken)
 if (e.hp>0 and g.life>0) or e.step==0 or g.dev_max_life or g.dev_infinite_roll:
  wrong+=1
  push_error("Estilo %d, rival %d en %d, semilla %d, lado %d. Vida %d, rival %d, ataques %d"%[style,id,region,trial,side,g.life,e.hp,e.step])
 g.combat_sound.disconnect(on_cue)
 var remaining:=Vector2i(g.life if e.hp<=0 else 0,g.drinks)
 g.free()
 runs+=1
 return remaining

# En una serie se conservan vida y frascos. Se recuperan energía y
# resistencia entre rivales, como al esperar fuera de combate.
func series(rank:String)->void:
 var roster:Array[int]=[]
 for id:int in Game.CREATURES.size():
  if Game.rank_for(id)==rank: roster.append(id)
 var survived:=0
 var attempts:=0
 var defeated:=0
 for order:int in 2:
  if order==1: roster.reverse()
  for trial:int in 3:
   for side:int in [-1,1]:
    attempts+=1
    var reserve:=Vector2i(-1,-1)
    for id:int in roster:
     reserve=match_up(id,side,trial,-1,reserve)
     if reserve.x<=0: break
     defeated+=1
    if reserve.x>0: survived+=1
 print("%s · %s · %d/%d series completas, %d victorias"%[Style.keys()[style],rank,survived,attempts,defeated])

func run()->void:
 var consecutive:bool="--series" in OS.get_cmdline_user_args()
 for action:StringName in Game.COMBAT_INPUTS:
  if not InputMap.has_action(action): InputMap.add_action(action)
 for plan:Style in [Style.LIGHT,Style.GUARD,Style.AGILE,Style.HEAVY]:
  style=plan
  results.clear()
  if consecutive:
   series("F")
   series("C")
   continue
  for trial:int in 3:
   for side:int in [-1,1]:
    for id:int in Game.CREATURES.size():
     if Game.rank_for(id) in ["F","C",Game.BOSS_RANK]: match_up(id,side,trial)
    for i:int in Lands.VAULTS.size(): match_up(Lands.VAULTS[i][4],side,trial,Lands.FIRST_VAULT+i)
  for group:String in results:
   var score:Vector4i=results[group]
   print("%s · %s · %d/%d victorias, vida final media %.2f, golpes recibidos por duelo %.2f"%[Style.keys()[style],group,score.y,score.x,float(score.z)/score.x,float(score.w)/score.x])
 print("Estilos de combate · %d duelos, %d fallos"%[runs,wrong])
 quit(int(wrong>0))
