extends RefCounted

const Game=preload("res://scripts/game.gd")
const Duel=Game.Duel
enum Action { PARRY, LIGHT, HEAVY, BASE, BRAKE }
const GAIT:Array=[
 [
  preload("res://art/MFU/KatanaV13/Katana-Guardia-Parry.res"),
  preload("res://art/MFU/KatanaV13/Katana-Guardia-Ligero.res"),
  preload("res://art/MFU/KatanaV13/Katana-Guardia-Fuerte.res")
 ],
 [
  preload("res://art/MFU/KatanaV13/Katana-Trote-Parry.res"),
  preload("res://art/MFU/KatanaV13/Katana-Trote-Ligero.res"),
  preload("res://art/MFU/KatanaV13/Katana-Trote-Fuerte.res"),
  preload("res://art/MFU/KatanaV13/Katana-Trote-Base.res"),
  preload("res://art/MFU/KatanaV13/Katana-Trote-Frenada.res")
 ],
 [
  preload("res://art/MFU/KatanaV13/Katana-Sprint-Parry.res"),
  preload("res://art/MFU/KatanaV13/Katana-Sprint-Ligero.res"),
  preload("res://art/MFU/KatanaV13/Katana-Sprint-Fuerte.res"),
  preload("res://art/MFU/KatanaV13/Katana-Sprint-Base.res"),
  preload("res://art/MFU/KatanaV13/Katana-Sprint-Frenada.res")
 ]
]
# Orden de Stage.MfuPose. La vista frontal del creador no lleva arma.
const MOTION:Array[Texture2D]=[
 null,
 preload("res://art/MFU/KatanaV13/Idle.res"),
 preload("res://art/MFU/KatanaV13/Trote.res"),
 preload("res://art/MFU/KatanaV13/Sprint.res"),
 preload("res://art/MFU/KatanaV13/Salto.res"),
 preload("res://art/MFU/KatanaV13/Voltereta.res"),
 preload("res://art/MFU/KatanaV13/Dash.res"),
 preload("res://art/MFU/KatanaV13/Descanso.res"),
 preload("res://art/MFU/KatanaV13/Levantarse.res"),
 preload("res://art/MFU/KatanaV13/Giro.res"),
 preload("res://art/MFU/KatanaV13/Frenada.res"),
 preload("res://art/MFU/KatanaV13/Herida.res"),
 preload("res://art/MFU/KatanaV13/Retroceso.res"),
 preload("res://art/MFU/KatanaV13/Retroceso-Herida.res"),
 preload("res://art/MFU/KatanaV13/BajarPlataforma.res")
]
const LIGHT_SLASH=preload("res://art/MFU/KatanaV13/Light-Slash.res")
const HEAVY_SLASH=preload("res://art/MFU/KatanaV13/Heavy-Slash.res")
const COMBO_1=preload("res://art/MFU/KatanaV13/Combo-1.res")
const COMBO_2=preload("res://art/MFU/KatanaV13/Combo-2.res")
const COMBO_3=preload("res://art/MFU/KatanaV13/Combo-3.res")
const COMBO_4=preload("res://art/MFU/KatanaV13/Combo-4.res")
const COMBO=preload("res://art/MFU/KatanaV13/Combo.res")
const IAI_SLASH=preload("res://art/MFU/KatanaV13/Iai-Slash.res")
const FALLING_SLASH=preload("res://art/MFU/KatanaV13/Falling-Slash.res")
# Altura de MFU-Katana.json hasta el contacto. En salto la aporta la física.
const FALLING_Y:Array[int]=[0,0,0,0,20,-70,-150,-219,-278,-326,-364,-392,-410,-417,-414,-400,-376,-342,-297,-243,-177,-102,-36,20]
const PERFECT_PARRY=preload("res://art/MFU/KatanaV13/Perfect-Parry.res")
const SHEATHE=preload("res://art/MFU/KatanaV13/Sheathe.res")
const UNSHEATHE=preload("res://art/MFU/KatanaV13/Unsheathe.res")

static func attack_sheet(g:Game)->Texture2D:
 if g.duel.aerial: return FALLING_SLASH if g.strong else LIGHT_SLASH
 if g.katana_fourth: return COMBO_4
 match g.duel.cut:
  Duel.Cut.HEAVY:
   if g.falling_slash: return FALLING_SLASH
  Duel.Cut.REPLY: return PERFECT_PARRY
  Duel.Cut.ECLIPSE,Duel.Cut.LUNGE: return IAI_SLASH
  Duel.Cut.SUNDER: return COMBO_4
  Duel.Cut.RISE: return COMBO_2
  Duel.Cut.THIRD: return COMBO_3
 if g.katana_action_gait!=0 or g.katana_braked:
  return GAIT[g.katana_action_gait][Action.HEAVY if g.strong else Action.LIGHT]
 if g.strong: return HEAVY_SLASH
 return COMBO_1 if g.follow_attack else LIGHT_SLASH

