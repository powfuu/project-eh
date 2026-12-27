extends RefCounted

enum Art { ECLIPSE, TIDE, RAIN, PINCER, FAULT }
const BITE:=4.16
const RUN:=4.28
const CHASE_TIME:=.76
const TEMPO:=[Vector3(.88,.24,.56),Vector3(.83,.71,.52),Vector3(1.02,.82,.62),Vector3(.94,.68,.59),Vector3(1.06,CHASE_TIME,.73)]
const RADIUS:=[.72,.42,.38,.35,.47]
const HEIGHT:=[2.52,.62,3.15,2.38,1.08]

static func prepare(e:Dictionary,enraged:bool)->void:
 var style:int=e.get("next_spell",Art.ECLIPSE)
 e.erase("next_spell")
 e.spell=style
 e.fury=enraged
 var tempo:Vector3=TEMPO[style]
 e.wind=tempo.x*(.84 if enraged else 1.)
 e.active=tempo.y
 e.recovery=tempo.z

static func count(e:Dictionary)->int:
 match e.spell:
  Art.RAIN: return 5 if e.fury else 3
  Art.ECLIPSE: return 1
 return 2

static func delay(i:int)->float:
 return floorf((i+1)*.5)*.34

static func offset(style:int,i:int,t:float)->float:
 var d:float=-1. if i%2 else 1.
 match style:
  Art.TIDE: return d*clampf(t,0.,1.)*4.25
  Art.RAIN: return d*floorf((i+1)*.5)*1.48
  Art.PINCER: return d*lerpf(2.94,-.65,smoothstep(0.,1.,t))
 return 0.

# El golpe planta el filo. Si el héroe se ha colado bajo el arma,
# la grieta se abre hacia dentro. Tras el impacto la dirección queda fija.
static func plant(e:Dictionary,player:float)->void:
 e.mark=e.x+e.side*BITE
 e.fault_side=1. if player>=e.mark else -1.
 e.fault_length=clampf(absf(player-e.mark)+.88,1.65,RUN)

static func front(e:Dictionary,t:float)->float:
 return e.mark+e.fault_side*e.fault_length*clampf(t,0.,1.)

static func contains(e:Dictionary,x:float,y:float,t:float)->bool:
 var style:int=e.spell
 if y>HEIGHT[style] or t<0. or t>1.: return false
 for i:int in range(count(e)):
  if style==Art.RAIN and (t<delay(i) or t>delay(i)+.29): continue
  if style==Art.FAULT: return absf(x-front(e,t))<=RADIUS[style]
  if absf(x-e.mark-offset(style,i,t))<=RADIUS[style]: return true
 return false
