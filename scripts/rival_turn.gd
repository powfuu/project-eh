extends RefCounted

# Giro de los apoyos alrededor de la pelvis. La orientación se guarda al
# iniciar el paso para que un cambio de idea a mitad de giro recorra el
# mismo arco en sentido contrario.
var yaw:=0.
var depth:=0.
var transfer:=0.
var lead:=0.

func sample(heading:float,origin:float,profile:bool=false)->void:
 var angle:=absf(heading)
 var incoming:=1. if heading*origin>=0. else -1.
 yaw=1.-smoothstep(0.,1.,angle)
 depth=sin(.5*PI*yaw)*incoming
 transfer=sin(PI*yaw)*incoming
 lead=1.-smoothstep(0.,.85,angle)
 if profile:
  # Conservar velocidad al pasar por el eje. Un mínimo de velocidad
  # aquí convertía el cruce en dos poses detenidas de perfil.
  lead=1.-angle*(1.16+angle*(.68-.84*angle))

func plant(contact:Vector2,front:bool,span:float,grounded:bool=false)->Vector2:
 var side:=1. if front else -1.
 var toe:=contact
 toe.x=lerpf(contact.x,span*side,yaw)
 # El pie libre despega, barre hacia el centro y vuelve a plantar.
 var step:=maxf(0.,transfer*side)
 toe.x-=side*.025*step
 if grounded: toe.y*=1.-yaw
 toe.y-=.056*step
 return toe

# Trasladar el anclaje de una pieza rígida sin modificar su escala ni su UV.
# Al cruzar el perfil se intercambian las extremidades equivalentes.
# La que se ve por delante queda del mismo lado del tronco.
func paired(point:Vector2,lateral:float)->Vector2:
 return Vector2(lerpf(point.x,lateral,yaw),point.y)

func socket(point:Vector2,lateral:float)->Vector2:
 return Vector2(point.x*(1.-yaw)+lateral*depth,point.y)