# El reloj de daño manda. Repartir preparación, contacto y vuelta por separado.
static func attack_frame(g:Game,sheet:Texture2D,phase:float)->int:
 var frames:int=sheet.get_meta("rects").size()
 var hits:PackedInt32Array=sheet.get_meta("impact")
 var first:int
 var end:int
 if hits.is_empty():
  first=26 if g.strong else [7,9,6][g.katana_action_gait]
  end=first+2
 else:
  first=hits[0]
  end=hits[-1]+1
 var start:int=7 if sheet==PERFECT_PARRY else (1 if sheet==COMBO_2 or sheet==COMBO_3 or sheet==COMBO_4 else 0)
 var hit:float=Duel.impact(g.strong)
 var recover:float=.51 if g.combo_attack() else .65
 if sheet==FALLING_SLASH and not g.duel.aerial: recover=Game.FALLING_RECOVERY
 # La carga sostenida se detiene con la hoja atrás. Al soltar, acelerar
 # desde la postura alta hasta el contacto sin saltar la preparación.
 if sheet==HEAVY_SLASH and phase<hit-.000001:
  if phase<Game.CHARGE_POSE:
   return clampi(roundi(10.*phase/Game.CHARGE_POSE),0,10)
  var release:float=inverse_lerp(Game.CHARGE_POSE,hit,phase)
  return mini(first-1,10+floori((first-10)*release*(.65+.35*release)))
 if sheet==COMBO_4 and g.katana_fourth:
  start=5 if g.linked_phase>0. else 4
 if g.combo_attack() and phase>=recover and sheet in [COMBO_1,LIGHT_SLASH,COMBO_2,COMBO_3]:
  var timing:Vector3=Game.Combo.TIMES[g.duel.cut]
  var elapsed:float=(phase-recover)*timing.z/(1.-recover)
  var span:float=Game.KATANA_LINK[g.duel.cut]-timing.x-timing.y
  # Llegar a la postura compartida antes de aceptar el siguiente corte.
  if sheet==COMBO_2:
   if elapsed>span: return 9-roundi(2.*smoothstep(span,timing.z,elapsed))
   return mini(9,6+floori(4.*elapsed/span))
  if sheet==COMBO_3: return mini(12,11+floori(elapsed/.022))
  if elapsed<span: return mini(10,9+floori(2.*elapsed/span))
  if sheet==LIGHT_SLASH: return 10+roundi(5.*smoothstep(span,timing.z,elapsed))
  return 10
 if phase<hit-.000001: return clampi(floori(lerpf(start,first,phase/hit)),start,first-1)
 if phase<recover: return clampi(floori(lerpf(first,end,inverse_lerp(hit,recover,phase))),first,end-1)
 return clampi(floori(lerpf(end,frames,inverse_lerp(recover,1.,phase))),end,frames-1)

static func draw_action(stage,at:Vector2,phase:float)->void:
 var g:Game=stage.game
 var sheet:Texture2D
 var index:int
 if phase<1.:
  sheet=attack_sheet(g)
  index=attack_frame(g,sheet,phase)
  if sheet==FALLING_SLASH and not g.duel.aerial and index<FALLING_Y.size():
   # Interpolar la trayectoria entre dibujos sin deformar la silueta.
   var cell:float=phase*23./Duel.impact(true) if index<23 else 23.+3.*inverse_lerp(Duel.impact(true),Game.FALLING_RECOVERY,phase)
   var next_y:float=FALLING_Y[index+1] if index+1<FALLING_Y.size() else 0.
   var lift:float=lerpf(FALLING_Y[index],next_y,clampf(cell-index,0.,1.))
   at.y+=lift*stage.SIZE[0]*stage.u*g.combat_scale()/938.
  # Las hojas parciales terminan con el filo extendido. Recogerlo antes
  # del siguiente enlace usando la continuación del mismo gesto.
  if sheet==IAI_SLASH and index>=18:
   # El final original guarda la hoja. Enlazar la retirada con la guardia.
   sheet=LIGHT_SLASH
   index=clampi(13+floori((index-18)*3./22.),13,15)
  elif sheet==COMBO_1 and phase>=.51:
   sheet=LIGHT_SLASH
   index=attack_frame(g,sheet,phase)
  elif sheet==COMBO_3 and phase>=.51:
   var timing:Vector3=Game.Combo.TIMES[2]
   var elapsed:float=(phase-.51)*timing.z/.49
   var span:float=Game.KATANA_LINK[2]-timing.x-timing.y
   if elapsed>=.044:
    sheet=COMBO_4
    index=1+roundi(4.*inverse_lerp(.044,span,elapsed)) if elapsed<span else 5-roundi(2.*smoothstep(span,timing.z,elapsed))
 elif g.remaining("draw")>0.:
  sheet=UNSHEATHE if g.axe_out else SHEATHE
  index=sample(sheet,1.-g.remaining("draw")/g.katana_draw_time)
 elif g.remaining("riposte")>0.:
  sheet=PERFECT_PARRY
  index=4+mini(2,floori(3.*(1.-g.remaining("riposte")/Game.RIPOSTE_MOTION)))
 elif g.katana_action_gait==0 and not g.katana_braked and g.remaining("parry")>0.:
  sheet=PERFECT_PARRY
  index=clampi(4+floori(3.*(1.-g.remaining("parry")/Game.PARRY_WINDOW)),4,6)
 else:
  sheet=GAIT[g.katana_action_gait][Action.PARRY]
  index=sample(sheet,1.-g.remaining("guard_raise")/Game.PARRY_MOTION)
 draw(stage,at,sheet,index)

