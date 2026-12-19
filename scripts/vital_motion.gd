extends RefCounted

# Presentation state only. The preview never writes player stats.
var hp:=1.0
var trail:=1.0
var stamina:=1.0
var echo:=1.0
var hit:=0.0
var heal:=0.0
var spend:=0.0
var recharge:=0.0
var parry:=0.0
var wound:=0.0
var wound_time:=0.0
var demo:=-1.0
var time:=0.0
var target_hp:=1.0
var target_energy:=1.0

func toggle_preview()->void:
 demo=0.0 if demo<0 else -1.0
 wound=0
 wound_time=0

func impact(amount:int)->void:
 demo=-1
 wound=minf(0.82,wound+amount*0.085)
 wound_time=1.55
 hit=1

func advance(dt:float,health:float,energy:float)->void:
 time+=dt
 hit=maxf(0,hit-dt/0.55)
 heal=maxf(0,heal-dt/0.88)
 spend=maxf(0,spend-dt/0.38)
 recharge=maxf(0,recharge-dt/0.6)
 parry=maxf(0,parry-dt/0.56)
 wound_time=maxf(0,wound_time-dt)
 if wound_time<=0: wound=0
 var h:=maxf(0,health-wound)
 var e:=energy
 if demo>=0:
  demo+=dt
  h=1.0
  e=1.0
  if demo>=0.55: e=0.48
  if demo>=1.05: h=0.68
  if demo>=1.65: e=0.12
  if demo>=2.1: h=0.19
  if demo>=2.65: e=lerpf(0.12,1.0,smoothstep(2.65,4.0,demo))
  if demo>=4.05: h=0.74
  if demo>=5.2: h=1.0
  if demo>=6.5: demo=-1.0
 if h<target_hp:
  hit=1
  heal=0
 elif h>target_hp:
  heal=1
  hit=0
 if e<target_energy:
  spend=1
  recharge=0
 elif e>=1 and target_energy<1:
  recharge=1
 target_hp=h
 target_energy=e
 hp=lerpf(hp,h,1-exp(-dt*(28.0 if h<hp else 8.0)))
 stamina=lerpf(stamina,e,1-exp(-dt*24))
 if hit<0.53: trail=move_toward(trail,hp,dt*1.12)
 if spend<0.62: echo=move_toward(echo,stamina,dt*1.75)
 trail=maxf(trail,hp)
 echo=maxf(echo,stamina)
