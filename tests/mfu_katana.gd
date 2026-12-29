extends SceneTree

const K=preload("res://scripts/mfu_katana_sheets.gd")
const Motion=preload("res://scripts/mfu_katana_motion.gd")
const Game=K.Game
const Weapon=preload("res://scripts/origin_weapon.gd")
const Reel=preload("res://tools/visor_katana.gd")
var failures:int=0
var count:int=0
var frames:int=0

func check(ok:bool,label:String)->void:
 if not ok:
  failures+=1
  push_error(label)

func verify(sheet:Texture2D)->void:
 count+=1
 var rects:PackedVector4Array=sheet.get_meta("rects")
 var offsets:PackedVector2Array=sheet.get_meta("offsets")
 var heads:PackedVector2Array=sheet.get_meta("heads")
 frames+=rects.size()
 check(offsets.size()==rects.size(),sheet.resource_path)
 for i:int in rects.size():
  var r:Vector4=rects[i]
  var src:=Rect2(r.x,r.y,r.z,r.w)
  check(src.has_area() and Rect2(Vector2.ZERO,sheet.get_size()).encloses(src),sheet.resource_path)
  if not heads.is_empty():
   check(Rect2(offsets[i],src.size).has_point(heads[i]),sheet.resource_path)

func _initialize()->void:
 if not InputMap.has_action(&"heavy_attack"): InputMap.add_action(&"heavy_attack")
 for gait:Array in K.GAIT:
  for sheet:Texture2D in gait: verify(sheet)
 for sheet:Texture2D in K.MOTION:
  if sheet: verify(sheet)
 for sheet:Texture2D in [K.LIGHT_SLASH,K.HEAVY_SLASH,K.COMBO_1,K.COMBO_2,K.COMBO_3,K.COMBO_4,K.PERFECT_PARRY,K.IAI_SLASH,K.FALLING_SLASH,K.SHEATHE,K.UNSHEATHE]:
  verify(sheet)
 for sheet:Texture2D in Reel.PAGES: verify(sheet)
 check(count==42 and frames==1327,"Inventario V13")
 for pose:int in [4,5,6,7,8,9,12,13,14]:
  var total:int=K.MOTION[pose].get_meta("rects").size()
  check(Motion.HIP[pose].size()==(16 if pose==7 else total),"Cadera %d"%pose)
  check(Motion.GRIP[pose].size()==(1 if pose==13 else 16 if pose==7 else total),"Agarre %d"%pose)
  for key:Vector4 in Motion.GRIP[pose]:
   check(key.is_finite() and key.w>0. and key.w<=1.,"Proyección del filo")
 var g:=Game.new()
 g.test_mode=true
 g.auto_move=0
 g.select_starting_hero()
 g.profile={"look":g.night_look.duplicate(),"mfu_base":g.night_look.duplicate()}
 g.profile.look[Game.INITIAL_WEAPON_INDEX]=Weapon.KATANA
 for side:int in [-1,1]:
  for hz:int in [30,60,120]:
   for step:int in 4:
    g.spawn()
    g.foes.clear()
    g.x=-13.
    g.side=side
    g.axe_out=true
    g.add_minion(7,0,g.x+side*1.5)
    var foe:Dictionary=g.foes[0]
    foe.arrival=0.
    foe.stun=5.
    foe.x=g.x+side*Game.creature_gap(foe)
    var hp:int=foe.hp
    for tick:int in hz: g._physics_process(1./hz)
    check(foe.hp==hp and g.hits==0,"Guardia sin daño")
    g.combo=step
    g.timers.chain=.3
    g.attack(step==3)
    var sheet:Texture2D=K.attack_sheet(g)
    check(sheet==[K.COMBO_1,K.COMBO_2,K.COMBO_3,K.COMBO_4][step],"Corte %d"%step)
    var limit:int=hz*2
    while g.hits==0 and limit>0:
     g._physics_process(1./hz)
     limit-=1
    var index:int=K.attack_frame(g,sheet,g.weapon_phase())
    check(g.hits==1 and index in sheet.get_meta("impact"),"Contacto %d / %d Hz / %d / celda %d"%[step,hz,side,index])
   g.spawn()
   g.foes.clear()
   g.side=side
   g.toggle_axe()
   check(g.axe_out and g.remaining("draw")>0.,"Desenvainar")
   g.timers.draw=0.
   g.toggle_axe()
   check(not g.axe_out and g.remaining("draw")>0.,"Envainar")
   for action:int in 3:
    g.spawn()
    g.foes.clear()
    g.x=-13.
    g.side=side
    if action==2: g.start_parry()
    else: g.attack(action==1)
    check(g.axe_out and g.remaining("armed")==0.,"Katana fuera al actuar")
    if action==0: check(K.attack_sheet(g)==K.LIGHT_SLASH,"Primer corte desde la vaina")
    for tick:int in hz*2: g._physics_process(1./hz)
    g.rest_time=Game.MFU_REST_DELAY-.001
    g._physics_process(1./hz)
    check(g.axe_out and g.remaining("draw")==0. and g.rest_time==0.,"Guardia sin envainado automático")
    if action==2:
     g.perform_action(&"jump")
     var airborne:bool=false
     for tick:int in hz*2:
      g._physics_process(1./hz)
      airborne=airborne or not g.grounded
      check(g.axe_out,"Katana en salto")
     check(airborne and g.grounded,"Salto y aterrizaje")
     g.dodge_roll()
     check(g.remaining("dash")>0.,"Inicio de voltereta")
     for tick:int in hz:
      g._physics_process(1./hz)
      check(g.axe_out,"Katana en voltereta")
    g.toggle_axe()
    check(not g.axe_out and g.remaining("draw")>0.,"Envainado manual tras actuar")
   g.spawn()
   g.foes.clear()
   g.axe_out=true
   g.side=side
   for step:int in 4:
    g.request_attack(false)
    check(g.remaining("attack")>0. and K.attack_sheet(g)==[K.COMBO_1,K.COMBO_2,K.COMBO_3,K.COMBO_4][step],"Enlace real %d"%step)
    for tick:int in hz*2:
     if g.remaining("attack")<=0.: break
     g._physics_process(1./hz)
   check(g.katana_fourth and g.remaining("chain")==0.,"Remate de la cadena")
   for gait:int in 3:
    for heavy:bool in [false,true]:
     g.spawn()
     g.foes.clear()
     g.side=side
     g.moving=side if gait else 0
     g.running=gait==2
     g.run_blend=1. if gait==2 else 0.
     if gait==1 and heavy:
      g.axe_out=true
      g.auto_move=side
      for tick:int in ceili(hz*.3): g._physics_process(1./hz)
      check(g.stride_visible(),"Trote antes del fuerte")
     if gait==0: g.timers.mfu_brake=.1
     g.request_attack(heavy)
     var sheet:Texture2D=K.attack_sheet(g)
     if heavy and gait==1:
      check(sheet==K.HEAVY_SLASH and is_equal_approx(g.duel.duration,.60),"Fuerte en parado tras trotar")
      var stop_x:float=g.x
      for tick:int in hz:
       g._physics_process(1./hz)
       if g.remaining("attack")>0.:
        check(g.x==stop_x and g.gait==0. and g.pace==0.,"Apoyo fijo con dirección mantenida")
      check((g.x-stop_x)*side>0.,"Reanudar el trote")
      g.auto_move=0
      continue
     if heavy and gait==2:
      check(sheet==K.FALLING_SLASH and not g.charge_held,"Fuerte en carrera")
      check(K.attack_frame(g,sheet,Game.Duel.impact(true))==23,"Impacto descendente")
      var start_x:float=g.x
      check(is_equal_approx(g.duel.duration,1.10),"Ritmo descendente")
      var previous_frame:int=-1
      for tick:int in hz*2:
       if g.remaining("attack")>0.:
        var cell:int=K.attack_frame(g,sheet,g.weapon_phase())
        check(cell>=previous_frame and cell-previous_frame<=(2 if hz==30 else 1),"Continuidad descendente")
        check(g.cut_active()==(cell in sheet.get_meta("impact")),"Ventana descendente")
        previous_frame=cell
       var last_x:float=g.x
       g._physics_process(1./hz)
       check((g.x-last_x)*side>=-.00001 and absf(g.x-last_x)*hz<8.1*g.combat_scale(),"Avance continuo")
      check(is_equal_approx((g.x-start_x)*side,2.8*g.combat_scale()) and g.remaining("attack")==0.,"Impulso y salida")
      continue
     check(sheet==K.GAIT[gait][K.Action.HEAVY if heavy else K.Action.LIGHT],"Variante de carrera")
     check(K.attack_frame(g,sheet,Game.Duel.impact(heavy))==(26 if heavy else [7,9,6][gait]),"Impacto en carrera")
   g.spawn()
   g.foes.clear()
   g.x=-13.
   g.side=side
   g.add_minion(7,0,g.x+side*1.72)
   var target:Dictionary=g.foes[0]
   target.arrival=0.
   target.stun=5.
   target.hp=500
   target.max=500
   target.x=g.x+side*Game.creature_gap(target)
   for tick:int in hz: g._physics_process(1./hz)
   check(target.hp==500,"Guardia antes del descendente")
   g.moving=side
   g.running=true
   g.run_blend=1.
   Input.action_press(&"heavy_attack")
   g.request_attack(true)
   Input.action_release(&"heavy_attack")
   check(not g.charge_held and g.duel.drive<.01,"Frenada al límite sin carga")
   var contacts:int=0
   for tick:int in hz*2:
    var before:int=target.hp
    g._physics_process(1./hz)
    if target.hp<before:
     contacts+=1
     var slash:Texture2D=K.attack_sheet(g)
     check(slash==K.FALLING_SLASH and K.attack_frame(g,slash,g.weapon_phase()) in slash.get_meta("impact"),"Contacto descendente")
   check(contacts==1,"Un único golpe en carrera")
   for special:Texture2D in [K.FALLING_SLASH,K.IAI_SLASH,K.PERFECT_PARRY]:
    g.spawn()
    g.foes.clear()
    g.side=side
    if special==K.FALLING_SLASH: g.grounded=false
    elif special==K.IAI_SLASH:
     g.combo=1
     g.timers.chain=.3
    else:
     g.add_minion(7,0,g.x+side*1.5)
     g.duel.target=g.foes[0]
     g.timers.counter=.3
    g.attack(special!=K.PERFECT_PARRY)
    check(K.attack_sheet(g)==special and K.attack_frame(g,special,Game.Duel.impact(g.strong)) in special.get_meta("impact"),special.resource_path)
 g.free()
 print("Katana V13 · %d hojas, %d fotogramas, %d fallos"%[count,frames,failures])
 quit(int(failures>0))