static func sample(sheet:Texture2D,phase:float)->int:
 var count:int=sheet.get_meta("rects").size()
 return clampi(floori(phase*count),0,count-1)

static func draw(stage,at:Vector2,sheet:Texture2D,index:int,pose:int=0,pivot:Vector2=Vector2.ZERO,face:int=0,tint:Color=Color.WHITE,echo:bool=false)->void:
 var g:Game=stage.game
 var rect:Vector4=sheet.get_meta("rects")[index]
 var src:=Rect2(rect.x,rect.y,rect.z,rect.w)
 var offset:Vector2=sheet.get_meta("offsets")[index]
 var height:float=stage.SIZE[0]*stage.u*g.profile.look[13]/175.
 var body:=Transform2D(0.,Vector2(g.side if face==0 else face,1)*height/234.5,0.,at)
 var dst:=Rect2(offset-pivot*.5,src.size)
 var armed_motion:bool=g.axe_out and stage.KatanaMotion.GRIP.has(pose)
 if armed_motion:
  sheet=stage.MFU_SHEETS[pose]
  var columns:int=6 if pose==stage.MfuPose.DASH else 8
  var cell:Vector2=sheet.get_size()/Vector2(columns,MOTION[pose].get_meta("rects").size()/columns)
  src=Rect2(Vector2(index%columns,floori(float(index)/columns))*cell,cell)
  dst=Rect2(-pivot*.5,cell*.5)
 if not echo: stage.project_piece(sheet,dst,src,body)
 stage.pose_transform(body)
 if pose==0: tint=stage.lighting(at)
 var hair:int=g.profile.get("mfu_hair",0)
 var mount:Transform2D=body.scaled_local(Vector2.ONE*.5).translated_local(-pivot)
 var dye:Color
 if pose==0 or hair>0:
  dye=Color(stage.CreatorPortrait.hair_color(g.HAIR,g.profile.look[5]),tint.a)
  if pose==0:
   var head:Vector2=sheet.get_meta("heads")[index]
   mount=mount.translated_local(head*2.-Vector2(197,56))
  if pose==stage.MfuPose.ROLL or (pose==stage.MfuPose.TURN and index>=7 and index<=15):
   stage.canvas.draw_set_transform_matrix(mount)
   stage.mfu_hair.draw(stage.canvas,hair,dye,pose,index,stage.world_actors,true)
   stage.canvas.draw_set_transform_matrix(body)
 if not echo and stage.world_actors:
  # Las regiones de katana están recortadas y miden la mitad de la celda lógica.
  var origin:Vector2=src.position-dst.position-pivot*.5
  var sample_axis:float=float(index)
  if pose==0:
   var skull:Vector2=sheet.get_meta("heads")[index]
   origin=src.position+skull-offset-Vector2(197,56)*.5
   # La hoja de acción mide el cráneo desde el apoyo entre ambos pies.
   sample_axis=clampf(atan2(skull.x-8.,maxf(70.,-skull.y-78.)),-.5,.65)
  stage.stage_ink.set_shader_parameter(&"mfu_region",Vector4(origin.x,origin.y,pose,sample_axis))
  stage.stage_ink.set_shader_parameter(&"mfu_bounds",Vector4(src.position.x,src.position.y,src.end.x,src.end.y))
 stage.actor_region(sheet,dst,src,tint,-1,false,true)
 if armed_motion:
  stage.drawn_motion.draw(stage,pose,index,body.translated_local(-pivot*.5),tint,echo)
 if hair>0:
  stage.canvas.draw_set_transform_matrix(mount)
  stage.mfu_hair.draw(stage.canvas,hair,dye,pose if pose!=0 else 1,index if pose!=0 else 0,stage.world_actors)
 stage.mfu_traits(g.profile,mount,pose if pose!=0 else 1,index if pose!=0 else 0,tint)
 stage.canvas.draw_set_transform(Vector2.ZERO)
