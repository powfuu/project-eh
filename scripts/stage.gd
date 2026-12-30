extends Node2D
const ImpactArt=preload("res://scripts/impact_art.gd")
const RivalArt=preload("res://scripts/rival_art.gd")
const Game=preload("res://scripts/game.gd")
const CombatFX=preload("res://scripts/combat_fx.gd")
const SoulFX=preload("res://scripts/soul_fx.gd")
var soul_fx:=SoulFX.new()
const AshDust=preload("res://scripts/ash_dust.gd")
var ash_dust:=AshDust.new()
var soul_heart:Vector2
var soul_turn:=preload("res://scripts/soul_turn.gd").new()
const Duel=Game.Duel
const KatanaSheets=preload("res://scripts/mfu_katana_sheets.gd")
const KatanaMotion=preload("res://scripts/mfu_katana_motion.gd")
static var drawn_motion:=KatanaMotion.new(KatanaSheets.MOTION[1],KatanaSheets.LIGHT_SLASH)
const TravelClothes:=preload("res://scripts/travel_clothes.gd")

const GOLD:=Color("cbb383")
const STAMINA_GOLD: Color = preload("res://scripts/menu_item.gd").STAMINA_GOLD
const WHITE:=Color("f2f2f2")
const INK:=Color("000000d9")
const AQUA:=Color("a5d9d4")
const ART:=["","","","","","","","cel2","cel3","cel4","deflect","","","limbs","","","","","caravan","regalia","armory","","","hd2","hd3","hd4","cayn_plate","cayn_plain","cayn_f","origins","choices"]
const CELS:=[
[],
[],
[[87,13,102,261,0.5,1],[335,12,102,261,0.5,1],[569,25,128,247,0.524,0.946],[801,44,148,227,0.536,0.868],[31,320,197,217,0.54,0.84],[306,320,153,217,0.53,0.84],[569,311,153,226,0.476,0.886],[798,300,189,236,0.538,0.913],[22,564,225,218,0.52,0.86],[330,568,129,213,0.54,0.823],[567,566,154,214,0.49,0.85],[796,551,200,221,0.539,0.886],[53,859,151,176,0.529,0.702],[310,804,155,221,0.49,0.864],[554,782,156,242,0.477,0.95],[813,799,165,232,0.463,0.905],[34,1071,183,207,0.45,0.82],[284,1037,144,240,0.532,0.94],[499,1074,250,201,0.417,0.817],[768,1089,232,187,0.465,0.76],[40,1286,155,229,0.465,0.894],[263,1346,243,167,0.438,0.68],[542,1296,168,217,0.554,0.899],[786,1361,196,152,0.544,0.66],[38,596,160,242,0.475,0.916],[308,592,174,246,0.47,0.94],[549,597,248,241,0.438,0.88],[877,594,172,244,0.512,0.92]],
[[75,7,126,272,0.52,1],[318,7,144,269,0.577,1],[557,20,173,255,0.61,0.948],[798,37,202,238,0.561,0.88],[20,298,214,236,0.553,0.875],[298,301,194,236,0.513,0.864],[574,297,166,239,0.487,0.88],[815,293,181,245,0.532,0.91],[25,558,222,227,0.563,0.86],[310,559,182,226,0.503,0.851],[583,558,157,227,0.479,0.87],[811,547,188,243,0.525,0.91],[60,863,163,184,0.504,0.7],[303,808,166,214,0.511,0.84],[539,791,171,250,0.5,0.942],[816,807,156,241,0.517,0.91],[40,1076,171,220,0.525,0.87],[296,1049,152,247,0.538,0.979],[519,1086,230,209,0.437,0.83],[777,1102,218,192,0.513,0.76],[33,1310,161,218,0.553,0.89],[261,1355,251,171,0.438,0.689],[527,1308,196,218,0.528,0.88],[782,1349,201,178,0.559,0.716],[28,851,172,257,0.555,0.92],[299,844,163,264,0.537,0.947],[514,856,249,252,0.47,0.91],[866,851,178,256,0.545,0.93]],
[[65,3,126,244,0.615,1],[318,2,126,245,0.615,1],[563,17,135,230,0.602,0.94],[800,37,168,210,0.536,0.867],[19,281,187,209,0.56,0.868],[274,291,192,199,0.57,0.816],[556,280,164,211,0.53,0.853],[805,269,186,222,0.51,0.91],[28,529,192,210,0.567,0.867],[301,540,177,200,0.55,0.829],[561,530,171,209,0.54,0.865],[820,520,184,225,0.53,0.92],[46,836,150,176,0.56,0.72],[305,783,146,222,0.532,0.91],[554,763,154,238,0.51,0.968],[813,776,147,230,0.562,0.941],[24,1052,166,196,0.6,0.82],[268,1025,166,224,0.544,0.94],[476,1055,304,193,0.442,0.825],[780,1085,216,163,0.521,0.7],[40,1285,165,226,0.489,0.933],[257,1352,221,159,0.59,0.66],[528,1285,193,226,0.56,0.911],[776,1357,207,155,0.574,0.657],[12,1122,183,258,0.6,0.96],[249,1121,236,260,0.63,0.96],[500,1140,348,241,0.505,0.91],[848,1128,207,253,0.591,0.956]]
]
const PORTRAITS:=[Rect2(10,12,348,868),Rect2(665,187,876,3120),Rect2(411,43,280,840),Rect2(717,4,326,878),Rect2(1048,9,364,874),Rect2(1414,79,359,806)]
const FACE:=[Rect2(135,12,156,156),Rect2(846,156,534,534),Rect2(477,39,154,154),Rect2(799,42,174,174),Rect2(1139,13,187,187)]
const CHAPEL:=preload("res://art/Refugio.png")
var world_sky := preload("res://scripts/world_sky.gd").new()
var chapel_bounds: Control = Control.new()
const WorldWeather:=preload("res://scripts/world_weather.gd")
var chapel:=preload("res://scripts/chapel_layers.gd").new()
const Crypt=preload("res://scripts/crypt_atlas.gd")
const CRYPT_SHEETS:Array[Texture2D]=[
 preload("res://art/CriptaAnime0.png"),preload("res://art/CriptaAnime1.png"),preload("res://art/CriptaAnime2.png"),
 preload("res://art/CriptaAnime3.png"),preload("res://art/CriptaAnime4.png")]

const BESTIARY:Array[Texture2D]=[
 preload("res://art/Bestiario0.png"),preload("res://art/Bestiario1.png"),
 preload("res://art/Bestiario2.png"),preload("res://art/Bestiario3.png")]
const FORMS_CELLS:Array[Rect2]=[
 Rect2(26,72,303,243),Rect2(413,0,315,315),Rect2(757,93,496,222),
 Rect2(60,354,218,263),Rect2(431,319,265,295),Rect2(811,378,438,236),
 Rect2(25,670,318,262),Rect2(409,614,316,314),Rect2(767,661,478,267),
 Rect2(17,980,306,267),Rect2(363,929,360,318),Rect2(752,981,490,266),
 Rect2(57,6,264,309),Rect2(433,0,285,315),Rect2(805,63,438,251),
 Rect2(57,324,235,296),Rect2(426,315,298,303),Rect2(780,366,437,254),
 Rect2(76,627,265,291),Rect2(418,618,300,300),Rect2(770,654,482,263),
 Rect2(62,941,262,305),Rect2(393,920,320,326),Rect2(750,990,493,256),
 Rect2(55,4,256,302),Rect2(443,0,322,306),Rect2(814,49,438,257),
 Rect2(69,314,221,292),Rect2(429,308,289,298),Rect2(806,315,407,291),
 Rect2(50,629,314,273),Rect2(408,608,313,294),Rect2(772,649,475,253),
 Rect2(27,910,251,337),Rect2(382,906,323,334),Rect2(751,920,496,320),
 Rect2(43,0,251,296),Rect2(420,0,310,296),Rect2(794,49,455,247),
 Rect2(35,305,280,279),Rect2(408,299,320,283),Rect2(783,355,450,229),
 Rect2(75,591,235,299),Rect2(423,583,305,307),Rect2(769,615,483,275),
 Rect2(14,893,292,359),Rect2(386,890,300,356),Rect2(735,936,519,305)]
const FORM_PIVOTS:=[
 143,165,182,105,126,150,122,142,146,136,188,159,
 146,157,166,135,166,189,99,138,143,112,175,148,
 115,141,148,90,120,143,130,143,151,154,172,140,
 150,167,172,163,167,173,104,135,146,161,171,174]

static func extra_index(id:int)->int:
 return (int(id/3)*2+id%3-1)*3 if id%3 else -1

func idle_sheet(id:int)->Texture2D:
 id=Game.Tactics.model_id(id)
 # Ambos espadachines usan los apoyos del Vigía. Su piel se monta después.
 if id==Game.Tactics.SENTINEL: return BESTIARY[0]
 if id>=Crypt.FIRST: return CRYPT_SHEETS[(id-Crypt.FIRST)/6]
 var extra:int=extra_index(id)
 if extra>=0: return BESTIARY[int(extra/12)]
 var row:int=ARMED_ROW[int(id/3)]
 return ARMED[row] if row>=0 else RIVALS

func idle_cell(id:int)->Rect2:
 id=Game.Tactics.model_id(id)
 if id==Game.Tactics.SENTINEL: return FORMS_CELLS[extra_index(Game.Tactics.WATCHMAN)]
 if id>=Crypt.FIRST: return Crypt.CELLS[id-Crypt.FIRST]
 var extra:int=extra_index(id)
 if extra>=0: return FORMS_CELLS[extra]
 var row:int=ARMED_ROW[int(id/3)]
 return ARMED_CELLS[row*ARMED_POSES] if row>=0 else DEMON_CELLS[0]

const ARMED:Array[Texture2D]=[
 preload("res://art/GoblinAnime.png"),
 preload("res://art/DiabloAnime.png"),
 preload("res://art/BrujoAnime.png"),
 preload("res://art/CaballeroAnime.png")]
const RIVALS:=preload("res://art/HomunculoAnime.png")
var cast_art:Texture2D
const SIZE:=[Game.MFU_HEIGHT,2.4,2.42,2.56,2.52]
const ACCENTS:=[Color("ffaf65"),Color("cceaff"),Color("ffe3be"),Color("ce99ff"),Color("8fe4d2")]
const FULL:=Rect2(0,0,1600,900)
var vignette:GradientTexture2D=GradientTexture2D.new()
@onready var game:Game=get_parent() as Game
var art:Array[Texture2D]=[]
var font:Font=ThemeDB.fallback_font
var serif:=FontVariation.new()
var capitals:=FontVariation.new()
var soul_digits:=FontVariation.new()
var clock:=0.0
var wounded_time:float=0.
var boss_display:=preload("res://scripts/boss_display.gd").new()
var u:=100.0
var center:=Vector2.ZERO
var glow:Texture2D
var stage_ink:=ShaderMaterial.new()
var book_ink:=ShaderMaterial.new()


const Lineage:=preload("res://scripts/female_lineage.gd")
const CreatorPortrait:=preload("res://scripts/creator_front.gd")
var dialogue_front:=CreatorPortrait.new()
var fitting_mount:=Node2D.new()
var fitting_front:=CreatorPortrait.new()
var hud_face:=CreatorPortrait.new()
var front:=CreatorPortrait.new()
var preview_mount:=Node2D.new()
const OPEN_SECONDS:=.24
const ATLAS_OPEN_SECONDS:float=.288
const ATLAS_CLOSE_SECONDS:float=.23
const UIAnimation=preload("res://scripts/ui_motion.gd")
var ui:=UIAnimation.new()
var pause_motion:=UIAnimation.new()
var item_style:=preload("res://scripts/menu_item.gd").new()
const CLOSE_SECONDS:=.23
var closing_alpha:float=0.
var page_direction:float=1.

func _input(event:InputEvent)->void:
 if not event.is_pressed() or event.is_echo(): return
 if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
  ui.press(event.position,&"")
 elif event is InputEventKey or event is InputEventJoypadButton:
  if game.panel=="creator" and not game.typing and not skin_dialog:
   for binding:StringName in [&"creator_previous",&"creator_next",&"creator_view",&"creator_outfit",&"rotate_creator"]:
    if event.is_action_pressed(binding):
     ui.press(Vector2.INF,binding)
     return
  if game.panel=="shop":
   var direction:int=Game.store_direction(event)
   if direction:
    ui.press(Vector2.INF,&"store_prev" if direction<0 else &"store_next")
    return
  if game.panel in ["inventory","bestiary"]:
   for binding:StringName in [&"bag_prev",&"bag_next",&"filter_prev",&"filter_next"]:
    if event.is_action_pressed(binding):
     ui.press(Vector2.INF,binding)
     return
  if event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"equipment_confirm"):
   ui.press(Vector2.INF,&"confirm")

var menu_layer:=Node2D.new()
const BAG_TRANSITION_SECONDS:=.22
var bag_content:=Node2D.new()
var shown_bag_page:int=-1
var bag_progress:float=1.
var bag_marker_from:float=0.
var bag_marker_x:float=0.
var canvas:Node2D=self
var opening_panel:String=""
var wheel_destination:String=""
var wheel_exit:float=0.
var menu_tick_usec:int=0
var atlas_blend:float=0.
signal atlas_closed()
var atlas_retained:bool=false
var opening_progress:float=1.
var camp_slide:float=0.

const PAGE_SECONDS:float=.46
var page_snapshot:SubViewport
var page_print:Node2D
var turning_page:Sprite2D
var page_ink:=ShaderMaterial.new()
var page_progress:float=1.
var previous_folio:int=-1
var book_binding:Node2D
var shown_rank:String=""
var rank_age:float=1.
var shown_folio:int=-1
const PRACTICE_IDLE_SPEED:float=0.5
var practice_last_usec:int=0
var book_time:float=0.
var portrait_age:float=0.
const REVEAL_SECONDS:float=1.25
var reveal_age:float=0.
var revealing:bool=false
var portrait_layer:=Node2D.new()
var book_shadows:Node2D
var page_shadows:Node2D
var portrait_rng:=RandomNumberGenerator.new()
var portrait_wind:float=0.
var portrait_seed:float=0.


func advance_bag(dt:float)->void:
 var target:float=Game.bag_tab(game.bag_page).get_center().x
 if shown_bag_page!=game.bag_page:
  bag_progress=1. if shown_bag_page<0 else 0.
  page_direction=signf(game.bag_page-shown_bag_page)
  bag_marker_from=bag_marker_x
  shown_bag_page=game.bag_page
 bag_progress=move_toward(bag_progress,1.,dt/BAG_TRANSITION_SECONDS)
 var blend:float=smoothstep(0.,1.,bag_progress)
 bag_marker_x=lerpf(bag_marker_from,target,blend)
 var reveal:float=1.-pow(1.-bag_progress,3)
 bag_content.modulate.a=.28+.72*reveal
 bag_content.position.x=page_direction*12.*(1.-reveal)
 bag_content.queue_redraw()

func advance_menu(dt:float)->void:
 ui.time=clock
 var panel:String=game.panel
 # El fundido sigue el reloj real cuando se detiene el mundo.
 var fade_dt:float=dt
 if ui.instant:
  var now_usec:int=Time.get_ticks_usec()
  fade_dt=0. if menu_tick_usec==0 or panel!=opening_panel else minf(.05,(now_usec-menu_tick_usec)*.000001)
  menu_tick_usec=now_usec
 else:
  menu_tick_usec=0
 if panel in ["pause","settings"]:
  # El reloj del mundo permanece detenido durante la pausa.
  pause_motion.time=Time.get_ticks_usec()*0.000001
  if opening_panel!=panel: pause_motion.reset()
 if panel=="reply" or panel=="answer": panel="chat"
 if wheel_destination!="" and opening_panel==wheel_destination and panel=="wheel":
  # Conservar los comandos del panel saliente sin volver a dibujarlo con datos de la rueda.
  wheel_exit=minf(1.,wheel_exit+dt/.16)
  var retreat:float=smoothstep(0.,1.,wheel_exit)
  menu_layer.modulate.a=minf(menu_layer.modulate.a,1.-retreat)
  if wheel_exit<1.: return
 if wheel_exit>0.:
  if opening_panel==panel: opening_progress=1.-wheel_exit
  wheel_exit=0.
 if opening_panel!=panel:
  if opening_panel=="map":
   menu_layer.transform=Transform2D.IDENTITY
   menu_layer.self_modulate=Color.WHITE
   # AtlasTransition conserva el último dibujo hasta completar el repliegue.
   if atlas_retained and panel in ["","wheel"]:
    opening_progress=0.
    return
  if opening_panel=="wheel" and panel in ["inventory","creator","bestiary","day_phase","shortcuts"]:
   wheel_destination=panel
  elif panel!=wheel_destination:
   wheel_destination=""
  if not panel.is_empty(): menu_layer.transform=Transform2D.IDENTITY
  if panel=="map": atlas_blend=float(game.realm.global_view)
  practice_last_usec=0
  ui.reset()
  if is_instance_valid(turning_page):
   turning_page.hide()
   page_progress=1.
  if panel.is_empty():
   hud_keys_dirty=true
   closing_alpha=1.
  else:
   menu_layer.use_parent_material=panel!="bestiary"
   book_binding.visible=panel=="bestiary"
   book_shadows.visible=book_binding.visible
   if panel=="bestiary": shown_folio=-1
   portrait_layer.hide()
   bag_content.visible=panel=="inventory"
   shown_bag_page=-1
   # Al navegar por la hoguera, conservar la opacidad del fondo compartido.
   if game.seated and opening_panel in ["camp","camp_stats","day_phase"] and panel in ["camp","camp_stats","day_phase"]:
    camp_slide=-1. if panel=="camp" else 1.
   else:
    camp_slide=0.
    if not (opening_panel in ["pause","settings"] and panel in ["pause","settings"]):
     opening_progress=0.
   menu_layer.show()
  opening_panel=panel
 if panel.is_empty():
  # Fade the retained draw commands. Gameplay resumes immediately.
  if menu_layer.visible:
   closing_alpha=move_toward(closing_alpha,0.,dt/CLOSE_SECONDS)
   menu_layer.modulate.a=minf(menu_layer.modulate.a,smoothstep(0.,1.,closing_alpha))
   if closing_alpha<=0.:
    menu_layer.hide()
    menu_layer.transform=Transform2D.IDENTITY
  return
 if panel=="practice":
  # En pausa, dt es la duración completa de apertura del menú.
  var now:int=Time.get_ticks_usec()
  if practice_last_usec>0:
   book_time+=minf((now-practice_last_usec)*0.000001,.1)*PRACTICE_IDLE_SPEED
  practice_last_usec=now
 if panel=="bestiary":
  book_time+=dt
  if page_progress<1.:
   page_progress=move_toward(page_progress,1.,dt/PAGE_SECONDS)
   page_ink.set_shader_parameter(&"progress",page_progress)
   turning_page.visible=page_progress<1.
  rank_age=minf(1.,rank_age+dt/.22)
  if shown_rank!=game.book_rank:
   shown_rank=game.book_rank
   rank_age=0.
   shown_folio=-1
   page_progress=1.
   if is_instance_valid(turning_page): turning_page.hide()
  if shown_folio!=game.folio:
   if shown_folio>=0 and game.book_slot(shown_folio)/Game.BOOK_PAGE!=game.book_slot(game.folio)/Game.BOOK_PAGE:
    _turn_book_page(shown_folio,game.folio)
   shown_folio=game.folio
   revealing=false
   portrait_age=0.
   portrait_wind=portrait_rng.randf_range(-.85,.85)
   portrait_seed=portrait_rng.randf_range(0.,TAU)
  else:
   portrait_age=minf(Game.ARRIVAL_SECONDS,portrait_age+dt)
  if game.needs_reveal(game.folio):
   if not revealing:
    revealing=true
    reveal_age=0.
   elif page_progress>=1.:
    reveal_age+=minf(dt,.1)
   portrait_age=clampf(reveal_age-.35,0.,Game.ARRIVAL_SECONDS)
   if reveal_age>=REVEAL_SECONDS:
    game.finish_reveal(game.folio)
    revealing=false
  else:
   revealing=false
 if panel=="inventory": advance_bag(dt)
 if camp_slide!=0.: camp_slide=move_toward(camp_slide,0.,dt/OPEN_SECONDS)
 if opening_progress<1.:
  var duration:float=ATLAS_OPEN_SECONDS if panel=="map" else .32
  opening_progress=move_toward(opening_progress,1.,fade_dt/duration)
  menu_layer.modulate.a=smoothstep(0.,.9,opening_progress)
 if panel=="map" and atlas_blend!=float(game.realm.global_view):
  var world:bool=game.realm.global_view
  atlas_blend=move_toward(atlas_blend,float(world),dt/.34)
  var phase:float=smoothstep(0.,1.,1.-absf(2.*atlas_blend-1.))
  var zoom:float=.026*phase
  var pivot:Vector2=get_viewport_rect().size*.5
  pivot.x*=.45 if atlas_blend<.5 else 1.55
  menu_layer.scale=Vector2.ONE*(1.+zoom)
  menu_layer.position=-pivot*zoom
  menu_layer.self_modulate=Color.WHITE.lerp(Color("13121a"),phase)
  # Conservar el dibujo saliente hasta que se oscurezca, sin copiar la pantalla.
  if (atlas_blend>=.5)!=world: return
 menu_layer.queue_redraw()
 if panel=="bestiary":
  # El color y los adornos se funden sobre la misma malla al asentarse la ceniza.
  book_shadows.queue_redraw()
  portrait_layer.self_modulate=Color.BLACK
  if game.creature_known(game.folio):
   portrait_layer.self_modulate=Color(Color.WHITE,1.-smoothstep(0.,.16,book_ash_age()))
  if revealing:
   var color_mix:float=smoothstep(.72,1.1,reveal_age)
   portrait_layer.self_modulate=Color.BLACK.lerp(Color.WHITE,color_mix)
   portrait_layer.self_modulate.a=1.-.72*smoothstep(.35,.72,reveal_age)*(1.-color_mix)
  portrait_layer.visible=portrait_layer.self_modulate.a>0.
  if portrait_layer.visible: portrait_layer.queue_redraw()



const Air=preload("res://scripts/atmosphere.gd")
var atmosphere:=Air.new()

static func prepare_mfu_material(ink:ShaderMaterial)->void:
 ink.set_shader_parameter("mfu_views",preload("res://scripts/soul_turn.gd").PICKUP)
 ink.set_shader_parameter("mfu_idle",MFU_SHEETS[MfuPose.IDLE])
 ink.set_shader_parameter("mfu_anchors",MfuProportions.anchors_texture(MFU_SHEETS))
 ink.set_shader_parameter("mfu_foot_scale",MfuProportions.FOOT_SCALE)

static func draw_save_mfu(target:Node2D,style:int,dye_index:int)->void:
 var sheet:Texture2D=MFU_SHEETS[MfuPose.FRONT]
 var cell:Vector2=sheet.get_size()/Vector2(8,3)
 var hair:=preload("res://scripts/mfu_hair.gd").new()
 var dye:Color=CreatorPortrait.hair_color(Game.HAIR,dye_index)
 hair.draw(target,style,dye,MfuPose.FRONT,0,false,true)
 var corners:=PackedVector2Array([Vector2.ZERO,Vector2(cell.x,0),cell,Vector2(0,cell.y)])
 var uv:=Transform2D(0.,Vector2.ONE/sheet.get_size(),0.,Vector2(40,0))
 target.draw_colored_polygon(corners,Color.WHITE,uv*corners,sheet)
 hair.draw(target,style,dye,MfuPose.FRONT,0,false)

const SAVE_RING_COMPLETE:float=.65
var save_indicator:Node2D
var save_animation:Tween
var save_phase:float=0.
var save_ok:bool=false
var book_notice:bool=false

func _prepare_save_indicator()->void:
 if not is_instance_valid(save_indicator):
  save_indicator=Node2D.new()
  save_indicator.name="SaveIndicator"
  save_indicator.position=Vector2(62,838)
  save_indicator.z_index=20
  save_indicator.hide()
  add_child(save_indicator)
  save_indicator.draw.connect(_draw_save_indicator)
 if not game.camp_saved.is_connected(_show_save_indicator):
  game.camp_saved.connect(_show_save_indicator)

 if not game.bestiary_updated.is_connected(_show_book_indicator):
  game.bestiary_updated.connect(_show_book_indicator)

func _show_book_indicator()->void:
 if save_animation and save_animation.is_running() and not save_ok: return
 _show_save_indicator(OK,true)

func _show_save_indicator(result:Error,book:bool=false)->void:
 book_notice=book
 if save_animation: save_animation.kill()
 save_ok=result==OK
 _animate_save(0.)
 save_indicator.show()
 save_animation=create_tween()
 save_animation.tween_method(_animate_save,0.,1.,2.2 if save_ok else 4.)
 save_animation.tween_callback(save_indicator.hide)

func _animate_save(phase:float)->void:
 save_phase=phase
 save_indicator.modulate.a=smoothstep(0.,.09,phase)*(1.-smoothstep(.72,1.,phase))
 save_indicator.queue_redraw()

func _draw_save_indicator()->void:
 canvas=save_indicator
 var angle:float=TAU*smoothstep(0.,SAVE_RING_COMPLETE,save_phase)-PI*.5
 var pulse:float=sin(PI*save_phase)
 var light:float=0.
 shine(Vector2.ZERO,42.,INK)
 if not book_notice: canvas.draw_arc(Vector2.ZERO,19.,0.,TAU,48,Color(GOLD,.3),1.,true)
 if save_ok:
  light=smoothstep(SAVE_RING_COMPLETE,.73,save_phase)*(1.-smoothstep(.73,.97,save_phase))
  if light>0.:
   shine(Vector2.ZERO,22.+10.*light,Color(STAMINA_GOLD,.54*light))
 var icon_ink:Color=STAMINA_GOLD.lerp(Color.WHITE,.58*light)
 if book_notice:
  canvas.draw_texture_rect_region(Game.WeatherWheel.ICONS,Rect2(-21,-21,42,42),Rect2(256,0,128,128),icon_ink)
 elif save_ok:
  canvas.draw_arc(Vector2.ZERO,19.,-PI*.5,angle,48,STAMINA_GOLD,1.6,true)
  diamond(Vector2.from_angle(angle)*19.,2.8,WHITE)
  var height:float=22.+4.*pulse
  canvas.draw_texture_rect(SOUL_FLAME,Rect2(-height/3.,11.-height,height*2./3.,height),false,icon_ink)
 else:
  middle("!",Vector2(0,7),22,WHITE,true)
 var label:String=tr("Guardando...") if save_ok else tr("No se pudo guardar la partida.")
 if book_notice: label=tr("Libro de criaturas actualizado")
 var at:Vector2=Vector2(32,7)
 if light>0.:
  var width:float=serif.get_string_size(label,0,-1,20).x
  canvas.draw_texture_rect(glow,Rect2(at.x-24.,-31.,width+48.,62.),false,Color(STAMINA_GOLD,.32*light))
  canvas.draw_string_outline(serif,at,label,0,-1,20,5,Color(STAMINA_GOLD,.09*light))
  canvas.draw_string_outline(serif,at,label,0,-1,20,2,Color(STAMINA_GOLD,.24*light))
 txt(label,at,20,WHITE.lerp(Color.WHITE.lerp(STAMINA_GOLD,.24),light),0,-1,true)
 canvas=self

func _prepare_ash_palette()->void:
 var palette:=PackedVector3Array()
 for rank:String in Game.RANKS:
  var color:Color=RANK_COLORS[rank]
  palette.append(Vector3(color.r,color.g,color.b))
 stage_ink.set_shader_parameter(&"ash_palette",palette)
 # El libro comparte el dibujo de las mallas, sin los parámetros ambientales del mundo.
 book_ink.shader=stage_ink.shader
 book_ink.set_shader_parameter(&"book_view",true)
 book_ink.set_shader_parameter(&"ash_palette",palette)
 book_ink.set_shader_parameter(&"air_noise",atmosphere.noise)
 book_ink.set_shader_parameter(&"give",WorldWeather.all_bodies(0,0.))
 menu_layer.material=book_ink
 if is_instance_valid(page_print): page_print.material=book_ink

const Procession=preload("res://scripts/procession_skin.gd")

func _bind_book_rigs(refresh:bool)->void:
 for pose:BookPose in book_poses:
  if pose.id==41:
   # U=124 identifica al Prior sin teñir las otras cinco celdas del atlas.
   # La sombra conserva U=-2 también tras una recarga.
   var stride:=pose.rig.stride
   for i:int in range(stride.uv.size()): stride.uv[i].x=stride.floor_uv[i].x+126.
  if refresh:
   if not Procession.Atlas.POSES.has(pose.id): continue
   if pose.rig.guard_skin!=null: rain_contact.skins.erase(pose.rig.guard_skin)
   pose.rig.guard_skin=procession_skin(pose.id)
   pose.rig.pose(pose.motion)
  var parts:Array[RivalRig]=[pose.rig]
  rigs[pose.id*8+Cel.REST]=parts

# La textura antigua incluye el muro iluminado. Conservar solo los tres cirios.
func _isolate_wax()->void:
 if chapel.gallery: return
 var candles:=chapel.get_node("Candles") as Sprite2D
 var wax:Image=candles.texture.get_image()
 for y:int in wax.get_height():
  for x:int in wax.get_width():
   var pixel:=Vector2(x+.5,y+.5)+candles.position
   var alpha:float=0.
   for wick:Vector2 in chapel.WICKS:
    var d:=pixel-wick
    var radius:float=9. if wick==chapel.WICKS[1] else 8.
    var rim:float=5.+2.*pow(d.x/radius,2.)
    alpha=maxf(alpha,(1.-smoothstep(radius-1.,radius+1.,absf(d.x)))*smoothstep(rim-1.,rim+1.,d.y))
   var c:=wax.get_pixel(x,y)
   c.a=alpha*(1.-.56*smoothstep(532.,541.,pixel.y))
   wax.set_pixel(x,y,c)
 candles.texture=ImageTexture.create_from_image(wax)
 candles.scale.y=1.02
 charts.wax=candles

func _bind_valley_cherry(refresh:bool=false)->void:
 # El Valle y el Refugio comparten la misma inclusión, que Lemon no recarga por separado.
 if refresh:
  ResourceLoader.load("res://scripts/cherry_blossoms.gdshaderinc","ShaderInclude",ResourceLoader.CACHE_MODE_REPLACE)
  ResourceLoader.load("res://scripts/distant_grove.gdshaderinc","ShaderInclude",ResourceLoader.CACHE_MODE_REPLACE)
 const FLOWERS := "res://art/mundo/ValleFlor2K.png"
 var sheet:Texture2D=preload("res://art/mundo/ArboledaPonienteValle.png")
 if ResourceLoader.exists(FLOWERS):
  sheet=load(FLOWERS)
 stage_ink.set_shader_parameter("valley_cherry",sheet)

var level_glow_start:float=-2.

func _bind_level_glow()->void:
 if not game.combat_sound.is_connected(_on_level_glow):
  game.combat_sound.connect(_on_level_glow)

func _on_level_glow(cue:StringName,_pitch:float)->void:
 if cue==&"level": level_glow_start=clock

func _lemon_hot_reload()->void:
 _bind_target_soul()
 _bind_level_glow()
 _bind_valley_cherry(true)
 _isolate_wax()
 if not charts.windows:
  var vista:Image=chapel.WOODLAND.get_image()
  charts.prepare_windows(vista,chapel.OPENINGS.get_image(),REFUGE_PLATE.get_image())
  charts.windows=ImageTexture.create_from_image(vista)
 if not landscape is RefugePassage: landscape = RefugePassage.new()
 else: landscape.refresh_jamb()
 landscape.mount_view(chapel.woodland)
 _prepare_resolve()
 preload("res://scripts/menu_item.gd").configure_text(get_window())
 _bind_book_rigs(true)
 rigs.erase(Game.Tactics.SOLDIER*8+Cel.REST)
 if book_poses.size()>Game.Tactics.SOLDIER:
  var soldier_pose:BookPose=book_poses[Game.Tactics.SOLDIER]
  soldier_pose.rig.guard_skin=preload("res://scripts/soldier_skin.gd").new(false)
  soldier_pose.rig.pose(soldier_pose.motion)
 for cel:int in [Cel.REST,Cel.LOAD,Cel.STRIKE]:
  rigs.erase(Game.Tactics.ELDER_WOLF*8+cel)
 _prepare_death_title()
 _prepare_death()
 hud_name=""
 _prepare_book_binding()
 _prepare_save_indicator()
 anime_icons.clear()
 prepare_mfu_material(stage_ink)
 prepare_style_views()
 _prepare_ash_palette()
 prepare_map_faces()
 prepare_ash()
 queue_redraw()

func _ready()->void:
 _bind_level_glow()
 mfu_hair.atlas=anime_atlas
 preload("res://scripts/menu_item.gd").configure_text(get_window())
 _prepare_death_title()
 _prepare_death()
 _prepare_save_indicator()
 Input.joy_connection_changed.connect(refresh_hud_keys)
 atmosphere.build()
 tracks.resize(16)
 prepare_ash()
 var sheets:Array[Texture2D]=[]
 for id:int in range(Game.CREATURES.size()): sheets.append(idle_sheet(id))
 var book_job:int=WorkerThreadPool.add_task(prepare_book.bind(sheets,rival_masks,book_rest,book_poses))
 var ink:=stage_ink
 if DisplayServer.get_name()!="headless":
  ink.shader=preload("res://scripts/tinta.gdshader")
 prepare_mfu_material(stage_ink)
 prepare_style_views()
 _prepare_ash_palette()
 ink.set_shader_parameter("air_noise",atmosphere.noise)
 _bind_valley_cherry()
 ink.set_shader_parameter("paving_art",preload("res://art/chapel_paving.png"))
 material=ink
 chapel.name="ChapelLayers"
 world_sky.build(atmosphere.noise)
 add_child(world_sky)
 ink.set_shader_parameter(&"sky_art",world_sky.texture)
 ink.set_shader_parameter(&"horizons",preload("res://scripts/horizon_profiles.gd").build())
 chapel_bounds.name="ChapelBounds"
 chapel_bounds.show_behind_parent=true
 chapel_bounds.mouse_filter=Control.MOUSE_FILTER_IGNORE
 chapel_bounds.clip_contents=true
 add_child(chapel_bounds)
 chapel_bounds.add_child(chapel.woodland)
 landscape.mount_view(chapel.woodland)
 chapel_bounds.add_child(chapel.near_trees)
 chapel_bounds.add_child(chapel)
 chapel.build(CHAPEL,ink)
 var vista:Image=chapel.WOODLAND.get_image()
 var windows_job:int=WorkerThreadPool.add_task(charts.prepare_windows.bind(vista,chapel.OPENINGS.get_image(),REFUGE_PLATE.get_image()))
 _isolate_wax()
 soul_fx.setup(atmosphere.noise,RANK_COLORS)
 soul_fx.draw.connect(draw_soul_flights)
 add_child(soul_fx)
 _bind_target_soul()
 menu_layer.name="MenuLayer"
 menu_layer.use_parent_material=game.panel!="bestiary"
 menu_layer.hide()
 menu_layer.draw.connect(draw_menu)
 add_child(menu_layer)
 _prepare_book_binding()
 portrait_layer.name="RetratoBestiario"
 portrait_layer.use_parent_material=true
 portrait_layer.hide()
 portrait_layer.draw.connect(draw_book_portrait)
 menu_layer.add_child(portrait_layer)
 menu_layer.add_child(dialogue_front)
 dialogue_front.name="RetratoDialogo"
 dialogue_front.ink.set_shader_parameter("dialogue_view",true)
 fitting_mount.name="VistaEquipo"
 bag_content.name="ContenidoInventario"
 bag_content.use_parent_material=true
 bag_content.hide()
 bag_content.draw.connect(draw_bag_content)
 menu_layer.add_child(bag_content)
 menu_layer.add_child(fitting_mount)
 fitting_mount.add_child(fitting_front)
 fitting_front.name="RetratoEquipo"
 var frame:=Control.new()
 frame.name="PreviewFrame"
 frame.size=Game.PREVIEW_AREA.size
 frame.clip_contents=true
 frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
 menu_layer.add_child(frame)
 preview_mount.name="PreviewMount"
 frame.add_child(preview_mount)
 preview_mount.add_child(front)
 add_child(hud_face)
 hud_face.name="RetratoHUD"
 serif.base_font=preload("res://fonts/CrimsonPro.ttf")
 serif.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("wght"):480}
 capitals.base_font=preload("res://fonts/Cinzel.ttf")
 capitals.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("wght"):520}
 capitals.spacing_glyph=1
 soul_digits.base_font=serif
 soul_digits.spacing_glyph=1
 for id:String in ART:
  if id.is_empty():
   art.append(null)
   continue
  var path:="res://art/"+id+".png"
  if FileAccess.file_exists(path):
   var image:=Image.new()
   var error:=image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))
   assert(error==OK)
   image.generate_mipmaps()
   art.append(ImageTexture.create_from_image(image))
  else:
   art.append(load(path) as Texture2D)
 texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 var gradient:=GradientTexture2D.new()
 gradient.width=128
 gradient.height=128
 gradient.fill=GradientTexture2D.FILL_RADIAL
 gradient.fill_from=Vector2(0.5,0.5)
 gradient.fill_to=Vector2(1,0.5)
 gradient.gradient=Gradient.new()
 gradient.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,0)])
 gradient.gradient.add_point(0.46,Color(1,1,1,0.24))
 # Sin mipmaps, las motas de pocos píxeles parpadean al reducir la textura.
 var glow_image:Image=gradient.get_image()
 glow_image.generate_mipmaps()
 glow=ImageTexture.create_from_image(glow_image)
 var shade:Gradient=Gradient.new()
 shade.offsets=PackedFloat32Array([0.0,0.34,0.50,0.707,1.0])
 shade.colors=PackedColorArray([Color.TRANSPARENT,Color.TRANSPARENT,Color(0,0,0,0.035),Color(0,0,0,0.16),Color(0,0,0,0.36)])
 vignette.fill=GradientTexture2D.FILL_RADIAL
 vignette.fill_from=Vector2(0.5,0.5)
 vignette.fill_to=Vector2.ONE
 vignette.gradient=shade
 var cast_image:=preload("res://art/Habitantes.png").get_image()
 cast_image.clear_mipmaps()
 cast_image.convert(Image.FORMAT_RGBA8)
 var rgba:=cast_image.get_data()
 for i:int in range(3,rgba.size(),4):
  rgba[i]=clampi((rgba[i]-146)*3,0,255)
 cast_image.set_data(1774,887,false,Image.FORMAT_RGBA8,rgba)
 cast_image.fix_alpha_edges()
 cast_image.generate_mipmaps()
 cast_art=ImageTexture.create_from_image(cast_image)
 prepare_map_faces()
 WorkerThreadPool.wait_for_task_completion(windows_job)
 charts.windows=ImageTexture.create_from_image(vista)
 WorkerThreadPool.wait_for_task_completion(book_job)
 _bind_book_rigs(false)
 _prepare_resolve()

const AnimeResolve=preload("res://scripts/anime_resolve.gd")
var anime_resolve:AnimeResolve

func _prepare_resolve()->void:
 # El modo viewport ya fija la resolución interna. Evitar el muestreo doble de la ventana Retina.
 if get_window().content_scale_mode==Window.CONTENT_SCALE_MODE_VIEWPORT:
  return
 if anime_resolve!=null or DisplayServer.get_name()=="headless": return
 anime_resolve=AnimeResolve.new()
 anime_resolve.name="AnimeResolve"
 add_child(anime_resolve)

@onready var vitals:=game.vitals

var frontal_marks:Dictionary={}

# Cheek positions in the same local coordinates as the other facial marks.
const FRECKLES:=[
 Vector4(-5,12,.57,.45),Vector4(-1,15,.84,.59),Vector4(4,11,.48,.42),
 Vector4(8,14,.62,.56),Vector4(11,12,.40,.34),Vector4(3,17,.51,.47),
 Vector4(-3,19,.65,.53),Vector4(6,20,.78,.62),Vector4(10,18,.44,.49),
 Vector4(14,16,.63,.47),Vector4(16,13,.42,.29),Vector4(12,21,.51,.37),
 Vector4(1,23,.46,.39),Vector4(7,25,.51,.32),Vector4(-6,16,.40,.32),
 Vector4(17,18,.37,.31),Vector4(5,14,.36,.33),Vector4(-2,11,.38,.35)]

static func freckle_mask()->Image:
 var result:=Image.create(288,320,false,Image.FORMAT_RGBA8)
 for spot:Vector4 in FRECKLES:
  var center:Vector2=(Vector2(spot.x,spot.y)+Vector2(44,35))*4.
  for y:int in range(int(center.y)-5,int(center.y)+6):
   for x:int in range(int(center.x)-5,int(center.x)+6):
    var distance:=Vector2(x+.5,y+.5).distance_to(center)*.25
    var strength:=spot.w*(1.-smoothstep(spot.z*.36,spot.z+.24,distance))
    if strength>0.: result.set_pixel(x,y,Color(WHITE,strength))
 return result

func front_details(a:Array,portrait:CreatorPortrait)->void:
 apply_front_details(a,portrait,frontal_marks)

static func apply_front_details(a:Array,portrait:CreatorPortrait,marks:Dictionary)->void:
 if a[9]: portrait.ink.set_shader_parameter("mark_mask",mark_texture(a[9],marks))

static func mark_texture(mark:int,marks:Dictionary)->Texture2D:
 if mark:
  if mark==6 and not marks.has(mark):
   marks[mark]=ImageTexture.create_from_image(freckle_mask())
  if not marks.has(mark):
   var mask:=Image.create(144,160,false,Image.FORMAT_RGBA8)
   for y:int in range(160):
    for x:int in range(144):
     var d:=Vector2(x,y)*.5-Vector2(44,35)
     var opacity:=0.0
     if mark<4:
      var sy:=d.y+22 if mark==1 else d.y-9
      var sx:=d.x+sy*.49
      if mark==3: sx=minf(absf(sx),absf(sx+6))
      if sy>0 and sy<21: opacity=maxf(0,1-absf(sx))*sin(sy*PI/21)
     elif d.y>6: opacity=mark_strength(mark,d)*smoothstep(6,11,d.y)*(1-smoothstep(31,40,d.y))
     if opacity>0: mask.set_pixel(x,y,Color(Color.WHITE,opacity))
   marks[mark]=ImageTexture.create_from_image(mask)
 return marks[mark]

var preview_side:int=0
const TAB_SECONDS:=.23
var tab_origin:float=0.
var tab_target:float=-1.
var tab_x:float=0.
var tab_progress:float=1.

func advance_tab(dt:float)->void:
 var steps:Array=game.creator_tabs()
 var index:int=steps.size() if game.typing else steps.find(game.page)
 var destination:float=Game.step_rect(index,steps.size()).get_center().x
 if tab_target<0.:
  tab_origin=destination
  tab_target=destination
  tab_progress=1.
 elif destination!=tab_target:
  tab_origin=tab_x
  tab_target=destination
  tab_progress=0.
 tab_progress=minf(1.,tab_progress+dt/TAB_SECONDS)
 tab_x=lerpf(tab_origin,tab_target,smoothstep(0.,1.,tab_progress))

func reveal_tab()->void:
 if tab_progress<1.:
  veil(Rect2(700,222,805,577),.38*(1.-smoothstep(0.,1.,tab_progress)),48.)

const CAMP_HEIGHT=Game.Realm.CAMP_HEIGHT
const CAMP_WOOD=Game.Realm.CAMP_WOOD
const CAMP_SCALE=Game.Realm.CAMP_SCALE
const WOOD_OFFSET=Game.Realm.WOOD_OFFSET
const FLASK_FRAMES:Texture2D=preload("res://art/FrascoEchoesOfDawn.png")
@onready var flask_atlas:ImageTexture=prepare_flask()

func prepare_flask()->ImageTexture:
 var sheet:Image=FLASK_FRAMES.get_image()
 if sheet.is_compressed(): sheet.decompress()
 sheet.resize(256,256,Image.INTERPOLATE_LANCZOS)
 for y:int in range(sheet.get_height()):
  for x:int in range(sheet.get_width()):
   var pixel:Color=sheet.get_pixel(x,y)
   pixel.a*=smoothstep(.32,.68,pixel.a)
   sheet.set_pixel(x,y,pixel)
 sheet.fix_alpha_edges()
 sheet.generate_mipmaps()
 return ImageTexture.create_from_image(sheet)

func draw_flask(dest:Rect2,progress:float,tint:Color)->void:
 var source:=flask_frame(progress)
 var first:=source.position/FLASK_FRAMES.get_size()+Vector2(0,12)
 var last:=source.end/FLASK_FRAMES.get_size()+Vector2(0,12)
 var a:=dest.position
 var b:=dest.end
 canvas.draw_colored_polygon(PackedVector2Array([a,Vector2(b.x,a.y),b,Vector2(a.x,b.y)]),tint,
  PackedVector2Array([first,Vector2(last.x,first.y),last,Vector2(first.x,last.y)]),flask_atlas)

var sit_weight:float=0.
var camp_time:float=0.
var camp_rising:bool=false
const MFU_SIT_SECONDS:float=.84
const CAMP_FADE_SECONDS:float=1.65
var camp_glow:float=0.

var announced_tile:int=-1
var zone_key:String=""
var zone_exit:float=0.
var zone_age:float=0.
const ZONE_DURATION:float=4.2
const ZONE_EXIT_SECONDS:float=.36

func _process(dt:float)->void:
 if game.panel.is_empty() and game.life>0:
  var west:bool=game.atlas.region=="poniente"
  var zone:int=-2 if west else game.tile
  if announced_tile!=zone and zone_age>0. and zone_age<ZONE_DURATION:
   zone_exit=move_toward(zone_exit,1.,dt/ZONE_EXIT_SECONDS)
  if announced_tile!=zone and (zone_exit>=1. or zone_age<=0. or zone_age>=ZONE_DURATION):
   announced_tile=zone
   zone_key=Game.Atlas.FOREST.name if west else game.realm.data[0]
   zone_exit=0.
   zone_age=0.
  elif announced_tile==zone and zone_exit>0.:
   zone_exit=move_toward(zone_exit,0.,dt/ZONE_EXIT_SECONDS)
  elif announced_tile==zone and zone_age<ZONE_DURATION and game.realm.arrival<=3.1 and game.remaining("death_reveal")<=0.:
   zone_age+=dt
 if anime_resolve!=null: anime_resolve.present(dt,game.panel.is_empty() and game.life>0)
 if game.seated:
  var duration:float=MFU_SIT_SECONDS if game.is_mfu() else 15./24.
  if camp_time==0.: camp_time=sit_weight*duration
  camp_time+=dt
  sit_weight=minf(1.,camp_time/duration)
  camp_rising=sit_weight>=1.
  camp_glow=maxf(camp_glow,inverse_lerp(.44,1.,sit_weight))
 else:
  camp_time=0.
  sit_weight=move_toward(sit_weight,0.,dt/Game.MFU_STAND_SECONDS)
  camp_glow=move_toward(camp_glow,0.,dt/CAMP_FADE_SECONDS)
 if game.female and game.hero==0: motion.advance(game,dt)
 wounded_time=advance_wounded(game,wounded_time,dt,sit_weight)
 clock+=dt
 if game.world_running(): boss_display.advance(game,dt)
 if game.world_running() or soul_target<0: advance_souls(dt)
 update_sun(dt)
 # Shorten only the menu preview. World weather retains its normal pace.
 advance_weather(dt*5. if game.panel=="weather" else dt)
 advance_menu(dt)
 if hud_keys_dirty or hud_pad!=game.using_pad: refresh_hud_keys()
 var fading_out:bool=game.panel.is_empty() and menu_layer.visible
 var frontal:bool=game.panel=="creator" and game.draft.look[0]==1 and game.draft.look[10]==0
 if game.panel=="creator":
  preview_side=game.preview_direction
  if not frontal and preview_side==0: preview_side=1
  advance_tab(dt)
 else:
  tab_target=-1.
 var armed_preview:bool=frontal and preview_side!=0 and preview_weapon()
 if frontal and not armed_preview and not Game.beta_model(game.draft):
  if game.draft.look!=front.last: front_details(game.draft.look,front)
  var direction:int=preview_side
  if direction!=0 and (front.direction!=direction or front.last!=game.draft.look or portrait_job.is_started() or not front.visible):
   front.set_profile(face_layer(Vector3i(1,0,0),game.draft.look,direction))
  front.present(game.draft.look,game.closeup and not game.custom_view(),Game.VALUES,direction,game.bare_preview)
  preview_mount.scale=Vector2.ONE*game.preview_scale
  preview_mount.position=Vector2(350,game.preview_foot)-Vector2(350,738)*game.preview_scale
 else:
  if front.visible and not fading_out: front.hide()
 if game.female and game.panel in ["shop","inventory"] and game.shop_hero()==0 and not game.playing_beta():
  var traits:Array=appearance()
  if fitting_front.last!=traits:
   front_details(traits,fitting_front)
   fitting_front.present(traits,false,Game.VALUES)
   var ratio:float=626./CreatorPortrait.PREVIEW_HEIGHT
   fitting_front.scale*=ratio
   fitting_front.position=Vector2(364,752)+(fitting_front.position-Vector2(350,738))*ratio
  update_bag_portrait(traits)
  var factor:float=bag_scale()
  fitting_mount.scale=Vector2.ONE*factor
  fitting_mount.position=BAG_FOOT-Vector2(364,752)*factor
  fitting_front.show()
 elif fitting_front.visible and not fading_out:
  fitting_front.hide()
 if game.panel in ["chat","reply","answer"] and game.speaker==0 and game.is_mfu() and not game.playing_beta() and not game.profile.is_empty():
  var traits:Array=appearance()
  if dialogue_front.last!=traits:
   front_details(traits,dialogue_front)
   dialogue_front.present(traits,false,Game.VALUES)
   dialogue_front.scale=Vector2.ONE*DIALOGUE_SCALE*Vector2(2222,3333)/dialogue_front.texture.get_size()
  dialogue_front.show()
 elif dialogue_front.visible and not fading_out:
  dialogue_front.hide()
 if game.life>0 and game.panel=="" and game.is_mfu() and not game.playing_beta():
  var look:Array=appearance()
  if hud_face.last!=look:
   front_details(look,hud_face)
   hud_face.present(look,true,Game.VALUES)
  var portrait_scale:float=.11
  hud_face.scale=Vector2.ONE*portrait_scale*Vector2(2222,3333)/hud_face.texture.get_size()
  hud_face.modulate=Color.WHITE
  if not hud_face.visible: hud_face.show()
 elif hud_face.visible:
  hud_face.hide()
 if game.world_running(): vitals.advance(dt,float(game.life)/game.max_life,game.energy/game.effect(4))
 queue_redraw()
 soul_fx.visible=not game.soul_flights.is_empty() and game.panel not in ["map","creator"]
 if soul_fx.visible: soul_fx.queue_redraw()
 while released_souls.size()<game.soul_flights.size():
  var soul:=ColorRect.new()
  soul.name="AscuaLibre%d"%released_souls.size()
  soul.mouse_filter=Control.MOUSE_FILTER_IGNORE
  soul.size=target_soul.size
  soul.material=target_material.duplicate()
  soul.hide()
  add_child(soul)
  released_souls.append(soul)

var released_souls:Array[ColorRect]=[]
var visible_souls:int=0

func soul_path(start:Vector2,finish:Vector2,direction:float,t:float)->Vector2:
 # Se despega del torso sin rebotar por encima del punto de salida.
 var drift:float=smoothstep(.03,1.,t)
 var point:Vector2=start.lerp(finish,drift)
 point.x+=direction*.14*u*sin(PI*drift)
 return point

const SOUL_SIZES:=[2.1,2.2,2.32,2.46,2.62,2.8,3.,3.22]

func draw_soul_release(flight:Game.SoulFlight)->void:
 var boss:bool=flight.boss
 var elapsed:float=flight.elapsed+(Game.BOSS_ASH_SECONDS*.5 if boss else 0.)
 var duration:float=Game.BOSS_ASH_SECONDS*.5+Game.SoulFlight.BOSS_WAIT if boss else Game.SoulFlight.WAIT
 var t:float=clampf(elapsed/duration,0.,1.)
 var height:float=Game.STATUE_SOUL_HEIGHT*Game.SoulFlight.BOSS_SCALE if boss else Game.LOST_SOUL_HEIGHT
 var finish:=pos(flight.origin.x,height)
 var core:=finish
 var wake:=Vector2.ZERO
 if t<1.:
  var start:=pos(flight.origin.x,flight.release_height)+Vector2.RIGHT*flight.release_offset*u
  var progress:float=t
  if boss:
   progress=.24*smoothstep(0.,1.2,elapsed)+.76*smoothstep(-1.35,Game.SoulFlight.BOSS_WAIT,flight.elapsed)
  core=soul_path(start,finish,flight.direction,progress)
  if boss:
   var hover:float=smoothstep(.15,1.4,elapsed)*(1.-smoothstep(-1.35,.8,flight.elapsed))
   core+=Vector2(.065*sin(elapsed*2.),-.12+.065*cos(elapsed*2.7))*u*hover
  wake=(soul_path(start,finish,flight.direction,maxf(0.,progress-.1))-core).limit_length(28.)

 var fade:float=1.-smoothstep(.02,.36,flight.age)
 core.y-=u*.045*sin(elapsed*3.)*smoothstep(.35,.8,t)
 var tint:Color=RANK_COLORS[Game.BOSS_RANK] if boss else soul_fx.palette[flight.grade+1]
 var soul:ColorRect=released_souls[visible_souls]
 visible_souls+=1
 var ink:ShaderMaterial=soul.material
 var size:float=lerpf(soul_scale(flight.source_id),SOUL_SIZES[flight.grade]-.88,smoothstep(0.,.4,elapsed))
 size+=.88*smoothstep(0.,.16,elapsed)
 if boss:
  size=lerpf(soul_scale(flight.source_id),2.85,smoothstep(0.,.32,elapsed))
  size+=1.25*smoothstep(.35,1.45,elapsed)
 if flight.was_targeted:
  size+=TARGET_GROWTH*soul_scale(flight.source_id)*(1.-smoothstep(0.,.16,elapsed))
 size*=1.-.55*smoothstep(.02,.36,flight.age)
 soul.scale=Vector2.ONE*size
 soul.position=core-soul.size*.5*size
 soul.color=Color(tint,fade)
 ink.set_shader_parameter(&"released",elapsed)

 ink.set_shader_parameter(&"power",1. if boss else flight.grade*.1)
 ink.set_shader_parameter(&"pulse_time",clock)
 ink.set_shader_parameter(&"targeted",flight.was_targeted)
 ink.set_shader_parameter(&"wake_offset",wake/size)
 soul.show()

func draw_soul_reflection(flight:Game.SoulFlight)->void:
 var land:float=Game.SoulFlight.BOSS_WAIT if flight.boss else Game.SoulFlight.WAIT
 var fade:float=smoothstep(land*.38,land,flight.elapsed)*(1.-smoothstep(0.,.32,flight.age))
 if fade<=0.: return
 var tint:Color=RANK_COLORS[Game.BOSS_RANK] if flight.boss else soul_fx.palette[flight.grade+1]
 var floor_at:Vector2=pos(flight.origin.x,0.)
 var pulse:float=.5+.5*sin(clock*TAU/3.)
 var extent:=Vector2(.74+.16*pulse,.15+.04*pulse)*u*(1.75 if flight.boss else 1.+.055*flight.grade)
 soul_fx.draw_texture_rect(glow,Rect2(floor_at-extent,extent*2.),false,Color(tint,fade*(.35+.24*pulse)))
 extent*=Vector2(.52,.38)
 soul_fx.draw_texture_rect(glow,Rect2(floor_at-extent,extent*2.),false,Color(tint.lerp(PEARL,.38),fade*(.32+.25*pulse)))

func soul_chest()->Vector2:
 return pos(game.x,game.y+SIZE[game.hero]*.65)

func draw_soul_entry(flight:Game.SoulFlight)->void:
 var age:float=flight.age
 var heart:=soul_chest()
 var tint:Color=RANK_COLORS[Game.BOSS_RANK] if flight.boss else soul_fx.palette[flight.grade+1]
 var delta:float=age-SoulFX.ARRIVAL
 var gather:float=smoothstep(-.51,0.,delta)
 var energy:float=gather*(1.-smoothstep(.04,.44,delta))
 var span:float=u*(1.26 if flight.boss else 1.+.018*flight.grade)
 var pearl:Color=tint.lerp(PEARL,.36)
 var count:int=10 if flight.boss else 6+flight.grade/2
 # Cada llegada deja una hebra que se pliega hacia el corazón.
 var beat:float=0.
 for i:int in count:
  var arrival:float=lerpf(SoulFX.FIRST_ARRIVAL,SoulFX.ARRIVAL,float(i)/(count-1))
  var phase:float=age-arrival
  if phase<-.06 or phase>.25: continue
  beat=maxf(beat,1.-smoothstep(0.,.065,absf(phase)))
  var t:float=(phase+.06)/.31
  var last:=heart
  for j:int in 12:
   var s:float=clampf(t+.24-j*.023,0.,1.)
   var axis:=Vector2.from_angle(i*2.4+s*3.6)
   var tip:Vector2=heart+axis*Vector2(.59,.43)*span*(1.-s)
   if j>0:
    canvas.draw_line(last,tip,Color(tint,sin(PI*t)*(1.-j/12.)*.82),1.6,true)
   elif s<1.:
    shine(tip,span*.08,Color(pearl,sin(PI*t)))
   last=tip
 var flash:float=smoothstep(-.07,0.,delta)*(1.-smoothstep(.015,.19,delta))
 shine(heart,span*(.46+.28*flash),Color(tint,.6*energy))
 shine(heart,span*(.14+.09*beat),Color(tint,.94*energy))
 if flash>0.:
  var extent:=Vector2(.88,.065)*span*flash
  canvas.draw_texture_rect(glow,Rect2(heart-extent,extent*2.),false,Color(pearl,flash))
  extent=Vector2(.07,.38)*span*flash
  canvas.draw_texture_rect(glow,Rect2(heart-extent,extent*2.),false,Color(pearl,flash))
  shine(heart,span*.105,Color(pearl,flash))
 # Tras el último pulso, las brasas ascienden y se apagan alrededor del torso.
 if delta<=0.: return
 for i:int in count+4:
  var t:float=clampf((delta-.09*fposmod(i*.618,1.))/.48,0.,1.)
  if t<=0. or t>=1.: continue
  var angle:float=i*2.4
  var drift:=Vector2(cos(angle)*(.72-.22*t),sin(angle)*.49)*(.72+.28*sin(i*4.1))
  var tip:Vector2=heart+span*(drift*(1.-pow(1.-t,4.))+Vector2.UP*.69*t*t)
  var alpha:float=sin(PI*sqrt(t))
  shine(tip,span*.09,Color(tint,.72*alpha))
  diamond(tip,span*.036*alpha,Color(pearl,alpha))

func draw_soul_flights()->void:
 var pulse:float=0.
 var age:float=0.
 for flight:Game.SoulFlight in game.soul_flights:
  soul_fx.grade=flight.grade
  if flight.drop_tile!=-1:
   if flight.resting and flight.drop_tile!=game.tile: continue
   if flight.drop_tile==game.tile and flight.age<.32 and absf(flight.origin.x-game.cam.x)<14.:
    draw_soul_reflection(flight)
   if not flight.resting:
    var height:float=Game.STATUE_SOUL_HEIGHT*Game.SoulFlight.BOSS_SCALE if flight.boss else Game.LOST_SOUL_HEIGHT
    var source:=pos(flight.origin.x,height+.045*sin(flight.elapsed*3.))
    soul_fx.draw_flight(glow,flight,source,soul_chest(),u)
   continue
  var source:Vector2=pos(flight.origin.x,flight.origin.y)
  if flight.statue and flight.elapsed<Game.SoulFlight.TURN+.15:
   var fade:float=1.-smoothstep(Game.SoulFlight.TURN,Game.SoulFlight.TURN+.15,flight.elapsed)
   soul_fx.light(glow,source,u*.48,.86*fade)
   soul_fx.light(glow,source,u*.14,fade)
  soul_fx.draw_flight(glow,flight,source,soul_heart,u)
  # Las estatuas ya iluminan la palma con las motas al llegar.
  if flight.statue and game.is_mfu(): continue
  if game.is_mfu() or flight.statue:
   var strength:float=smoothstep(.02,.16,flight.age)*(1.-smoothstep(SoulFX.ARRIVAL,SoulFX.ARRIVAL+.28,flight.age))
   if flight.recovery:
    strength*=smoothstep(SoulFX.FIRST_ARRIVAL,SoulFX.ARRIVAL,flight.age)
   if strength>pulse:
    pulse=strength
    age=flight.age
 soul_fx.grade=-1
 if pulse>0.:
  soul_fx.hand_flame(glow,soul_heart,u,pulse,age)

const RefugePassage := preload("res://scripts/western_forest.gd")
var landscape: RefugePassage = RefugePassage.new()
var charts:=preload("res://scripts/realm_map.gd").new()
var fire_x:=Game.CAMP_X

func pos(x:float,y:float)->Vector2:
 return center+Vector2(x,-y-game.realm.elevation(x))*u

const UI_ACCENT:=Color("e8d99d")
const STROKE:=Color("ffffff30")
const PATINA:=Color("878788")
const IVORY:=Color("f6f6f6")
const OBSIDIAN:=Color("060607")

# Feather the perimeter in both axes while keeping the text area dark.
func veil(r:Rect2,opacity:float=0.86,fade:float=80.0)->void:
 var x:float=minf(r.size.x*0.32,fade)
 var y:float=minf(r.size.y*0.32,fade)
 var xs:=[r.position.x-x,r.position.x,r.end.x,r.end.x+x]
 var ys:=[r.position.y-y,r.position.y,r.end.y,r.end.y+y]
 var dark:=Color(0,0,0,opacity)
 for i:int in range(3):
  for j:int in range(3):
   var points:=PackedVector2Array()
   var colors:=PackedColorArray()
   for v:Vector2i in [Vector2i.ZERO,Vector2i.RIGHT,Vector2i.ONE,Vector2i.DOWN]:
    var a:=i+v.x
    var b:=j+v.y
    points.append(Vector2(xs[a],ys[b]))
    colors.append(dark if a in [1,2] and b in [1,2] else Color(dark,0))
   canvas.draw_polygon(points,colors)

func eclipse(at:Vector2,r:float)->void:
 shine(at,r*3.2,Color(SILVER,.21))
 canvas.draw_circle(at,r,OBSIDIAN,true,-1,true)
 canvas.draw_arc(at,r,0,TAU,56,SILVER,1.3,true)
 canvas.draw_arc(at,r*.83,.14*PI,.86*PI,32,IVORY,1.6,true)
 diamond(at,r*.38,IVORY)
 for side:int in [-1,1]:
  var angle:float=0. if side>0 else PI
  canvas.draw_arc(at,r+4.,angle-1.22,angle+1.22,32,Color(SILVER,.62),1.,true)
  var tip:=at+Vector2(0,side*(r+4.))
  canvas.draw_line(tip,tip+Vector2(0,side*r*.64),SILVER,1,true)
  diamond(tip,3.,IVORY)
  if r>=16.:
   var wing:=at+Vector2(side*(r+9.),0.)
   diamond(wing,3.,SILVER)
   rule(wing+Vector2(side*r*1.45,0.),r*2.9,Color(SILVER,.64))

func focus_mark(at:Vector2,side:int)->void:
 var d:=Vector2(side,0)
 var tip:=at+d*9
 for h:int in [-1,1]:
  var wing:=at-d*12+Vector2(0,h*7)
  canvas.draw_colored_polygon(PackedVector2Array([wing,tip,at-d*3+Vector2(0,h*3)]),PEARL)
 diamond(at-d*6,3,UI_ACCENT)
 shine(at,17,Color("ffffff30"))

func box(r:Rect2,c:Color,edge:Color=Color.TRANSPARENT)->void:
 canvas.draw_rect(r,c)
 if edge.a>0: canvas.draw_rect(r,edge,false,1.3,true)

func txt(s:String,p:Vector2,size:int=20,c:Color=WHITE,align:int=0,w:float=-1,book:bool=false)->void:
 draw_text_face(serif if book else font,s,p,size,c,align,w)

func heading(label:String,p:Vector2,size:int,ink:Color,width:float,align:int=0)->void:
 var title:=label.to_upper()
 while size>12 and capitals.get_string_size(title,0,-1,size).x>width: size-=1
 draw_text_face(capitals,title,p,size,ink,align,width)

func tab_label(label:String,tab:Rect2,size:int,ink:Color)->void:
 heading(label,Vector2(tab.position.x+3,tab.get_center().y+roundf(size*.36)),size,ink,tab.size.x-6,1)

func draw_text_face(f:Font,s:String,p:Vector2,size:int,c:Color,align:int,w:float)->void:
 const FLAGS:int=TextServer.JUSTIFICATION_KASHIDA|TextServer.JUSTIFICATION_WORD_BOUND
 var sampling:float=maxf(2.0,ceilf(get_screen_transform().get_scale().x))
 canvas.draw_string(f,p+Vector2(1,2),s,align,w,size,Color("000000b0"),FLAGS,
  TextServer.DIRECTION_AUTO,TextServer.ORIENTATION_HORIZONTAL,sampling)
 canvas.draw_string(f,p,s,align,w,size,c,FLAGS,
  TextServer.DIRECTION_AUTO,TextServer.ORIENTATION_HORIZONTAL,sampling)

func middle(s:String,p:Vector2,size:int=20,c:Color=WHITE,book:bool=false)->void:
 txt(s,p-Vector2(500,0),size,c,1,1000,book)

func shine(p:Vector2,r:float,c:Color)->void:
 canvas.draw_texture_rect(glow,Rect2(p-Vector2.ONE*r,Vector2.ONE*2*r),false,c)

func diamond(p:Vector2,r:float,c:Color)->void:
 if r<0.38: return
 canvas.draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r*0.68,p+Vector2.DOWN*r,p+Vector2.LEFT*r*0.68]),c)

var world_actors:bool=false

var dialogue_portrait:bool=false

# The vertex shader restores tagged UVs before sampling.
func actor_region(tex:Texture2D,dst:Rect2,src:Rect2,tint:Color,ash_rank:int=-1,book_rival:bool=false,mfu:bool=false)->void:
 var travel_piece:bool=tex in TravelClothes.SHEETS
 # Custom skin layers already project in skin_piece. Travel clothes bypass it.
 if projecting_hero and (game.hero!=0 or travel_piece):
  project_piece(tex,dst,src,piece_transform)
 if not book_rival and ash_rank<0 and not world_actors and not dialogue_portrait and not travel_piece:
  canvas.draw_texture_rect_region(tex,dst,src,tint)
  return
 var a:Vector2=dst.position
 var b:Vector2=dst.end
 var tag:=Vector2(4,0) if tex==eva_actions or tex==EVA_DASH or tex==EVA_ROLL or tex==EVA_JUMP or tex==EVA_RUN or tex==EVA_WALK or tex==EVA_ICON or tex==EVA_REFUGE else Vector2(2,0)
 if tex==KatanaSheets.MOTION[MfuPose.DASH] or tex==MFU_SHEETS[MfuPose.DASH]: tag.x=144.
 elif mfu: tag.x=146.
 elif tex==RIVALS or tex in ARMED or tex in BESTIARY: tag.x=6.0
 if ash_rank>=0: tag.y+=16.+2.*ash_rank
 if dialogue_portrait: tag=Vector2(0,2)
 elif not book_rival and not world_actors and ash_rank<0: tag=Vector2.ZERO
 if travel_piece: tag.y+=4.
 var c:Vector2=src.position/tex.get_size()+tag
 var d:Vector2=src.end/tex.get_size()+tag
 canvas.draw_colored_polygon(PackedVector2Array([a,Vector2(b.x,a.y),b,Vector2(a.x,b.y)]),tint,
  PackedVector2Array([c,Vector2(d.x,c.y),d,Vector2(c.x,d.y)]),tex)

const SUN_HOURS:=[0.0,4.0,5.5,8.0,12.5,14.0,15.5,20.5,24.0]
const SUN_COLORS:=[Color("526299"),Color("67729c"),Color("ffcca9"),Color("f7f4ef"),Color(1.08,1.08,1.04),Color.WHITE,Color("fca176"),Color("636498"),Color("526299")]
var sunlight:Color=Color.WHITE
var daylight:Color=Color.WHITE
var zone_light:Color=Color.WHITE
var dusk:float=0.0
var shadow_shift:float=0.0

var sun_ready:bool=false

func update_sun(delta:float)->void:
 var blend:float=1.0-exp(-1.6*delta) if sun_ready else 1.0
 sun_ready=true
 var minutes:float=game.day_minutes()
 var hour:float=minutes/60.0
 for i:int in range(1,SUN_HOURS.size()):
  if hour<=SUN_HOURS[i]:
   var target_light:Color=SUN_COLORS[i-1].lerp(SUN_COLORS[i],smoothstep(SUN_HOURS[i-1],SUN_HOURS[i],hour))
   sunlight=sunlight.lerp(target_light,blend)
   break
 dusk=1.0-smoothstep(0.43,0.95,sunlight.g)
 # La sombra del acceso afecta al cielo, fondos, suelo y figuras sin adelantar el ocaso.
 var cover:float=1.-smoothstep(2.,10.,absf(game.cam.x-(Game.Atlas.WEST_EDGE if game.cam.x<0. else Game.Realm.THRESHOLD)))
 var shade:float=.065*cover*(1.-dusk)*(1.-atmosphere.flash)
 daylight=sunlight.darkened(shade)
 var target_shift:float=54.0*cos(PI*clampf((hour-5.0)/15.0,0.0,1.0))*(1.0-dusk)
 shadow_shift=lerpf(shadow_shift,target_shift,blend)

var projecting_hero:bool=false
var floor_projection:Transform2D
var shadow_opacity:float
var shadow_floor:float
var shadow_height:float
var shadow_points:=PackedVector2Array([Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO])
var shadow_uv:=PackedVector2Array([Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO])
var shadow_colors:=PackedColorArray([Color.BLACK,Color.BLACK,Color.BLACK,Color.BLACK])
var piece_transform:Transform2D

func project_piece(tex:Texture2D,dst:Rect2,src:Rect2,pose:Transform2D)->void:
 draw_set_transform_matrix(floor_projection*pose)
 shadow_points[0]=dst.position
 shadow_points[1]=Vector2(dst.end.x,dst.position.y)
 shadow_points[2]=dst.end
 shadow_points[3]=Vector2(dst.position.x,dst.end.y)
 var start_uv:Vector2=src.position/tex.get_size()
 var end_uv:Vector2=src.end/tex.get_size()
 shadow_uv[0]=start_uv
 shadow_uv[1]=Vector2(end_uv.x,start_uv.y)
 shadow_uv[2]=end_uv
 shadow_uv[3]=Vector2(start_uv.x,end_uv.y)
 # Use the same height reference for every articulated piece.
 for i:int in range(4):
  var height:float=(shadow_floor-(pose*shadow_points[i]).y)/shadow_height
  # Negative UV marks a shadow. RGB carries height and coordinates inside the atlas cell.
  shadow_uv[i].x-=2.
  var local:Vector2=(shadow_points[i]-dst.position)/dst.size
  shadow_colors[i]=Color(clampf(.25+.5*height,0.,1.),local.x,local.y,shadow_opacity)
 draw_polygon(shadow_points,shadow_colors,shadow_uv,tex)
 draw_set_transform_matrix(pose)

func pose_transform(pose:Transform2D)->void:
 piece_transform=pose
 canvas.draw_set_transform_matrix(pose)

func shadow(p:Vector2,opacity:float=1.,lift:float=0.,body_scale:float=1.)->void:
 var airborne:float=smoothstep(0.,1.4,lift)
 var span:float=u*body_scale
 var density:float=opacity*(1.-.7*airborne)
 var fire_distance:float=(p.x-pos(fire_x,0).x)/u
 var warmth:float=camp_heat()*(1.-smoothstep(.7,3.8,absf(fire_distance)))
 var slope:float=lerpf(shadow_shift/110.,.68*clampf(fire_distance,-1.,1.),warmth)
 var depth:float=.29+.09*warmth
 floor_projection=Transform2D(Vector2.RIGHT,Vector2(-slope,-depth),Vector2(slope*p.y,p.y*(1.+depth)))
 shadow_floor=p.y-lift*u
 shadow_height=span*2.45
 shadow_opacity=.84*density
 draw_set_transform(p,0,Vector2(1,.18+.09*airborne))
 shine(Vector2.ZERO,span*(.9+.16*airborne),Color("060916",.28*density))
 if airborne<1.:
  draw_set_transform(p,0,Vector2(1,.12))
  shine(Vector2.ZERO,span*.52,Color("030309",.44*opacity*(1.-airborne)))
 draw_set_transform(Vector2.ZERO)

func impact_color(tr:Game.ImpactField.Trace)->Color:
 if tr.move==Game.ImpactField.PARRY: return CombatFX.SILVER
 return ImpactArt.tint(tr.move,RivalArt.MARK[tr.source] if tr.source>=0 else CombatFX.SUN)

func draw_impacts(front:bool)->void:
 if not front:
  for tr:Game.ImpactField.Trace in game.impacts.closing:
   ImpactArt.ground(self,pos(tr.x,0),u,tr,impact_color(tr),chapel.floor_source)
 for tr:Game.ImpactField.Trace in game.impacts.traces:
  var p:=pos(tr.x,0)
  if absf(p.x-800.)>800.+u*(tr.span+2.): continue
  if front: ImpactArt.foreground(self,p,u,tr,impact_color(tr))
  else: ImpactArt.ground(self,p,u,tr,impact_color(tr),chapel.floor_source)

# Un solo impulso para un barrido que conecta con varios cuerpos.
static func impact_offset(events:Array[Dictionary])->Vector2:
 var strongest:float=0.
 var offset:=Vector2.ZERO
 for event:Dictionary in events:
  if not event.has("kick"): continue
  if event.has("boss_fall"):
   # El golpe abre la sacudida y el peso del jefe vuelve a sentirse al petrificarse.
   var age:float=event.age
   var recoil:float=14.*pow(1.-minf(age/.32,1.),2.)*cos(age*TAU*8.)
   var fall:float=smoothstep(.09,.18,age)*(1.-smoothstep(.18,.64,age))
   var tremor:=Vector2(event.side*3.2*sin(age*TAU*9.),8.*cos((age-.18)*TAU*5.5))
   var displacement:Vector2=event.axis*recoil+tremor*fall
   if displacement.length_squared()>strongest*strongest:
    strongest=displacement.length()
    offset=displacement
   continue
  var t:float=event.age/(.19 if event.heavy else .105)
  if event.has("strike_ms") or event.has("cut_ms"):
   t=float(Time.get_ticks_msec()-int(event.get("cut_ms",event.get("strike_ms"))))/(160. if event.heavy else 110.)
  if t>=1.: continue
  var strength:float=event.kick*(1.-t)*(1.-t)
  if strength<=strongest: continue
  strongest=strength
  var axis:Vector2=event.axis
  offset=strength*axis*cos(t*TAU*1.65)
  if not event.has("strike_ms") and not event.has("cut_ms"): offset+=strength*axis.orthogonal()*.22*sin(t*TAU*2.)
 return offset

static func impact_focus(events:Array[Dictionary])->float:
 var zoom:float=0.
 for event:Dictionary in events:
  if event.kind!=Game.Feedback.PARRY or event.age>=.32: continue
  var perfect:bool=event.value==1
  var age:float=event.age
  var rise:float=smoothstep(0.,.062 if perfect else .043,age)
  var decay:float=1.-smoothstep(.078 if perfect else .05,.32 if perfect else .21,age)
  zoom=maxf(zoom,(.055 if perfect else .024)*rise*decay)
 return zoom

func _draw()->void:
 if not is_node_ready(): return
 for i:int in visible_souls: released_souls[i].hide()
 visible_souls=0
 target_soul.hide()
 if game.focus_enemy.is_empty(): target_foe=game.focus_enemy
 u=game.unit*(1.+impact_focus(game.fx))
 var shake:=game.remaining("shake")*21 if game.life>0 else 0.
 center=Vector2(800-game.cam.x*u,450+game.cam.y*u)+shake*Vector2(sin(clock*110),cos(clock*140))
 if shake<=0.: center+=impact_offset(game.fx)
 # Limitar todo el encuadre tras la sacudida, sin separar el muro del suelo.
 if game.tile==0 and game.x>=Game.Atlas.WEST_EDGE:
  center.y=minf(center.y,CHAPEL_FLOOR_OFFSET+728.*CHAPEL_SCALE-2.+game.realm.elevation(0.)*u)
 # The chapel shader also matches the atlas texture dimensions.
 # Mantener el escenario bajo la parte del atlas que todavía no se ha revelado.
 var mapping:bool=game.panel=="map" and opening_progress>=1.
 var entry:bool=game.tile==1 and game.cam.x<Game.Realm.THRESHOLD+17.
 world_sky.visible=not mapping and game.tile<Game.Realm.Atlas.FIRST_VAULT
 var edge:float=clampf(center.x+Game.Realm.THRESHOLD*u,0.,1600.)
 var forest_only:bool=not game.tile and center.x+Game.Atlas.WEST_EDGE*u>2100.
 chapel_bounds.visible=not mapping and not forest_only and (not game.tile or entry) and edge>0.
 if landscape.west_view and (game.tile!=0 or game.cam.x>=0. or forest_only):
  landscape.west_view.hide()
 chapel_bounds.size=Vector2(edge,900.)
 stage_ink.set_shader_parameter(&"chapel_edge",edge)
 material=null if mapping else stage_ink
 if mapping: return
 active_camp_rect=Rect2()
 fire_x=Game.CAMP_X
 if game.tile:
  fire_x=-100.
  for p:Dictionary in game.realm.points:
   if p.kind=="fire" and p.key in game.realm.stones and absf(p.x-game.x)<absf(fire_x-game.x): fire_x=p.x
 fire_x+=WOOD_OFFSET
 atmosphere.update(clock,climate(),weather_strength,Vector2(center.x,pos(game.x,0).y),pos(game.x,game.y+1.93),dusk)
 if world_sky.visible:
  world_sky.update_light(clock,800.-center.x,daylight,dusk,climate(),weather_strength,atmosphere.flow,atmosphere.flash)
 if game.tile:
  for trace:Game.ImpactField.Trace in game.impacts.traces:
   atmosphere.impulse(pos(trace.x,.16),(2.25+trace.span)*u,trace.age,trace.power)
  if entry: environment()
  else:
   # Sin la capilla, wall_y debe seguir la línea de contacto local para que la
   # fractura del suelo (shattered) mapee al espacio de losas en cualquier zona.
   world_light(Vector2(-3000.,pos(game.cam.x,0.).y-51.0-728.0*1.14+1.0))
  landscape.draw(self)
 else:
  if forest_only:
   world_light(Vector2(-3000.,pos(game.cam.x,0.).y-51.-728.*1.14+1.))
   stage_ink.set_shader_parameter(&"floor_scroll",800.-center.x)
  else: environment()
  if game.cam.x>1.: landscape.draw(self)
  elif game.cam.x<0.: landscape.draw_west(self)
 # El terreno ya mezcla interior, clima, cielo y relámpagos en las fronteras.
 # Reutilizar ese color una vez por fotograma y retirar el del mapa anterior.
 zone_light=daylight
 var mineral:Color=Color(daylight,0.)
 if game.tile or game.cam.x>1.:
  mineral=stage_ink.get_shader_parameter(&"valley_stone")
  zone_light=daylight.lerp(Color(mineral,1.),smoothstep(1.,Game.Realm.THRESHOLD,game.cam.x))
 elif game.cam.x< -3.:
  mineral=stage_ink.get_shader_parameter(&"valley_stone")
  zone_light=daylight.lerp(Color(mineral,1.),mineral.a)
 mineral.a=maxf(mineral.a,dusk)
 stage_ink.set_shader_parameter(&"valley_stone",mineral)
 if game.panel in ["creator","shop"]: return
 if not game.tile:
  draw_refuge_ladder()
  draw_campfire()
  landscape.soul_entry(self,pos(Game.CAMP_X,0.0),u*CAMP_HEIGHT,game.realm.soul_clock-game.realm.world_entry)
  landscape.refuge_shrine(self)
 draw_impacts(false)
 world_actors=true
 if not game.tile or entry: residents()
 vault_index=-1
 vault_weight=0.
 for i:int in range(game.fx.size()):
  var o:Dictionary=game.fx[i]
  if o.kind==Game.Feedback.VAULT:
   vault_index=i
   vault_weight=1.-smoothstep(Game.VAULT_HOLD_SECONDS,Game.VAULT_HOLD_SECONDS+.11,o.age)
   vault_point=pos(o.p.x,o.p.y)
   continue
  if o.age>.31: continue
  if o.kind==Game.Feedback.PARRY or not o.get("critical",false): continue
  var shade:float=(1.-smoothstep(.0,.31,o.age))*.28
  box(FULL,Color("080622",shade))
  shine(pos(o.p.x,o.p.y),u*3.1,Color(GOLD,shade*.68))
 # Los colmillos del Roedor y el Lobo pasan por delante. El Patriarca
 # taparía al personaje entero. Sus marcas ya se dibujan sobre ambos.
 var foreground_beasts:=PackedInt32Array()
 for foe_index:int in range(game.foes.size()):
  var e:Dictionary=game.foes[foe_index]
  if game.tile and (absf(e.x-game.cam.x)>15. or (e.hp<=0 and e.fade<=Game.RESPAWN_DELAY)): continue
  if e.hp>0 and e.clock>0. and Game.creature_id(e) in [Game.Tactics.RODENT,Game.Tactics.WOLF]:
   foreground_beasts.append(foe_index)
   continue
  monster(e,0.,foe_index)
 for e:Dictionary in game.foes:
  if e.hp>0 and e.tile==game.tile and Game.creature_id(e)==Game.Tactics.ELDER_WOLF and e.move==Game.Tactics.Move.SIGIL:
   boss_display.sigil(self,e,true)
 if game.life>0:
  death_captured=false
  if game.warp_light>0.:
   draw_warp(pos(game.x,game.y),SIZE[game.hero]*u,game.warp_light)
  else:
   draw_hero()
   if clock-level_glow_start<1.25 and game.seated:
    draw_level_glow(pos(game.x,game.y),SIZE[game.hero]*u,(clock-level_glow_start)/1.25)
 else:
  draw_death()
 for index:int in foreground_beasts:
  monster(game.foes[index],0.,index)
 for e:Dictionary in game.foes:
  if e.hp>0 and Game.creature_id(e)==Game.Tactics.HOMUNCULUS and absf(e.x-game.cam.x)<15.:
   RivalArt.talon_slash(canvas,e,pos(0.,0.),u)
  if e.hp>0 and e.tile==game.tile and Game.creature_id(e)==Game.Tactics.ELDER_WOLF and e.move==Game.Tactics.Move.SIGIL:
   boss_display.sigil(self,e)
 world_actors=false
 if game.warp_light<=0.:
  landscape.soul_entry(self,pos(game.x,game.y),SIZE[game.hero]*u,game.realm.soul_clock-game.realm.hero_entry)
 draw_impacts(true)
 effects()
 for flight:Game.SoulFlight in game.soul_flights:
  if flight.drop_tile<0: continue
  if flight.age>=SoulFX.FIRST_ARRIVAL-.06:
   draw_soul_entry(flight)
  if flight.age>=.36: continue
  if flight.resting and (flight.drop_tile!=game.tile or absf(flight.origin.x-game.cam.x)>14.): continue
  if visible_souls<released_souls.size(): draw_soul_release(flight)
 if game.panel.is_empty():
  for e:Dictionary in game.foes:
   if e.hp<=0 or e.arrival>0.: continue
   if game.life>0 and is_same(game.focus_enemy,e): rival_status(e,rival_marker_anchor(e))
 if game.tile or game.cam.x>1.: landscape.foreground(self)
 atmosphere.layer(self,true)
 draw_texture_rect(vignette,FULL,false)
 if game.life<=0:
  draw_death_screen()
  return
 death_title.hide()
 death_sparks.hide()
 if game.panel.is_empty():
  last_voice=-1
  hud()
  if game.realm.arrival>3.1: box(FULL,Color(Color.BLACK,smoothstep(3.1,3.4,game.realm.arrival)))
 if game.remaining("death_reveal")>0.:
  box(FULL,Color(Color.BLACK,smoothstep(0.,.45,game.remaining("death_reveal"))))

var death_title:Sprite2D
var death_sparks:MultiMeshInstance2D
var death_fire:ShaderMaterial
var title_mask:SubViewport
var title_letters:Node2D
var title_dust:ShaderMaterial
var death_caption:String
var death_font:FontVariation=FontVariation.new()

func _prepare_death_title()->void:
 death_font.base_font=preload("res://fonts/Cinzel.ttf")
 death_font.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("wght"):400}
 death_font.spacing_glyph=10
 if not is_instance_valid(death_sparks):
  var batch:=MultiMesh.new()
  batch.transform_format=MultiMesh.TRANSFORM_2D
  batch.mesh=QuadMesh.new()
  batch.instance_count=220
  batch.custom_aabb=AABB(Vector3.ZERO,Vector3(1600,900,1))
  for i:int in batch.instance_count:
   batch.set_instance_transform_2d(i,Transform2D.IDENTITY)
  death_fire=ShaderMaterial.new()
  death_fire.shader=preload("res://scripts/title_sparks.gdshader")
  death_fire.set_shader_parameter(&"extent",FULL.size)
  death_sparks=MultiMeshInstance2D.new()
  death_sparks.name="DeathSparks"
  death_sparks.multimesh=batch
  death_sparks.material=death_fire
  death_sparks.hide()
  add_child(death_sparks)
 if is_instance_valid(death_title):
  death_caption=""
  return
 title_mask=SubViewport.new()
 title_mask.name="DeathTitleMask"
 title_mask.size=Vector2i(1280,384)
 title_mask.disable_3d=true
 title_mask.transparent_bg=true
 title_mask.render_target_update_mode=SubViewport.UPDATE_DISABLED
 add_child(title_mask)
 title_letters=Node2D.new()
 title_letters.name="Letters"
 title_mask.add_child(title_letters)
 title_letters.draw.connect(_draw_title_mask)
 death_title=Sprite2D.new()
 death_title.name="DeathTitle"
 death_title.position=Vector2(800,450)
 death_title.texture=title_mask.get_texture()
 title_dust=ShaderMaterial.new()
 title_dust.shader=preload("res://scripts/death_title.gdshader")
 death_title.material=title_dust
 death_title.hide()
 add_child(death_title)

func _draw_title_mask()->void:
 var size:int=92
 while size>16 and death_font.get_string_size(death_caption,0,-1,size).x>1000.: size-=2
 var baseline:=Vector2(90,192+roundf(size*.31))
 title_letters.draw_string(death_font,baseline,death_caption,1,1100,size,Color.WHITE)

func draw_death_screen()->void:
 var t:float=game.death_time
 var fade:float=smoothstep(Game.DEATH_SECONDS-.65,Game.DEATH_SECONDS,t)
 box(FULL,Color(Color.BLACK,lerpf(.72*smoothstep(.72,2.52,t),1.,fade)))
 var reveal:float=smoothstep(1.72,2.58,t)
 var alpha:float=reveal*(1.-fade)
 death_title.visible=alpha>0.
 death_sparks.visible=alpha>0.
 death_fire.set_shader_parameter(&"ambient_strength",alpha*.86)
 if alpha<=0.: return
 var center_at:=Vector2(800,450)
 var shadow:=Color(Color.BLACK,.76*alpha)
 wash(Rect2(0,272,1600,178),Color(Color.BLACK,0.),shadow)
 wash(Rect2(0,450,1600,178),shadow,Color(Color.BLACK,0.))
 draw_texture_rect(glow,Rect2(240,312,1120,276),false,Color(BLOOD,.17*alpha))
 var progress:float=clampf(inverse_lerp(Game.DEATH_WAIT,Game.DEATH_SECONDS,t),0.,1.)
 var border:float=alpha*(1.-smoothstep(.04,.31,progress))
 var span:float=1050.*smoothstep(1.62,2.94,t)
 var border_at:Vector2=center_at+Vector2(0,92)
 rule(border_at,span,Color(GOLD,.62*border))
 diamond(border_at,10.*reveal,Color(GOLD,.86*border))
 diamond(border_at,6.*reveal,Color(Color.BLACK,border))
 for direction:int in [-1,1]:
  diamond(border_at+Vector2(direction*19.*reveal,0),3.,Color(GOLD,.8*border))
 var title:String=tr("Has caído").to_upper()
 if death_caption!=title:
  death_caption=title
  title_letters.queue_redraw()
  title_mask.render_target_update_mode=SubViewport.UPDATE_ONCE
 var zoom:float=1.09-.09*smoothstep(1.72,3.72,t)
 death_title.scale=Vector2.ONE*zoom
 var ink:Color=BLOOD.lerp(GOLD,.24*(1.-smoothstep(2.26,3.1,t)))
 death_title.modulate=Color(ink,alpha)
 title_dust.set_shader_parameter(&"progress",progress)
 const BUTTON_PT:int=22
 var exit_amount:float=smoothstep(Game.DEATH_WAIT,3.8,t)
 if t<=2.02 or exit_amount>=1.: return
 for i:int in Game.DEATH_ROWS.size():
  var row:Rect2=Game.DEATH_ROWS[i]
  var label:String=tr("Reintentar") if i==0 else tr("Volver al menú de inicio")
  var entry:float=smoothstep(2.02,2.46,t-.12*i)
  var opacity:float=entry*(1.-exit_amount)
  var focus:float=ui.weight(row.position,game.death_focus==i)
  var at:Vector2=row.get_center()+Vector2.DOWN*(16.*(1.-entry)-9.*exit_amount)
  if focus>0.:
   var width:float=serif.get_string_size(label,0,-1,BUTTON_PT).x
   var pulse:float=.89+.11*sin(clock*2.7)
   item_style.draw_selection(canvas,at,at.y,row.size.x,width,BUTTON_PT,focus*opacity*pulse)
  var color:=Color(item_style.SILVER.lerp(item_style.WHITE,focus),opacity)
  item_style.draw_title_text(canvas,serif,at,label,row.size.x,color,focus,opacity,BUTTON_PT)

func draw_bag_content()->void:
 if game.panel!="inventory": return
 canvas=bag_content
 shop_panel()
 canvas=self

func draw_menu()->void:
 # Shared drawing helpers must issue commands on the currently drawing node.
 canvas=menu_layer
 draw_panel_content()
 canvas=self

func creature_tint(id:int)->Color:
 if id==41 or Procession.Atlas.POSES.has(id): return Color.WHITE
 var ink:Color=RivalArt.INK[id]
 match id:
  Game.Tactics.WATCHMAN,Game.Tactics.SENTINEL,Game.Tactics.SOLDIER,Game.Tactics.LANCER,Game.Tactics.HOMUNCULUS,Game.Tactics.WOLF,Game.Tactics.ELDER_WOLF: return Color.WHITE
  18: return ink*Color(1.34,.72,.81)
  21: return ink*Color(1.18,1.07,.83)
 return ink

const BookPose=preload("res://scripts/bestiary_pose.gd")
var book_poses:Array[BookPose]=[]
var book_rest:Dictionary={
 "move":0,"read":Game.Tactics.Read.new(),"stride":0.,"flight":0.,"motion":0.,
 "dazed":0.,"clock":0.,"bait":0.,"fence":0.,"brace":0.,"step":0,"flash":0.
}

# Preparar la geometría mientras se cargan los demás atlas, sin acceder al árbol.
static func prepare_book(sheets:Array[Texture2D],masks:Dictionary[Texture2D,BitMap],rest:Dictionary,poses:Array[BookPose])->void:
 for id:int in range(sheets.size()):
  var sheet:Texture2D=sheets[id]
  var main:RivalRig=build_rival_parts(id,Cel.REST,sheet,masks[sheet])[0]
  poses.append(BookPose.new(id,main,rest))

const BOOK_BASE:=Vector2(1289,485)
const BOOK_UNIT:=120.
const THUMB_UNIT:=BOOK_UNIT*.25

func book_ash_age()->float:
 var left:float=1.-portrait_age/Game.ARRIVAL_SECONDS
 return ASH_END*left*(.55+.45*left)

func draw_book_portrait()->void:
 if game.panel!="bestiary": return
 canvas=portrait_layer
 book_creature(game.folio,BOOK_BASE,BOOK_UNIT,true)
 canvas=self

func book_mount(id:int,base:Vector2,unit_px:float)->Transform2D:
 # Centrar el dibujo en X y apoyar las plantas en el pivote usado en combate.
 var pose:BookPose=book_poses[id]
 var scale_px:float=Game.ENEMY_HEIGHT[id/3]*unit_px
 var mid_x:float=pose.rig.offset.x+idle_cell(id).size.x*.5/pose.rig.height
 if pose.rig.guard_skin!=null: mid_x=pose.rig.guard_skin.center_x
 if Game.Tactics.is_wolf(id):
  mid_x=(RivalRig.WolfSkin.CELL.size.x*.5-RivalRig.WolfSkin.BASE.x)/RivalRig.WolfSkin.SCALE
  scale_px=Game.Tactics.WOLF_MOUNT*unit_px*Game.Tactics.wolf_scale(id)
  if id==Game.Tactics.ELDER_WOLF:
   scale_px=Game.Tactics.WOLF_MOUNT*unit_px*(.66 if game.panel=="bestiary" else .61)
   mid_x=.28
 if id==Game.Tactics.RODENT:
  # La malla del roedor ya incorpora su escala propia.
  scale_px=unit_px
  mid_x=(RivalRig.RoedorSkin.CELL.size.x*.5-RivalRig.RoedorSkin.BASE.x)/RivalRig.RoedorSkin.SCALE
 var foot:Vector2=base-Vector2(mid_x,pose.motion.float_height)*scale_px
 return Transform2D(0.,Vector2.ONE*scale_px,0.,foot)

func book_creature(id:int,base:Vector2,unit_px:float,selected:bool,ash_age:float=0.)->void:
 var main:RivalRig=book_poses[id].rig
 var kind:int=int(id/3)
 var mount:Transform2D=book_mount(id,base,unit_px)
 if ash_age>0.:
  var extent:Vector2=idle_cell(id).size*(mount.x.x/main.height)
  var bottom:Vector2=mount*main.offset+extent*Vector2(.5,1.)
  if main.guard_skin!=null:
   extent=main.guard_skin.size*mount.x.x
   bottom=base
  if Game.Tactics.is_wolf(id):
   extent=main.wolf_skin.size*mount.x.x
   bottom=base
  if id==Game.Tactics.RODENT:
   extent=main.roedor_skin.size*mount.x.x
   bottom=base
  if ash_age<.82:
   main.ash(canvas,mount.origin,mount.get_scale(),creature_tint(id),ash_age,Game.GRADE[kind],true)
  pulverize(id,bottom,1,ash_age,extent,true)
  return
 if id==18 or id==21:
  var chest:=Vector2(0.,-.68)
  var anchor:Vector2=mount*(main.head_pose*chest-chest)
  canvas.draw_set_transform(anchor,0.,Vector2.ONE*unit_px/u)
  rival_regalia(kind,Vector2.ZERO,Game.ENEMY_HEIGHT[kind],1.,book_poses[id].motion)
 var tint:Color=creature_tint(id)
 if not selected: tint*=Color("dedede")
 main.draw(canvas,mount,tint)
 if id==22:
  var eye:Vector2=main.offset+RivalArt.EYE[0]/main.height
  canvas.draw_set_transform_matrix(mount*main.head_pose*Transform2D(0.,Vector2.ONE/main.height,0.,eye))
  RivalArt.draco(canvas,0,0.)
 canvas.draw_set_transform(Vector2.ZERO)

# El soporte del libro conserva sus comandos de dibujo al cambiar de criatura.
func _turn_book_page(before:int,after:int)->void:
 # Una impresión de la página saliente por giro, sin leer píxeles desde la CPU.
 if not is_instance_valid(page_snapshot):
  page_snapshot=SubViewport.new()
  page_snapshot.name="PaginaAnterior"
  page_snapshot.disable_3d=true
  page_snapshot.gui_disable_input=true
  page_snapshot.size=Vector2i(1600,900)
  add_child(page_snapshot)
  page_print=Node2D.new()
  page_print.name="Impresion"
  page_print.material=book_ink
  page_print.draw.connect(_print_book_page)
  page_snapshot.add_child(page_print)
  turning_page=Sprite2D.new()
  turning_page.name="PasoDePagina"
  turning_page.centered=false
  turning_page.texture=page_snapshot.get_texture()
  page_ink.shader=preload("res://scripts/book_turn.gdshader")
  turning_page.material=page_ink
  turning_page.z_index=1
  menu_layer.add_child(turning_page)
 if not is_instance_valid(page_shadows): page_shadows=_make_book_shadows(page_print,true)
 previous_folio=before
 var forward:bool=after>before
 page_progress=0.
 page_ink.set_shader_parameter(&"progress",0.)
 page_ink.set_shader_parameter(&"direction",1. if forward else -1.)
 page_snapshot.render_target_update_mode=SubViewport.UPDATE_ONCE
 page_print.queue_redraw()
 page_shadows.queue_redraw()
 turning_page.show()
 ui.reset()

func _print_book_page()->void:
 canvas=page_print
 _book_paper()
 draw_bestiary(previous_folio)
 canvas=self

# Modular la figura entera oculta también los destellos dibujados sobre la piel.
func _make_book_shadows(parent:Node2D,snapshot:bool)->Node2D:
 var layer:Node2D=Node2D.new()
 layer.name="Siluetas"
 layer.use_parent_material=true
 layer.self_modulate=Color.BLACK
 parent.add_child(layer)
 layer.draw.connect(_draw_book_shadows.bind(layer,snapshot))
 return layer

func _draw_book_shadows(layer:Node2D,snapshot:bool)->void:
 var id:int=previous_folio if snapshot else game.folio
 var first:int=game.book_slot(id)/Game.BOOK_PAGE*Game.BOOK_PAGE
 canvas=layer
 for position_index:int in range(first,mini(first+Game.BOOK_PAGE,game.book_count())):
  var index:int=game.book_id(position_index)
  if game.creature_known(index): continue
  var slot:Rect2=Game.creature_slot(position_index)
  book_creature(index,Vector2(slot.get_center().x,slot.end.y-20.),THUMB_UNIT,index==id)
 if snapshot and not game.creature_known(id): book_creature(id,BOOK_BASE,BOOK_UNIT,true)
 canvas=self

func _prepare_book_binding()->void:
 menu_layer.use_parent_material=game.panel!="bestiary"
 if not is_instance_valid(book_shadows): book_shadows=_make_book_shadows(menu_layer,false)
 # Las mallas del libro codifican sus coordenadas de textura para tinta.gdshader.
 book_shadows.use_parent_material=true
 if is_instance_valid(page_shadows): page_shadows.use_parent_material=true
 book_shadows.visible=game.panel=="bestiary"
 if not is_instance_valid(book_binding):
  book_binding=Node2D.new()
  book_binding.name="Encuadernacion"
  book_binding.show_behind_parent=true
  menu_layer.add_child(book_binding)
  book_binding.draw.connect(_draw_book_binding)
 book_binding.visible=game.panel=="bestiary"
 book_binding.queue_redraw()

func _draw_book_binding()->void:
 canvas=book_binding
 _book_paper()
 canvas=self

func _book_paper()->void:
 box(FULL,Color("020203fa"))
 box(Rect2(15,9,1570,882),Color("090709"),Color("292529"))
 box(Rect2(20,13,1560,874),Color("040405"),Color("171519"))
 const SPINE:=1001.
 for side:int in [-1,1]:
  var width:float=969. if side<0 else 567.
  canvas.draw_set_transform(Vector2(SPINE,0),0.,Vector2(side,1))
  # El papel se curva al acercarse a la costura, con varios cantos a la vista.
  for layer:int in range(2,-1,-1):
   var edge:float=width+layer*2.
   var y:float=21.+layer*2.
   var leaf:=PackedVector2Array([Vector2(0,39),Vector2(22,29),Vector2(66,22),Vector2(132,19),
    Vector2(edge-6,19),Vector2(edge,24),Vector2(edge,900.-y),Vector2(132,900.-y),
    Vector2(66,897.-y),Vector2(22,890.-y),Vector2(0,880.-y),Vector2(0,39)])
   canvas.draw_colored_polygon(leaf,Color("09080b") if layer==0 else Color("151114"))
   canvas.draw_polyline(leaf,Color(GOLD,.27 if layer==0 else .10),1.,true)
  canvas.draw_texture_rect(atmosphere.noise,Rect2(8,38,width-10,822),false,Color(GOLD,.021))
  wash(Rect2(0,39,86,820),Color("000000ee"),Color("00000000"),false)
  wash(Rect2(9,39,64,820),Color(SILVER,.042),Color(SILVER,0.),false)
 canvas.draw_set_transform(Vector2.ZERO)
 for row:int in 7:
  var center:=Vector2(SPINE,90.+120.*row)
  canvas.draw_line(center-Vector2(9,2),center+Vector2(9,2),Color("443c3d"),1.5,true)
 var ribbon:=PackedVector2Array([Vector2(1476,12),Vector2(1510,12),Vector2(1510,107),Vector2(1493,93),Vector2(1476,107)])
 canvas.draw_colored_polygon(ribbon,Color("36131c"))

func _reveal_inscription(id:int)->void:
 var erase:float=smoothstep(.16,.65,reveal_age)
 var light:float=sin(PI*smoothstep(.12,1.2,reveal_age))
 shine(Vector2(1289,325),254.,Color(GOLD,.23*light))
 if erase<1.:
  heading("??????",Vector2(1044,598),29,Color(SILVER,1.-erase),490,HORIZONTAL_ALIGNMENT_CENTER)
  var tip:Vector2=Vector2(1227.+124.*erase,588)
  canvas.draw_line(tip,Vector2(1351,588),SILVER.lerp(GOLD,erase),2.,true)
  shine(tip,24.,Color(STAMINA_GOLD,sin(PI*erase)))
 else:
  var fade:float=smoothstep(.65,REVEAL_SECONDS,reveal_age)
  var ink:Color=STAMINA_GOLD.lerp(RANK_COLORS[Game.rank_for(id)],fade)
  heading(tr(Game.CREATURES[id][0]),Vector2(1044,598),29,Color(ink,fade),490,HORIZONTAL_ALIGNMENT_CENTER)
 rule(Vector2(1289,617),490,Color(WHITE,.29))

func draw_bestiary(snapshot:int=-1)->void:
 var id:int=game.folio if snapshot<0 else snapshot
 var entry:Array=Game.CREATURES[id]
 var rank:String=Game.rank_for(id)
 var text_ink:Color=RANK_COLORS[rank] if rank in ["A","S",Game.BOSS_RANK] else SILVER
 menu_embers(false,true)
 rule(Vector2(512,119),886,STROKE)
 canvas.draw_texture_rect_region(Game.WeatherWheel.ICONS,Rect2(88,43,42,42),Rect2(256,0,128,128),IVORY)
 heading(game.title,Vector2(150,74),26,IVORY,662)
 txt("%02d / %02d"%[game.book_slot(id)+1,game.book_count()],Vector2(820,72),18,STAMINA_GOLD,2,128)
 var page_index:int=game.book_slot(id)/Game.BOOK_PAGE
 var first:int=page_index*Game.BOOK_PAGE
 for position_index:int in range(first,mini(first+Game.BOOK_PAGE,game.book_count())):
  var index:int=game.book_id(position_index)
  var slot:Rect2=Game.creature_slot(position_index)
  var selected:bool=index==id
  var center:Vector2=slot.get_center()
  var focus:float=ui.weight(slot,selected) if snapshot<0 else float(selected)
  box(slot,Color("050507a6").lerp(Color("231e18db"),focus))
  canvas.draw_rect(slot,Color(GOLD,.48) if selected else Color(SILVER,.09),false,1.)
  var known:bool=game.creature_known(index)
  var backlight:float=.045+.18*focus if known else .29+.13*focus
  canvas.draw_texture_rect(glow,slot,false,Color(SILVER.lerp(GOLD,focus),backlight))
  book_poses[index].update(book_rest,book_time,selected)
  if known: book_creature(index,Vector2(center.x,slot.end.y-20.),THUMB_UNIT,selected)
 if snapshot<0: focus_frame(Game.BOOK_FILTER if game.filter_focused else Game.creature_slot(game.book_slot(id)),&"folio")
 shine(Vector2(1289,325),254.,Color(SILVER,.14))
 if game.creature_known(id):
  if snapshot>=0:
   book_creature(id,BOOK_BASE,BOOK_UNIT,true)
  elif portrait_age<Game.ARRIVAL_SECONDS and (not revealing or portrait_age>0.):
   book_creature(id,BOOK_BASE,BOOK_UNIT,true,book_ash_age())
  if snapshot<0 and revealing:
   _reveal_inscription(id)
  else:
   inscription(tr(entry[0]),Vector2(1044,598),490,29,RANK_COLORS[Game.rank_for(id)])
 else:
  inscription("??????",Vector2(1044,598),490,29,text_ink)
  canvas.draw_line(Vector2(1227,588),Vector2(1351,588),SILVER,2.,true)
 var role:String=tr("Jefe") if id==Game.Tactics.ELDER_WOLF else tr("Común de mazmorra") if id in Game.DUNGEON_COMMON else tr("Especialista") if id>=Crypt.FIRST else tr("Refugio")
 var boss:bool=rank==Game.BOSS_RANK
 if boss:
  for side:int in [-1,1]:
   var edge:=Vector2(1289+side*96,655)
   canvas.draw_line(edge,edge+Vector2(side*38,0),Color(text_ink,.65),1.5,true)
   canvas.draw_circle(edge,2.5,text_ink)
 middle(role+"    ·    "+tr("Rango")+" "+rank,Vector2(1289,662),20 if boss else 17,text_ink,true)
 canvas.draw_multiline_string(serif,Vector2(1045,708),tr(entry[1]),HORIZONTAL_ALIGNMENT_CENTER,488,18,5,text_ink)
 rule(Vector2(512,798),886,STROKE)
 var pages:int=ceili(float(game.book_count())/Game.BOOK_PAGE)
 middle("%d   /   %d"%[page_index+1,pages],Vector2(830,848),20,PEARL,true)
 for direction:int in [-1,1]:
  var arrow:=Game.book_arrow(direction)
  var enabled:bool=page_index+direction>=0 and page_index+direction<pages
  tab_key(arrow,&"bag_prev" if direction<0 else &"bag_next",get_viewport().get_mouse_position(),enabled)
 var selector:Rect2=Game.BOOK_FILTER
 var pointer:Vector2=get_viewport().get_mouse_position()
 ui_tile(selector,game.filter_focused,selector.has_point(pointer))
 var center:Vector2=selector.get_center()+Vector2(0,7)
 var fade:float=smoothstep(0.,1.,rank_age)
 var value:String=tr("Todos") if game.book_rank.is_empty() else game.book_rank
 var ink:Color=RANK_COLORS.get(game.book_rank,PEARL)
 middle(tr("Rango"),center-Vector2(54,0),19,ink if game.book_rank in ["A","S",Game.BOSS_RANK] else SILVER,true)
 middle(value,center+Vector2(50,6.*(1.-fade)),20,Color(ink,.4+.6*fade),true)
 for side:int in [-1,1]:
  var tip:Vector2=selector.get_center()+Vector2(side*(142.+4.*(1.-fade)),0)
  var tint:Color=GOLD if game.filter_focused or selector.has_point(pointer) else SILVER
  for sign_y:int in [-1,1]:
   canvas.draw_line(tip,tip+Vector2(-side*7,sign_y*7),tint,1.6,true)
 var back:Rect2=Game.BESTIARY_BACK
 ui_tile(back,false,back.has_point(get_viewport().get_mouse_position()))
 if hud_device>=0:
  item_style.draw_back_hint(canvas,serif,back,tr("Volver"),hud_binding(&"equipment_cancel"))
 else:
  draw_key_label(back.position+Vector2(26,28),tr("ESC"),true)
  txt(tr("Volver"),back.position+Vector2(55,35),20,SILVER,0,back.size.x-55,true)

func update_practice_pose(id:int,selected:bool)->void:
 # Estas pieles se dibujan fuera de la malla interpolada de las miniaturas.
 var exact:bool=selected or id in [Game.Tactics.THIEF,Game.Tactics.RODENT,Game.Tactics.WOLF,Game.Tactics.ELDER_WOLF]
 book_poses[id].update(book_rest,book_time,exact)

func boss_label(at:Vector2,size:int)->void:
 var label:=tr("Jefe")+"    ·    "+tr("Rango")
 middle(label,at-Vector2(16,0),size,IVORY,true)
 boss_display.rank(self,at+Vector2(serif.get_string_size(label,0,-1,size).x*.5+4,-size*.34),size*.69)

func draw_practice()->void:
 var wheel:bool=game.practice_form>=0
 var id:int=game.practice_selection()
 var cursor:Vector2=get_viewport().get_mouse_position()
 box(FULL,Color("050507e3"))
 inscription(tr("Variantes") if wheel else game.title,Vector2(86,78),946,28)
 if wheel:
  var center:Vector2=Game.PRACTICE_CENTER
  var sector:float=game.practice_angle()
  for i:int in game.practice_groups[game.focus].size():
   var selected:bool=i==game.practice_form
   var angle:float=i*sector-PI*.5
   var point:Vector2=center+Vector2.from_angle(angle)*203.
   var ink:Color=UI_ACCENT if selected else SILVER
   canvas.draw_arc(center,203.,angle-sector*.5+.018,angle+sector*.5-.018,96,Color(ink,.14 if selected else .04),174.,true)
   canvas.draw_arc(center,290.,angle-sector*.5+.018,angle+sector*.5-.018,96,Color(ink,1. if selected else .28),3. if selected else 1.,true)
   var variant:int=game.practice_groups[game.focus][i]
   update_practice_pose(variant,selected)
   book_creature(variant,point+Vector2(0,60),46.,selected)
   if selected: diamond(center+Vector2.from_angle(angle)*290.,7.,UI_ACCENT)
  if id in Game.BOSSES: boss_label(center,22)
  else: middle(tr("Rango")+" "+Game.rank_for(id),center,22,UI_ACCENT,true)
  middle("%d / %d"%[game.practice_form+1,game.practice_groups[game.focus].size()],center+Vector2(0,32),18,SILVER)
 else:
  for i:int in game.practice_groups.size():
   var representative:int=game.practice_groups[i][0]
   var slot:Rect2=Game.practice_slot(i)
   var selected:bool=i==game.focus
   box(slot,Color("050507a6"))
   ui_tile(slot,selected,slot.has_point(cursor))
   canvas.draw_rect(slot,UI_ACCENT if selected else Color(SILVER,.16),false,1.)
   update_practice_pose(representative,selected)
   book_creature(representative,slot.get_center()+Vector2(0,47),THUMB_UNIT,selected)
   txt(Game.rank_for(representative),slot.position+Vector2(10,22),15,UI_ACCENT)
 shine(Vector2(1280,380),245.,Color(GOLD,.15))
 book_creature(id,Vector2(1280,545),BOOK_UNIT,true)
 inscription(tr(Game.CREATURES[id][0]),Vector2(1045,607),470,26,IVORY)
 if id in Game.BOSSES: boss_label(Vector2(1280,668),20)
 else: middle(tr("Rango")+" "+Game.rank_for(id),Vector2(1280,668),20,UI_ACCENT,true)
 rule(Vector2(800,774),1430,STROKE)
 key_hint(Game.PRACTICE_BACK.get_center()+Vector2(0,6),hud_binding(&"equipment_cancel" if hud_device>=0 else &"ui_cancel"),tr("Cancelar"),20,true)
 key_hint(Game.PRACTICE_SWITCH.get_center()+Vector2(0,6),hud_binding(&"practice_form"),tr("Rangos") if wheel else tr("Variantes"),20,true)
 key_hint(Game.PRACTICE_APPLY.get_center()+Vector2(0,6),hud_binding(&"equipment_confirm"),tr("Invocar"),20,true)

func draw_panel_content()->void:
 if game.panel=="practice":
  draw_practice()
  return
 if game.panel=="bestiary":
  draw_bestiary()
  return
 # Un redibujado durante el cierre debe reconstruir el atlas bajo la máscara.
 if game.panel=="map" or (atlas_retained and game.panel in ["","wheel"]):
  world_plan()
  return
 if game.panel=="creator":
  draw_creator()
  return
 if game.panel=="camp_stats":
  var cursor:Vector2=get_viewport().get_mouse_position()
  bag_header(cursor)
  bag_details(cursor)
  return
 if game.panel=="inventory":
  bag_header(get_viewport().get_mouse_position())
  return
 if game.panel in ["shop","weather","wheel"]:
  shop_panel()
  return
 if game.panel in ["chat","reply","answer"]:
  talk()
  return
 last_voice=-1
 if game.panel!="": popup()

func wash(r:Rect2,start:Color,finish:Color,vertical:bool=true)->void:
 var a:=r.position
 var b:=r.end
 canvas.draw_polygon(PackedVector2Array([a,Vector2(b.x,a.y),b,Vector2(a.x,b.y)]),PackedColorArray([start,start if vertical else finish,finish,finish if vertical else start]))

func world_light(origin:Vector2)->void:
 var ink:ShaderMaterial=material as ShaderMaterial
 var light:=Vector3.ZERO
 var tint:Color=CombatFX.SUN
 for o:Dictionary in game.fx:
  if o.age>.26 or o.kind not in [Game.Feedback.HIT,Game.Feedback.SHATTER]: continue
  var power:float=(1.-o.age/.26)**2
  if not o.get("critical",false): power*=.52
  if power<=light.z: continue
  var point:Vector2=pos(o.p.x,o.p.y)
  light=Vector3(point.x,point.y,power)
  tint=CombatFX.ICE if o.get("timed",false) else CombatFX.SUN
 for flight:Game.SoulFlight in game.soul_flights:
  if flight.statue and game.is_mfu(): continue
  var delta:float=flight.age-Game.SoulFlight.ARRIVAL
  var power:float=.33*smoothstep(-.4,0.,delta)*(1.-smoothstep(0.,.42,delta))
  if power>light.z:
   var chest:Vector2=soul_chest() if flight.drop_tile>=0 else pos(game.x,game.y+1.57)
   light=Vector3(chest.x,chest.y,power)
   tint=RANK_COLORS[Game.BOSS_RANK] if flight.drop_tile>=0 and flight.boss else soul_fx.palette[flight.grade+1]
 for tr:Game.ImpactField.Trace in game.impacts.traces:
  if tr.age>=.46 or not tr.fractures: continue
  var power:float=.91*tr.power*(1.-tr.age/.46)**2
  if power>light.z:
   var flash_at:=pos(tr.x,.29)
   light=Vector3(flash_at.x,flash_at.y,power)
   tint=impact_color(tr)
 ink.set_shader_parameter("combat_light",light)
 ink.set_shader_parameter("combat_tint",tint)
 ink.set_shader_parameter("weather",climate())
 ink.set_shader_parameter("weather_strength",weather_strength)
 ink.set_shader_parameter("weather_time",clock)
 ink.set_shader_parameter("give",WorldWeather.all_bodies(climate(),weather_strength))
 ink.set_shader_parameter("airflow",atmosphere.flow)
 ink.set_shader_parameter("wind_pressure",atmosphere.pressure)
 ink.set_shader_parameter("twilight",dusk)
 ink.set_shader_parameter("sheet_light",atmosphere.flash)
 ink.set_shader_parameter(&"hearth_heat",camp_heat())
 ink.set_shader_parameter("fire_x",pos(fire_x,0).x if camp_heat()>0. else -10000.)
 ink.set_shader_parameter("floor_scroll",800.0-center.x)
 ink.set_shader_parameter("wall_x",origin.x)
 ink.set_shader_parameter("wall_y",origin.y)
 ink.set_shader_parameter("candle_pulse",(0.94+0.045*sin(clock*5.2)+0.025*sin(clock*8.6))*(1.0+0.65*dusk))

const CHAPEL_SCALE:=1.14
const CHAPEL_FLOOR_OFFSET:=51.0

func environment(offset:float=0.)->void:
 var floor_y:=pos(0,0).y
 var tone:=Color.WHITE.lerp(lighting(Vector2(800,450)),0.12+0.41*weather_strength)
 # The wall meets the paving at row 728 of the chapel painting.
 var horizon:=floor_y-CHAPEL_FLOOR_OFFSET
 var scale_px:=CHAPEL_SCALE
 var backdrop:=Vector2(1672,728)*scale_px
 var travel:float=800.-center.x+offset*u
 var camera:=Vector2(travel,450.+game.camera_height()*u-floor_y)
 var anchor:=Vector2(-85.0,horizon-backdrop.y+1)
 chapel.scale=Vector2.ONE*scale_px
 chapel.scroll_offset=anchor-Vector2(travel*chapel.scroll_scale.x,0.)
 chapel.woodland.scroll_offset=Vector2(-350.,-96.)-camera*chapel.woodland.scroll_scale
 chapel.near_trees.scroll_offset=Vector2(-264.,-114.)-camera*chapel.near_trees.scroll_scale
 var origin:=chapel.scroll_offset
 tone*=daylight
 chapel.woodland.modulate=tone
 chapel.near_trees.modulate=tone
 var forest_at:=chapel.woodland.scroll_offset
 var forest_size:=chapel.WOODLAND.get_size()*chapel.woodland.scale
 var cloud_offset:=camera*(chapel.CLOUD_SCROLL-chapel.woodland.scroll_scale)/forest_size
 chapel.canopy.set_shader_parameter(&"sky",Vector4(cloud_offset.x,cloud_offset.y,atmosphere.flow,atmosphere.flash))
 stage_ink.set_shader_parameter(&"forest_rect",Vector4(forest_at.x,forest_at.y,forest_size.x,forest_size.y))
 var paving_tint:Color=tone*Color(1.02,.96,1.19) if chapel.gallery else tone
 stage_ink.set_shader_parameter(&"chapel_floor_tint",paving_tint)
 chapel.modulate=tone
 chapel.animate(clock,travel,climate(),breeze(),weather_strength)
 # La campana reacciona más tarde y con más inercia que las llamas y la cinta.
 var bell_x:float=origin.x+chapel.bell.position.x*scale_px
 var swing:=0.
 for tr:Game.ImpactField.Trace in game.impacts.traces:
  if tr.age>1.45 or tr.power<.42: continue
  var strike_at:=pos(tr.x,1.08 if tr.move==Game.Tactics.Move.BOLT else .16)
  atmosphere.impulse(strike_at,(2.25+tr.span)*u,tr.age,tr.power)
  if not tr.fractures: continue
  var dx:float=(bell_x-strike_at.x)/u
  var lag:float=tr.age-.04*absf(dx)
  if lag<=0.: continue
  var force:float=tr.power*(1.-smoothstep(1.,5.6,absf(dx)))
  swing+=force*sin(8.*lag)*exp(-lag*2.7)*clampf(dx,-1.,1.)
 chapel.bell.rotation-=.068*swing
 chapel.ribbon.rotation-=.37*swing
 for flame_sprite:Sprite2D in chapel.flames:
  flame_sprite.self_modulate=Color.WHITE/daylight
  var gust:=atmosphere.displacement(origin+flame_sprite.position*scale_px)
  flame_sprite.rotation+=clampf(gust.x*.008,-.53,.53)
  flame_sprite.scale.y*=1.-minf(.5,gust.length()*.006)
 world_light(origin)
 stage_ink.set_shader_parameter(&"floor_scroll",800.-center.x+offset*u)
 draw_texture_rect_region(chapel.floor_source,Rect2(0,horizon,1600,344),Rect2(0,728,1600,213),paving_tint)
 draw_tracks()
 if chapel.gallery:
  chapel.gallery.draw_lip(self,800.-center.x+offset*u,floor_y,tone)
 else:
  for wick:Vector2 in chapel.WICKS:
   var t:=clock*5.2+wick.x
   var flame:Vector2=origin+wick*scale_px
   var strength:=.92+.06*sin(t)+.04*sin(t*2.7)
   shine(flame,(47.+12.*dusk)*strength,Color(1.,.51,.18,.16*strength))
   shine(flame,17.*strength,Color(1.,.59,.18,.38*strength))
   shine(flame,5.*strength,Color("fff2bfed"))
  # UV band 14 selects the window light shafts in tinta.
  draw_colored_polygon(PackedVector2Array([Vector2.ZERO,Vector2(1600,0),FULL.end,Vector2(0,900)]),WHITE,
   PackedVector2Array([Vector2(0,14),Vector2(1,14),Vector2(1,15),Vector2(0,15)]),atmosphere.noise)
 atmosphere.dust(self,origin,scale_px)
 if game.panel!="creator": atmosphere.layer(self,false)
 wash(Rect2(0,0,1600,126),Color("05050740"),Color("05050700"))
 wash(Rect2(0,765,1600,135),Color("05050700"),Color("05050748"))
# One character owns a contiguous set of cels. 24..27 are the guard strip.
const BODY_BASE:=5
const GUARD_ATLAS:=10

const REST_PERIOD:=[4.55,4.0,3.8,3.6,4.6]
const WINDUP:=[0.35,0.28,0.21,0.27,0.38]

const EVA_WALK: Texture2D = preload("res://art/Eva_Trote_24_1.png")
const EVA_RUN: Texture2D = preload("res://art/Eva_Sprint_48.png")
const EVA_JUMP: Texture2D = preload("res://art/Eva_Salto_48.png")
const EVA_ROLL: Texture2D = preload("res://art/Eva_Voltereta_48.png")
const EVA_DASH: Texture2D = preload("res://art/Eva_Dash_20.png")
enum MfuPose { FRONT, IDLE, TROT, SPRINT, JUMP, ROLL, DASH, REST, STAND, TURN, BRAKE, WOUNDED, BACKSTEP, WOUNDED_BACKSTEP, DROP }
const DROP_SOLES:Array[int]=[492,492,492,492,497,504,514,526,539,554,571,590,612,636,662,689,717,747,778,806]
const MfuProportions=preload("res://scripts/mfu_proportions.gd")
const MFU_FULL_BODY:Texture2D=preload("res://art/MFU/MFU FULL BODY.webp")
static var MFU_LINEAGE_PROFILE:Texture2D=preload("res://scripts/mfu_profile.gd").texture(true)
static var MFU_PROFILE:Texture2D=preload("res://scripts/mfu_profile.gd").texture()
static var MFU_SHEETS: Array[Texture2D] = [
 preload("res://art/MFU_Idle_Frontal.webp"),
 _mfu_sheet(preload("res://art/MFU/MFU-Idle.webp")),
 _mfu_sheet(preload("res://art/MFU/MFU-Trote.webp")),
 _mfu_sheet(preload("res://art/MFU/MFU-Sprint.webp")),
 _mfu_sheet(preload("res://art/MFU/MFU-Salto.webp")),
 _mfu_sheet(preload("res://art/MFU/MFU-Voltereta.webp")),
 _mfu_sheet(preload("res://art/MFU/MFU-Dash.webp")),
 _mfu_sheet(preload("res://art/MFU/MFU-Descanso.webp")),
 _mfu_sheet(preload("res://art/MFU/MFU-Levantarse.webp")),
 _mfu_sheet(preload("res://art/MFU/MFU-Giro.webp")),
 _mfu_sheet(preload("res://art/MFU/MFU-Frenada.webp")),
 _optional_mfu_sheet("res://art/MFU/MFU-Herida.webp"),
 _optional_mfu_sheet("res://art/MFU/MFU-Retroceso.webp"),
 _optional_mfu_sheet("res://art/MFU/MFU-Retroceso-Herida.webp"),
 _optional_mfu_sheet("res://art/MFU/MFU-BajarPlataforma.webp")]

static func _optional_mfu_sheet(path:String)->Texture2D:
 return _mfu_sheet(load(path)) if ResourceLoader.exists(path) else null

static func _mfu_sheet(source:Texture2D)->Texture2D:
 # Escala uniforme del atlas para las coordenadas de las articulaciones.
 var sheet:Image=source.get_image()
 sheet.shrink_x2()
 return ImageTexture.create_from_image(sheet)

const EVA_ICON := preload("res://art/EVA_FULL_BODY (2).png")
const CAYN_ICON:Texture2D=preload("res://art/Cayn FULL BODY.webp")
const CAYN_BOUNDS:=Rect2(617,103,1233,3187)
const CAYN_ANCHOR:float=.405
const EVA_REFUGE:Texture2D=preload("res://art/EVA DISEÑO.webp")
const EVA_REFUGE_BOUNDS:=Rect2(47,136,521,1670)
const EVA_TALK_BOUNDS:=Rect2(664,136,502,1670)
const CAYN_REFUGE:Texture2D=preload("res://art/CAYN DISEÑO.webp")
const CAYN_REFUGE_BOUNDS:=Rect2(27,26,551,1780)
const CAYN_TALK_BOUNDS:=Rect2(669,26,505,1780)
const EVA_ACTIONS := preload("res://art/Eva_Actions_Anime.png")
const EVA_IDLE: Texture2D = preload("res://art/Eva_Idle_24_12fps.png")
const EVA_IDLE_TINT := Color(0.914,0.914,0.914,1.0)
@onready var eva_actions:Texture2D=preload("res://scripts/eva_atlas.gd").prepare(EVA_ACTIONS)

# Ground pivots for idle, blink, jump, guard, windup and thrust.
const EVA_PIVOTS:=[Vector2(255,500),Vector2(255,500),Vector2(255,498),Vector2(236,498),Vector2(244,498),Vector2(189,485)]

func eva_pose(at:Vector2,h:float,dir:int,tint:Color,step:int=-1,tilt:float=0.0,action:int=0)->void:
 var breath:=sin(clock*TAU/3)
 if dir==0:
  var height:=h*(1.0+0.004*breath)
  var width:=height*876/3120
  actor_region(EVA_ICON,Rect2(at.x-width*0.5,at.y-height,width,height),Rect2(665,187,876,3120),tint)
  return
 if step>=0 and game.run_blend>=0.5:
  var region: Rect2 = Rect2((step%8)*608,(step>>3)*864,608,864)
  pose_transform(Transform2D(tilt,Vector2(dir,1)*(h/822.0),0.,at))
  actor_region(EVA_RUN,Rect2(-304,-842,608,864),region,tint)
 elif step>=0:
  var src_walk: Rect2 = Rect2((step%6)*512,floori(step/6.0)*864,512,864)
  pose_transform(Transform2D(tilt,Vector2(dir,1)*(h/822.0),0.,at))
  actor_region(EVA_WALK,Rect2(-256,-842,512,864),src_walk,tint)
 elif action==0:
  var cel: int = int(clock*12.0)%24
  var idle_region: Rect2 = Rect2((cel%8)*320,(cel>>3)*880,320,880)
  pose_transform(Transform2D(tilt,Vector2(dir,1)*(h/839.0),0.,at))
  actor_region(EVA_IDLE,Rect2(-160,-867,320,880),idle_region,tint*EVA_IDLE_TINT)
 elif action==2:
  var jump_frame: int
  if game.grounded:
   jump_frame = 38 + clampi(int(10.0*(1.0-game.remaining("land")/0.18)),0,9)
  elif game.vy>=0.0:
   # Cels 0–12 anticipate takeoff on the ground.
   jump_frame = 25 - roundi(12.0*clampf(game.vy/Game.JUMP_SPEED,0.0,1.0))
  else:
   var impact_speed: float = sqrt(game.vy*game.vy+2.0*Game.FALL_GRAVITY*game.y)
   jump_frame = 25 + roundi(12.0*clampf(-game.vy/impact_speed,0.0,1.0))
  var jump_region: Rect2 = Rect2((jump_frame%8)*768,(jump_frame>>3)*864,768,864)
  pose_transform(Transform2D(0.0,Vector2(dir,1)*(h/822.0),0.0,at))
  actor_region(EVA_JUMP,Rect2(-384,-842,768,864),jump_region,tint)
 else:
  var unit:=h/(486.0 if action<3 else 462.0)
  var src:=Rect2(action%3*512,action/3*512,512,512)
  pose_transform(Transform2D(tilt,Vector2(dir,1)*unit,0.,at))
  actor_region(eva_actions,Rect2(-EVA_PIVOTS[action],src.size),src,tint)
 canvas.draw_set_transform(Vector2.ZERO)

var mfu_arms := preload("res://scripts/mfu_arms.gd").new()
var rest_motion:=preload("res://scripts/mfu_rest_motion.gd").new()
const BACKSTEP_SCRIPT:String="res://scripts/mfu_backstep.gd"
var backstep_motion:RefCounted=load(BACKSTEP_SCRIPT).new() if ResourceLoader.exists(BACKSTEP_SCRIPT) else null
var mfu_hair := preload("res://scripts/mfu_hair.gd").new()

# Compensa la trayectoria dibujada en la hoja para que el salto siga la física.
const MFU_JUMP_PIVOTS: Array[Vector2] = [
 Vector2(192,940),Vector2(192,940),Vector2(192,940),Vector2(192,940),
 Vector2(192,940),Vector2(190,894),Vector2(188,839),Vector2(186,791),
 Vector2(184,746),Vector2(183,705),Vector2(182,667),Vector2(182,632),
 Vector2(183,602),Vector2(184,575),Vector2(185,552),Vector2(186,533),
 Vector2(188,518),Vector2(190,505),Vector2(192,496),Vector2(194,492),
 Vector2(196,491),Vector2(198,494),Vector2(200,499),Vector2(201,509),
 Vector2(201,523),Vector2(200,540),Vector2(199,559),Vector2(198,583),
 Vector2(197,610),Vector2(196,640),Vector2(195,674),Vector2(194,712),
 Vector2(193,752),Vector2(192,796),Vector2(192,845),Vector2(192,905),
 Vector2(192,940),Vector2(192,940),Vector2(192,940),Vector2(192,940)]

# Sincronizar la extensión de la pierna en los ciclos de 24 y 16 poses.
func mfu_stride_frames(phase:float, blend:float)->Vector2i:
 var half:int=int(phase*2.0)
 var step:float=phase*2.0-half
 var extension:float=lerpf(9.0/12.0,4.0/8.0,blend)
 var frames:Vector2
 if step<extension:
  frames=Vector2(9,4)*(step/extension)
 else:
  frames=Vector2(9,4).lerp(Vector2(12,8),(step-extension)/(1.0-extension))
 return Vector2i(12*half+mini(11,floori(frames.x)),8*half+mini(7,floori(frames.y)))


# Insertar un paso a mitad de las celdas indicadas, sin alterar la duración.
const MFU_INBETWEENS: Array = [
 [1,3,9,13,16,21], [1,3,5,8,10,12],
 [8,10,20,22], [3,4,11,12], [],
 [1,2,3,4,42,43,44,45], [],
 [], [], [2,4,6,11], []
]

func mfu_half_step(pose:MfuPose, index:int, pivot:Vector2)->Transform2D:
 var heads:Array=mfu_hair.HEAD[pose]
 var a:Vector3=heads[index%heads.size()]
 var b:Vector3=heads[(index+1)%heads.size()]
 var from_head:=Vector2(a.x,a.y)-pivot
 var to_head:=Vector2(b.x,b.y)-pivot
 if pose in [MfuPose.TROT,MfuPose.SPRINT]:
  # En suspensión ambas suelas están libres.
  return Transform2D(0.0,Vector2(0,(b.y-a.y)*0.5))
 # Girar el dibujo completo sobre el apoyo sin estirar la silueta.
 var angle:float=clampf(from_head.angle_to(to_head)*0.5,-0.025,0.025)
 return Transform2D(angle,Vector2.ZERO)

# Centros de la mano en el atlas a un cuarto de escala, interpolados entre poses.
const SOUL_HAND_KEYS: Dictionary = {
 MfuPose.JUMP:[Vector2(47,172),Vector2(47,175),Vector2(42,126),Vector2(40,91),Vector2(42,70),Vector2(46,63),Vector2(50,71),Vector2(55,93),Vector2(59,127),Vector2(66,176),Vector2(70,174)],
 MfuPose.BRAKE:[Vector2(43,50),Vector2(44,61),Vector2(41,74),Vector2(49,75),Vector2(61,67),Vector2(62,65),Vector2(48,65),Vector2(47,64)],
 MfuPose.TURN:[Vector2(73,39),Vector2(66,40),Vector2(53,42),Vector2(44,49),Vector2(28,63),Vector2(25,70),Vector2(32,44),Vector2(25,45)],
 MfuPose.REST:[Vector2(77,65),Vector2(90,76),Vector2(65,85)],
 MfuPose.STAND:[Vector2(65,85),Vector2(68,85),Vector2(83,81),Vector2(101,77),Vector2(112,72),Vector2(106,69),Vector2(87,65),Vector2(81,64)],
 MfuPose.DASH:[Vector2(73,59),Vector2(58,67),Vector2(48,61),Vector2(48,61),Vector2(48,61),Vector2(48,61),Vector2(49,61),Vector2(60,61)],
 MfuPose.ROLL:[Vector2(78,68),Vector2(91,83),Vector2(128,56),Vector2(126,97),Vector2(34,117),Vector2(32,98),Vector2(108,60),Vector2(93,76)]
}

func mfu_soul_hand(pose:MfuPose,index:int,lean:Vector2)->Vector2:
 if pose in [MfuPose.TROT,MfuPose.SPRINT]:
  var sprint:bool=pose==MfuPose.SPRINT
  var half:int=8 if sprint else 12
  var joints:Array[Vector4]=mfu_arms.SPRINT if sprint else mfu_arms.TROT
  var joint:Vector4=joints[2*(index%half)+int(index>=half)]
  var hand:Vector2=Vector2(joint.z,joint.w)
  return hand+lean
 if not SOUL_HAND_KEYS.has(pose): return Vector2(194,260)
 var keys:Array=SOUL_HAND_KEYS[pose]
 var step:int=4 if pose==MfuPose.JUMP else (8 if pose==MfuPose.REST else (6 if pose==MfuPose.ROLL else (3 if pose==MfuPose.DASH else 2)))
 var frame:float=minf(float(index)/step,keys.size()-1)
 var start:Vector2=keys[floori(frame)]
 return start.lerp(keys[ceili(frame)],frame-floorf(frame))*4.

# Contornos de la celda inicial. El brazo extendido queda detrás del torso.
var soul_arm_outline:PackedVector2Array=PackedVector2Array([
 Vector2(167,112),Vector2(184,99),Vector2(201,112),Vector2(200,132),
 Vector2(190,169),Vector2(189,186),Vector2(195,241),Vector2(204,252),
 Vector2(207,262),Vector2(203,269),Vector2(195,271),Vector2(187,268),
 Vector2(182,263),Vector2(183,241),Vector2(172,209),Vector2(166,187)])
var soul_body_outline:PackedVector2Array=PackedVector2Array([
 Vector2.ZERO,Vector2(384,0),Vector2(384,190),Vector2(226,190),
 Vector2(226,209),Vector2(223,230),Vector2(226,250),Vector2(227,270),Vector2(384,270),
 Vector2(384,512),Vector2(0,512)])

func draw_mfu(at: Vector2, height: float, face: int, tint: Color, pose: MfuPose, phase: float, echo: bool = false, statue_turn:bool=false)->void:
 # El retroceso comparte las dos hojas. Resolver la pose antes de calcular la cuadrícula.
 if pose==MfuPose.BACKSTEP or pose==MfuPose.WOUNDED_BACKSTEP:
  if not backstep_motion or not MFU_SHEETS[MfuPose.BACKSTEP] or not MFU_SHEETS[MfuPose.WOUNDED_BACKSTEP]:
   pose=MfuPose.TROT
 elif not MFU_SHEETS[pose]:
  pose=MfuPose.JUMP if pose==MfuPose.DROP else MfuPose.IDLE
 var sheet: Texture2D = MFU_SHEETS[pose]
 var idle: bool = pose==MfuPose.FRONT or pose==MfuPose.IDLE
 var cols: int = 6 if pose==MfuPose.DASH else 8
 var rows: int = 3 if idle else 6
 var compact_sheet: bool = pose!=MfuPose.FRONT and pose!=MfuPose.ROLL
 if compact_sheet:
  rows=Air.RainContact.GRID[pose].y
  if pose==MfuPose.DASH: rows=4
 var cell: Vector2 = sheet.get_size()/Vector2(cols,rows)
 var katana_motion:bool=projecting_hero and not statue_turn and pose!=MfuPose.FRONT and game.is_mfu() and game.combat_arm()==OriginWeapon.KATANA
 var cursor:float=fposmod(clock*(24. if katana_motion else 12.),cols*rows) if idle else phase*cols*rows
 if creator_view and pose==MfuPose.IDLE: cursor=0.
 var preview_lift:float=0.
 if pose==MfuPose.FRONT and (dialogue_portrait or creator_view):
  # El fotograma 13 mantiene la cabeza centrada en la vista ampliada de BETA.
  cursor=13. if creator_view else 0.
  if creator_view:
   var breath:float=.32*sin(clock*TAU/4.2)
   preview_lift=-1.65*breath
   stage_ink.set_shader_parameter(&"mfu_preview_breath",breath)
 var index:int=clampi(floori(cursor),0,cols*rows-1)
 var resting:bool=pose in [MfuPose.REST,MfuPose.STAND]
 if resting:
  cursor=clampf(cursor,0.,cols*rows-1.)
  index=roundi(cursor)
 var reach:float=game.soul_reach() if projecting_hero and pose==MfuPose.IDLE and not statue_turn else 0.
 if reach>0.:
  index=0
  cursor=0.
 var lean:=Vector2.ZERO
 if pose in [MfuPose.TROT,MfuPose.SPRINT] and not creator_view and game.run_blend>0.0 and game.run_blend<1.0:
  var frames:Vector2i=mfu_stride_frames(phase,game.run_blend)
  index=frames.x if pose==MfuPose.TROT else frames.y
  var trot:Vector3=mfu_hair.HEAD[MfuPose.TROT][frames.x%12]
  var sprint:Vector3=mfu_hair.HEAD[MfuPose.SPRINT][frames.y%8]
  lean=Vector2(sprint.x-trot.x,sprint.y-trot.y)*(game.run_blend-(1.0 if pose==MfuPose.SPRINT else 0.0))
 var src: Rect2 = Rect2(Vector2(index%cols,floori(float(index)/cols))*cell,cell)
 var pivot: Vector2 = Vector2(cell.x*0.5,867 if idle else 842)
 var unit: float = height/(839.0 if idle else 822.0)
 if compact_sheet or pose==MfuPose.ROLL:
  pivot=MFU_JUMP_PIVOTS[index] if pose==MfuPose.JUMP else Vector2(cell.x*0.5,492.0)
  if pose==MfuPose.DROP: pivot.y=DROP_SOLES[mini(index,19)]
  if resting:
   pivot.x=306.0
   var neighbor:int=ceili(cursor) if cursor>index else floori(cursor)
   rest_motion.sample(pose,index,neighbor,absf(cursor-index),pivot)
  unit=height/469.0
 if katana_motion and reach==0.:
  if not game.soul_flights.is_empty():
   soul_heart=at+(mfu_soul_hand(pose,index,lean)-pivot)*Vector2(face,1)*unit
  KatanaSheets.draw(self,at,KatanaSheets.MOTION[pose],index,pose,pivot,face,tint,echo)
  return
 var body:=Transform2D(0.0,Vector2(-1 if face<0 else 1,1)*unit,0.0,at)
 var backstep:bool=pose==MfuPose.BACKSTEP or pose==MfuPose.WOUNDED_BACKSTEP
 if backstep:
  backstep_motion.sample(phase,Game.MFU_BACKSTEP_PIXELS,index,pose==MfuPose.WOUNDED_BACKSTEP)
  body=body*backstep_motion.torso
 if pose==MfuPose.FRONT and cursor-index>=0.5 and cursor-index<1.0 and index in MFU_INBETWEENS[pose] and lean.is_zero_approx():
  body=body*mfu_half_step(pose,index,pivot)
 if projecting_hero and game.is_mfu() and not game.soul_flights.is_empty():
  var hand:Vector2=mfu_soul_hand(pose,index,lean)
  if resting: hand+=rest_motion.offset(hand)
  soul_heart=body*(hand-pivot)
 if projecting_hero and not echo:
  if backstep:
   draw_set_transform_matrix(floor_projection*body)
   for i:int in backstep_motion.points.size():
    var altitude:float=(shadow_floor-(body*backstep_motion.points[i]).y)/shadow_height
    var local:Vector2=backstep_motion.grid[i]/cell
    backstep_motion.colors[i]=Color(clampf(.25+.5*altitude,0.,1.),local.x,local.y,shadow_opacity)
   for i:int in backstep_motion.upper_points.size():
    var altitude:float=(shadow_floor-(body*backstep_motion.upper_points[i]).y)/shadow_height
    var local:Vector2=backstep_motion.upper[i]/cell
    backstep_motion.upper_colors[i]=Color(clampf(.25+.5*altitude,0.,1.),local.x,local.y,shadow_opacity)
   backstep_motion.draw(self,MFU_SHEETS[MfuPose.WOUNDED_BACKSTEP],sheet,src,Vector2(-2,0),tint,true)
   draw_set_transform_matrix(body)
  elif resting:
   draw_set_transform_matrix(floor_projection*body)
   var colors:=PackedColorArray()
   colors.resize(rest_motion.points.size())
   for i:int in colors.size():
    var altitude:float=(shadow_floor-(body*rest_motion.points[i]).y)/shadow_height
    var local:Vector2=rest_motion.grid[i]/cell
    colors[i]=Color(clampf(.25+.5*altitude,0.,1.),local.x,local.y,shadow_opacity)
   rest_motion.draw(self,sheet,src,Vector2(-2,0),colors)
   draw_set_transform_matrix(body)
  else:
   project_piece(sheet,Rect2(-pivot,cell),src,body)
 pose_transform(body)
 var data: Dictionary = game.draft if creator_view else game.profile
 if not world_actors: mfu_colors(data.look,false)
 if creator_view:
  var outfit:int=data.look[Game.CLOTHING]
  var dressed:bool=outfit<4 and not game.bare_preview and idle
  stage_ink.set_shader_parameter(&"mfu_dressed",dressed)
  if dressed:
   var fitted:Texture2D=TravelClothes.FITTED[outfit]
   var anchor:Vector3=TravelClothes.FRONT[outfit] if pose==MfuPose.FRONT else TravelClothes.SIDE[outfit]
   stage_ink.set_shader_parameter(&"mfu_tailoring",anchor)
   stage_ink.set_shader_parameter(&"mfu_garb",fitted)
   stage_ink.set_shader_parameter(&"mfu_rim",TravelClothes.RIMS[outfit])
 if not world_actors: stage_ink.set_shader_parameter(&"mfu_preview_shape",MfuProportions.shape(data.look))
 var hair_index: int = int(data.get("mfu_hair",0))
 var head:Vector2=MfuProportions.pivot(pose,index)
 var hair_mount:Transform2D=mount(piece_transform,head,head-pivot+lean+Vector2.DOWN*preview_lift,0.0,Vector2.ONE*MfuProportions.HEAD_SCALE)
 if resting:
  hair_mount=mount(piece_transform,head,head-pivot+rest_motion.offset(head),rest_motion.head_turn)
 var bend:=Transform2D.IDENTITY
 if projecting_hero and game.mfu_wounded() and pose in [MfuPose.TROT,MfuPose.SPRINT,MfuPose.BRAKE]:
  var effort:float=1.-float(game.life)/game.max_life
  var inhale:float=FemaleMotion.sample(FemaleMotion.EVA_LIFT,clock)/9.
  var strength:float=effort*lerpf(.54,.24,game.run_blend)
  if pose==MfuPose.BRAKE:
   var start_phase:float=0. if game.mfu_brake_sprint else 2.0/Game.MFU_BRAKE_FRAMES
   # Soltar la inclinación al plantar el pie. La primera pose herida ya parte de ese apoyo.
   strength=effort*(.24 if game.mfu_brake_sprint else .54)*(1.-smoothstep(start_phase,.94,phase))
  var waist:=Vector2(192,225)
  bend=mount(Transform2D.IDENTITY,waist,waist+Vector2(-6,13-10*inhale)*strength,(.39-.15*inhale)*strength)
  hair_mount=mount(piece_transform,head,bend*(head+lean)-pivot,bend.get_rotation(),Vector2.ONE*MfuProportions.HEAD_SCALE)
 if projecting_hero and not echo and hair_index>0:
  var lag:float=0.
  if pose==MfuPose.BRAKE: lag=-.13*sin(phase*TAU)*sin(phase*PI)
  elif pose==MfuPose.JUMP: lag=.095*sin(phase*TAU)*sin(phase*PI)
  if lag!=0.: hair_mount=hair_mount*Transform2D(0.,head)*Transform2D(lag,-head.rotated(lag))
 if projecting_hero and not echo and (atmosphere.mode==Air.RAIN or atmosphere.mode==Air.SNOW):
  var anchors:Array=mfu_hair.HEAD[pose]
  var skull:Vector3=anchors[index%anchors.size()]
  rain_crown=hair_mount*Vector2(skull.x,skull.y)-Vector2.DOWN*height*.056
  rain_contact.figure(pose,index,cell,piece_transform*Transform2D(0.,-pivot),bend,lean,Vector2(skull.x,skull.y),hair_index>0,rest_motion if resting else null)
 # Etiquetar la celda para aplicar las mismas proporciones a todas sus capas.
 var tag:=Vector2(40+2*pose+(22 if world_actors else 0),2*index)
 if pose==MfuPose.WOUNDED: tag.x=136.
 if pose==MfuPose.BACKSTEP: tag.x=138.
 if pose==MfuPose.WOUNDED_BACKSTEP: tag.x=140.
 if pose==MfuPose.DROP: tag.x=142.
 var dye: Color = Color.WHITE
 if hair_index>0:
  dye=Color(CreatorPortrait.hair_color(Game.HAIR,data.look[5]),tint.a)
  if dialogue_portrait: dye=Color(CreatorPortrait.hair_color(Game.HAIR,data.look[5]))*tint
  if pose in [MfuPose.FRONT,MfuPose.ROLL] or (pose==MfuPose.TURN and index>=7 and index<=15):
   canvas.draw_set_transform_matrix(hair_mount)
   mfu_hair.draw(canvas,hair_index,dye,pose,index,world_actors,true)
   canvas.draw_set_transform_matrix(piece_transform)
 if reach>0.:
  var uv:=Transform2D(0.,Vector2.ONE/sheet.get_size(),0.,tag)
  var arm:=Transform2D(-1.25*reach-.09,Vector2(213,123)-pivot)*Transform2D(0.,Vector2(-184,-116))
  canvas.draw_colored_polygon(arm*soul_arm_outline,tint,uv*soul_arm_outline,sheet)
  canvas.draw_colored_polygon(Transform2D(0.,-pivot)*soul_body_outline,tint,uv*soul_body_outline,sheet)
  soul_heart=body*arm*Vector2(194,258)
 elif pose==MfuPose.FRONT and (creator_view or dialogue_portrait):
  # Reservar las siguientes 24 celdas para el retrato con los mismos anclajes.
  var uv_origin:=tag+Vector2(0,96 if dialogue_portrait else 48)
  var quad:=PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN])
  canvas.draw_colored_polygon(Transform2D(0.,cell,0.,-pivot)*quad,tint,Transform2D(0.,uv_origin)*quad,MFU_FULL_BODY)
 elif backstep:
  backstep_motion.draw(canvas,MFU_SHEETS[MfuPose.WOUNDED_BACKSTEP],sheet,src,tag,tint)
 elif resting:
  rest_motion.draw(canvas,sheet,src,tag,PackedColorArray([tint]))
 elif bend!=Transform2D.IDENTITY and cell==Vector2(384,512):
  mfu_arms.draw(canvas,sheet,pose==MfuPose.SPRINT,index,src,pivot,tint,tag,lean,bend,idle or pose==MfuPose.BRAKE)
 elif creator_view and pose==MfuPose.IDLE and MFU_PROFILE and (height>SIZE[0]*game.unit*data.look[13]/175.+.1 or (not game.bare_preview and data.look[Game.CLOTHING]<4)):
  var quad:=PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN])
  var dst:=Transform2D(0.,Vector2(150,512),0.,Vector2(130,0)-pivot)
  canvas.draw_colored_polygon(dst*quad,tint,Transform2D(0.,tag+Vector2(0,128))*quad,MFU_LINEAGE_PROFILE if data.look[30] else MFU_PROFILE)
 else:
  var corners:=PackedVector2Array([Vector2.ZERO,Vector2(cell.x,0),cell,Vector2(0,cell.y)])
  var uv:=Transform2D(0.0,Vector2.ONE/sheet.get_size(),0.0,tag+src.position/sheet.get_size())
  canvas.draw_colored_polygon(Transform2D(0.0,-pivot)*corners,tint,uv*corners,sheet)
 if hair_index>0:
  canvas.draw_set_transform_matrix(hair_mount)
  mfu_hair.draw(canvas,hair_index,dye,pose,index,world_actors)
  if pose==MfuPose.ROLL:
   canvas.draw_set_transform_matrix(piece_transform.translated_local(-pivot))
   mfu_hair.draw_roll_front(canvas,sheet,src,index,tint,tag)
 mfu_traits(data,hair_mount,pose,index,tint)
 canvas.draw_set_transform(Vector2.ZERO)

# Muestras en coordenadas del mundo para que la estela siga el salto y la cámara.
var dash_echoes: Array[Vector4] = []
var dash_last_age: float = -1.0

const DASH_THREAD_POINTS: int = 20
var dash_thread: PackedVector2Array = PackedVector2Array()
var dash_colors: PackedColorArray = PackedColorArray()

func draw_dash_threads(at: Vector2, height: float, progress: float)->void:
 var first: Vector4 = dash_echoes[0]
 var start: Vector2 = pos(first.x,first.y)
 var strength: float = smoothstep(0.0,0.55*height,start.distance_to(at))*(1.0-smoothstep(0.78,1.36,progress))
 if strength<0.01: return
 if dash_thread.is_empty():
  dash_thread.resize(DASH_THREAD_POINTS)
  dash_colors.resize(DASH_THREAD_POINTS)
 var gather: float = smoothstep(0.55,1.36,progress)
 for strand: int in range(2):
  var direction: float = 1.0-2.0*strand
  for i: int in range(DASH_THREAD_POINTS):
   var t: float = float(i)/(DASH_THREAD_POINTS-1)
   var taper: float = sin(PI*t)
   var point: Vector2 = start.lerp(at,lerpf(gather,1.0,t))
   var curl: float = sin(t*TAU-progress*4.0+strand*0.8)
   point.y-=height*(0.43+(1.0-t)*(0.09+0.12*direction)+direction*0.085*taper*curl)
   dash_thread[i]=point
   dash_colors[i]=Color(0.72+0.26*t,0.86+0.12*t,1.0,strength*taper*taper*0.32)
  canvas.draw_polyline_colors(dash_thread,dash_colors,height*0.006,true)

func draw_soul_dash(at: Vector2, height: float, face: int, phase: float)->void:
 var age: float = Game.MFU_DASH_ANIMATION_SECONDS-game.remaining("mfu_dash_pose")
 if age<dash_last_age or dash_last_age<0.0:
  dash_echoes.clear()
 dash_last_age=age
 var progress: float = age/Game.MFU_DASH_SECONDS
 # Tres ecos espaciados dentro del impulso, incluso con refresco variable.
 if progress<0.72 and dash_echoes.size()<3 and progress>=dash_echoes.size()*0.24:
  dash_echoes.append(Vector4(game.x,game.y,age,phase))
 if not dash_echoes.is_empty():
  draw_dash_threads(at,height,progress)
 var tint: Color = lighting(at)
 for sample: Vector4 in dash_echoes:
  var life: float = (age-sample.z)/(Game.MFU_DASH_ANIMATION_SECONDS-Game.MFU_DASH_SECONDS*0.72)
  if life<=0.0 or life>=1.0: continue
  var foot: Vector2 = pos(sample.x,sample.y)
  var fade: float = (1.0-smoothstep(0.0,1.0,life))*smoothstep(0.0,height*0.22,foot.distance_to(at))
  if fade<0.01: continue
  var drift: float = height*life*life
  foot.y-=drift*0.08
  draw_mfu(foot,height,face,Color(tint,0.38*fade),MfuPose.DASH,sample.w,true)
  for i: int in range(5):
   var seed_angle: float = i*2.4+sample.z*46.0
   var mote: Vector2 = foot+Vector2(face*(0.14*sin(seed_angle)-life*0.13),-0.09-i*0.13)*height
   mote.y-=drift*(0.17+0.12*cos(seed_angle))
   shine(mote,height*0.049,Color(0.70,0.85,1.0,fade*0.47))
   canvas.draw_circle(mote,height*0.006,Color(1.0,0.98,0.91,fade),true,-1.0,true)
 var veil: float = smoothstep(0.0,0.24,progress)*(1.0-smoothstep(0.65,1.02,progress))
 var pulse: float = smoothstep(0.68,0.94,progress)*(1.0-smoothstep(0.94,1.30,progress))
 shine(at+Vector2(face*0.12,-0.43)*height,height*(0.18+0.16*pulse),Color(1.0,0.98,0.91,pulse*0.30))
 shine(at+Vector2(face*0.12,-0.43)*height,height*0.55,Color(0.67,0.83,1.0,veil*0.24))
 # Tinta reserva la mitad superior del alfa para el cuerpo y la inferior para ecos.
 draw_mfu(at,height,face,Color(tint,1.0-0.48*veil),MfuPose.DASH,phase)

func camp_sit_frame()->float:
 # La misma curva al cancelar el descenso conserva la pose visible.
 return 15.*lerpf(sit_weight,smoothstep(0.,1.,sit_weight),.45)

const MFU_TURN_FRAMES:Array[int]=[2,4,6,8,11,14,16,19,22]

const WOUNDED_ENTRY:float=1./6.
const WOUNDED_CONTACT:float=2./30.

static func wounded_recovery(g:Game,sitting:float)->float:
 # Enlazar en el apoyo, antes de las poses erguidas del final.
 if g.moving!=0 or g.seated or not g.grounded: return 0.
 if g.remaining("drop_recovery")>0.:
  return maxf(0.,Game.DROP_RECOVERY*6./21.-g.remaining("drop_recovery"))
 if sitting>0. or g.remaining("stand")>0.:
  return maxf(0.,Game.MFU_STAND_SECONDS*4./16.-maxf(sitting*Game.MFU_STAND_SECONDS,g.remaining("stand")))
 return 0.

static func advance_wounded(g:Game,seconds:float,dt:float,sitting:float=0.)->float:
 if not g.mfu_wounded(): return 0.
 if not g.world_running(): return seconds
 if sitting>0. or g.remaining("stand")>0. or g.remaining("drop_recovery")>0.:
  return wounded_recovery(g,sitting)
 if g.seated or g.rest_time>=Game.MFU_REST_DELAY: return 0.
 if not g.grounded or g.jump_pending: return seconds
 if g.remaining("platform_drop")>0.: return 0.
 if g.guarding or g.charge_held or g.parrying() or g.soul_reach()>0. or g.statue_flight()!=null: return 0.
 if g.remaining("attack")+g.remaining("draw")+g.remaining("heal")+g.remaining("flinch")>0.: return 0.
 if g.remaining("dash")+g.remaining("mfu_turn")>0. or (g.moving!=0 and g.remaining("mfu_dash_pose")>0.): return 0.
 if g.moving==0 and g.remaining("land")>0.:
  # La flexión del aterrizaje sustituye la primera parte de la entrada al jadeo.
  return maxf(0.,Game.MFU_LAND_SECONDS-g.remaining("land")-WOUNDED_CONTACT)+1./60.
 if g.stride_visible():
  # El retroceso herido ya lleva la mano en el costado.
  return WOUNDED_ENTRY if not g.focus_enemy.is_empty() and g.moving*g.side<0 else 0.
 if g.moving==0 and g.remaining("mfu_roll_rise")>0.:
  # Las dos primeras poses de recuperación recogen el pie antes de sujetar el costado.
  return Game.MFU_ROLL_RISE_SECONDS-g.remaining("mfu_roll_rise")
 if g.moving!=0: return seconds
 return seconds+dt

static func wounded_phase(seconds:float)->float:
 # Partir de la flexión de la pose 8 y desacelerar hasta los 24 fps del jadeo.
 if seconds<WOUNDED_ENTRY: return (8.+seconds*(72.-144.*seconds))/64.
 return (16.+fposmod((seconds-WOUNDED_ENTRY)*24.,48.))/64.

static func wounded_jump_frame(g:Game,seconds:float,step:int)->int:
 # Desde el jadeo, soltar la cintura sin introducir la zancada del trote.
 if seconds<=0. or step>=2 or not g.mfu_wounded(): return -1
 return mini(floori(wounded_phase(seconds)*64.),13-3*step)

static func wounded_contact_frame(g:Game)->int:
 var contact:float=Game.MFU_LAND_SECONDS-g.remaining("land")
 if contact>=WOUNDED_CONTACT-.000001: return -1
 return 36+floori(2.*contact/WOUNDED_CONTACT+.000001)

func draw_beta_player(at: Vector2)->void:
 var g: Game = game
 var pose: MfuPose = MfuPose.IDLE
 var phase: float = 0.0
 if g.remaining("platform_drop")>0.:
  pose=MfuPose.DROP
  # El atlas ya incluye la caída. Elegir la pose por altura y anclar la suela a la física.
  if g.grounded:
   phase=clampf(1.-(g.remaining("platform_drop")-1.)/Game.DROP_PREP,0.,1.)*3./40.
  else:
   var sole:float=lerpf(DROP_SOLES[19],DROP_SOLES[0],g.y/Game.PLATFORM_HEIGHT)
   phase=(clampi(DROP_SOLES.bsearch(ceili(sole)),4,18)+.5)/40.
 elif g.mfu_wounded() and wounded_recovery(g,sit_weight)>0.:
  pose=MfuPose.WOUNDED
  phase=wounded_phase(wounded_time)
 elif g.remaining("drop_recovery")>0.:
  pose=MfuPose.DROP
  phase=1.-21./40.*g.remaining("drop_recovery")/Game.DROP_RECOVERY
 elif sit_weight>0. and not g.seated:
  pose=MfuPose.STAND if camp_rising else MfuPose.REST
  phase=(1.-sit_weight)*15./16. if camp_rising else camp_sit_frame()/64.
 elif g.remaining("stand")>0.0:
  var left:float=g.remaining("stand")/Game.MFU_STAND_SECONDS
  if g.reversing_rest:
   pose=MfuPose.REST
   phase=left*15./64.
  else:
   pose=MfuPose.STAND
   phase=(1.-left)*15./16.
 elif g.remaining("mfu_dash_pose")>0.0 and (g.remaining("dash")>0. or g.moving!=0 or not g.mfu_wounded()):
  pose=MfuPose.DASH
  # Entrar rápido en la extensión y dar más tiempo al regreso al trote.
  var t:float=1.0-g.remaining("mfu_dash_pose")/Game.MFU_DASH_ANIMATION_SECONDS
  phase=t+0.20*t*(1.0-t)
 elif g.remaining("dash")>0.0:
  pose=MfuPose.ROLL
  # Dar más tiempo a los fotogramas de mayor rotación en el apoyo de espalda.
  var t:float=g.roll_progress()
  phase=t+0.035*sin(TAU*t)
  # Reservar las cuatro últimas poses para recuperar el apoyo.
  phase-=smoothstep(0.66,1.0,t)*4.0/48.0
  if g.mfu_wounded():
   # Empezar con las rodillas flexionadas y conservar el giro completo.
   phase+=(3./48.)*(1.-smoothstep(0.,.20,t))
 elif g.jump_pending and g.grounded:
  pose=MfuPose.JUMP
  var progress: float = 1.0-g.remaining("mfu_crouch")/Game.MFU_CROUCH_SECONDS
  var step:int=clampi(ceili(progress*Game.MFU_CROUCH_FRAMES)-1,0,Game.MFU_CROUCH_FRAMES-1)
  var release:int=wounded_jump_frame(g,wounded_time,step)
  if release>=0:
   pose=MfuPose.WOUNDED
   phase=release/64.
  else:
   phase=step/40.0
 elif g.grounded and not g.mfu_wounded() and g.remaining("land")>Game.MFU_LAND_SECONDS-2./60.:
  pose=MfuPose.JUMP
  phase=lerpf(36.5,38.5,(Game.MFU_LAND_SECONDS-g.remaining("land"))*30.)/40.
 elif g.grounded and g.remaining("land")>0. and g.moving==0:
  if g.mfu_wounded():
   var contact:int=wounded_contact_frame(g)
   if contact>=0:
    pose=MfuPose.JUMP
    phase=(contact+.5)/40.
   else:
    pose=MfuPose.WOUNDED
    phase=wounded_phase(wounded_time)
 elif not g.grounded:
  pose=MfuPose.JUMP
  if g.vy>=0.0:
   phase=(19.5-15.5*g.vy/Game.MFU_JUMP_SPEED)/40.0
  else:
   var impact_speed:float=sqrt(g.vy*g.vy+2.0*Game.FALL_GRAVITY*g.y)
   phase=(19.5+15.5*absf(g.vy)/impact_speed)/40.0
  if g.vaulting():
   # Buscar el apoyo con la pierna, flexionar sobre el rival y salir impulsada.
   var elapsed:float=g.vault_elapsed()
   if elapsed<Game.VAULT_REACH_SECONDS: phase=(32.5+2.5*elapsed/Game.VAULT_REACH_SECONDS)/40.0
   else:
    var hold:float=clampf((elapsed-Game.VAULT_REACH_SECONDS)/Game.VAULT_HOLD_SECONDS,0.0,0.999)
    phase=(VAULT_POSES[int(hold*VAULT_POSES.size())]+0.1)/40.0
   var offset:Vector2=vault_point-at
   vault_offset=Vector2(clampf(offset.x,-.50*u,.50*u),clampf(offset.y,-.50*u,.85*u))/u
  if not g.grounded: at+=vault_offset*u*vault_weight
 elif g.seated or g.rest_time>=Game.MFU_REST_DELAY:
  pose=MfuPose.REST
  var frame:float=(g.rest_time-Game.MFU_REST_DELAY)*24.0
  if g.seated:
   frame=camp_sit_frame()+maxf(0.,camp_time-MFU_SIT_SECONDS)*24.
  phase=(frame if frame<16.0 else 16.0+fposmod(frame-16.0,48.0))/64.0
 elif g.remaining("mfu_turn")>0.0:
  pose=MfuPose.TURN
  var t:float=1.-g.remaining("mfu_turn")/Game.MFU_TURN_SECONDS
  var step:int=clampi(floori(t*MFU_TURN_FRAMES.size()+.00001),0,MFU_TURN_FRAMES.size()-1)
  phase=(MFU_TURN_FRAMES[step]+.5)/24.
 elif g.remaining("mfu_brake")>0.000001 and not g.mfu_wounded():
  pose=MfuPose.BRAKE
  var duration:float=Game.MFU_SPRINT_BRAKE_SECONDS if g.mfu_brake_sprint else Game.MFU_TROT_BRAKE_SECONDS
  var t:float=clampf(1.0-g.remaining("mfu_brake")/duration,0.0,1.0)
  var start:float=0.0 if g.mfu_brake_sprint else 2.0/Game.MFU_BRAKE_FRAMES
  # Dar tiempo al apoyo y acortar las poses casi idénticas del final.
  phase=lerpf(start,1.0,t-0.18*t*(1.0-t))+0.000001
 elif g.stride_visible() or (g.moving!=0 and g.remaining("mfu_turn_repeat")>0.):
  if not g.focus_enemy.is_empty() and g.moving*g.side<0:
   pose=MfuPose.WOUNDED_BACKSTEP if g.mfu_wounded() else MfuPose.BACKSTEP
   # Al alejarse del objetivo la distancia de zancada es negativa.
   phase=fposmod(-g.stride,1.)
  else:
   pose=MfuPose.SPRINT if g.run_blend>=0.5 else MfuPose.TROT
   phase=g.stride
 elif g.remaining("mfu_roll_rise")>0.0:
  pose=MfuPose.ROLL
  var rise:float=1.0-g.remaining("mfu_roll_rise")/Game.MFU_ROLL_RISE_SECONDS
  # Con dirección pulsada, enlazar el pie de apoyo con la primera zancada.
  phase=lerpf(44.0,45.9 if g.moving!=0 else 47.9,rise)/48.0
  if g.mfu_wounded() and g.moving==0 and rise>=.5:
   pose=MfuPose.WOUNDED
   phase=wounded_phase(wounded_time)
 elif g.mfu_wounded() and g.soul_reach()==0. and not g.seated:
  pose=MfuPose.WOUNDED
  phase=wounded_phase(wounded_time)
 var face:int=-g.side if pose==MfuPose.TURN else g.side
 var height: float = SIZE[0]*u*g.profile.look[13]/175.0
 if g.combat_arm()==OriginWeapon.KATANA and g.axe_out:
  if pose in [MfuPose.TROT,MfuPose.SPRINT]:
   var run:Texture2D=KatanaSheets.GAIT[2 if pose==MfuPose.SPRINT else 1][KatanaSheets.Action.BASE]
   KatanaSheets.draw(self,at,run,KatanaSheets.sample(run,fposmod(phase,1.)))
   return
  if pose==MfuPose.BRAKE:
   var brake:Texture2D=KatanaSheets.GAIT[2 if g.mfu_brake_sprint else 1][KatanaSheets.Action.BRAKE]
   KatanaSheets.draw(self,at,brake,KatanaSheets.sample(brake,phase))
   return
  if pose in [MfuPose.IDLE,MfuPose.WOUNDED] and g.soul_reach()==0.:
   if g.remaining("katana_return")>0. and g.moving==0 and g.grounded:
    KatanaSheets.draw_parry(self,at)
    return
   if g.free_distance(g.side)<.95:
    KatanaSheets.draw(self,at,KatanaSheets.GAIT[0][KatanaSheets.Action.PARRY],4)
   else:
    KatanaSheets.draw(self,at,KatanaSheets.LIGHT_SLASH,0)
   return
 if pose==MfuPose.DASH:
  draw_soul_dash(at,height,face,phase)
 else:
  dash_last_age=-1.0
  draw_mfu(at,height,face,lighting(at),pose,phase)

func eva_player(p:Vector2,face:int,tint:Color,frame:int)->void:
 var step:=-1
 var tilt:=0.0
 var action:=0
 var phase:=game.phase()
 if game.remaining("flinch")>0:
  action=3
  tilt=-0.10
 elif phase<1:
  var hit:=Duel.impact(game.strong)
  if phase<hit-0.045:
   action=4
   tilt=-0.065*smoothstep(0,hit,phase)
  elif phase<0.68:
   action=5
   tilt=0.055*sin(PI*smoothstep(hit-0.045,0.68,phase))
  else:
   action=3
 elif game.remaining("riposte")>0:
  action=5
 elif game.guarding or game.remaining("guard_raise")>0:
  action=3
 elif not game.grounded or game.remaining("land")>0.0:
  action=2
 elif frame==28 and game.gait>0:
  var frames: int = 48 if game.run_blend>=0.5 else 24
  step=int(game.stride*frames)%frames
 eva_pose(p,SIZE[1]*u,face,tint,step,tilt*face,action)

func front_pose(id:int,at:Vector2,time:float)->void:
 if id==Game.CAYN_SLOT or id==Game.EVA_SLOT:
  var cayn:bool=id==Game.CAYN_SLOT
  var sheet:Texture2D=CAYN_REFUGE if cayn else EVA_REFUGE
  var pose:Rect2=CAYN_REFUGE_BOUNDS if cayn else EVA_REFUGE_BOUNDS
  var facing:int=game.resident_facing.get(id,0)
  if facing!=0:
   pose=CAYN_TALK_BOUNDS if cayn else EVA_TALK_BOUNDS
   if facing<0:
    pose.position.x=pose.end.x
    pose.size.x=-pose.size.x
  var height:float=SIZE[id]*u*(1.+.005*sin(time*2.1))
  var extent:Vector2=pose.size.abs()*(height/pose.size.y)
  var dst:=Rect2(at-extent*Vector2(.5,1.),extent)
  if world_actors: project_piece(sheet,dst,pose,Transform2D.IDENTITY)
  actor_region(sheet,dst,pose,lighting(at))
  return
 var src:Rect2=PORTRAITS[id]
 var h:float=(2.65 if id==5 else SIZE[id])*u*(1+0.005*sin(time*2.1))
 var w:=h*src.size.x/src.size.y
 if world_actors: project_piece(cast_art,Rect2(at.x-w*(0.58 if id==0 else 0.5),at.y-h,w,h),src,Transform2D.IDENTITY)
 actor_region(cast_art,Rect2(at.x-w*(0.58 if id==0 else 0.5),at.y-h,w,h),src,lighting(at))

# The rig is driven by distance travelled and vertical velocity. All pins use
# local pixel coordinates in art/limbs.png, facing right, with +Y down.
const LIMBS:=13
const HIP:=[Vector2(95,109),Vector2(130,108),Vector2(109,114),Vector2(119,132),Vector2(117,111)]
const KNEE:=[Vector2(142,141),Vector2(181,129),Vector2(151,142),Vector2(160,161)]
const ANKLE:=[Vector2(152,198),Vector2(200,191),Vector2(164,203),Vector2(177,217)]
const SOLE:=[19.0,18.0,13.0,17.0]
const SHOULDER:=[Vector2(98,46),Vector2(151,47),Vector2(124,52),Vector2(140,67)]
const FAR_ARM:=[Vector2(143,74),Vector2(172,77),Vector2(141,77),Vector2(157,104)]
const PIXELS:=[247.0,248.0,241.0,253.0,233.0]
# Cayn: ankle travel, lift and boot pitch over two six-beat steps.
# Contact, compression, drive, toe-off, extension and heel recovery.
const WALK_PATH:=[
 Vector3(0.775,0,-0.10),Vector3(0.517,0,0),Vector3(0.258,0,0),
 Vector3(0,0,0),Vector3(-0.258,0,0),Vector3(-0.517,0,0.04),
 Vector3(-0.775,0.035,0.17),Vector3(-0.90,0.105,0.37),Vector3(-0.62,0.15,0.44),
 Vector3(-0.08,0.105,0.22),Vector3(0.48,0.065,0.01),Vector3(0.79,0.04,-0.13)]
const CAYN_RUN:=[
 Vector3(0.35,0,-0.09), Vector3(0.092,0,0), Vector3(-0.167,0,0.06),
 Vector3(-0.425,0.094,0.43), Vector3(-0.68,0.265,0.95), Vector3(-0.781,0.431,1.26),
 Vector3(-0.616,0.608,1.37), Vector3(-0.37,0.61,1.24), Vector3(-0.111,0.53,1.03),
 Vector3(0.156,0.451,0.68), Vector3(0.45,0.325,0.18), Vector3(0.536,0.159,-0.09)]
const FOOT_PATH:=[
 Vector3(0.32,0,0), Vector3(0.01,0,0), Vector3(-0.30,0,0.02),
 Vector3(-0.61,0.135,0.54), Vector3(-0.825,0.32,1.05),
 Vector3(-0.72,0.475,1.26), Vector3(-0.36,0.43,1.14),
 Vector3(0.048,0.315,0.77), Vector3(0.437,0.195,0.29), Vector3(0.565,0.09,-0.05)]
# Commands are shared by the renderer and the slow-motion inspector.
func pin(parts:Array,index:int,at:Vector2,pivot:Vector2,angle:float=0,shade:float=1,sx:float=1,sy:float=1)->void:
 parts.append([index,at.x,at.y,pivot.x,pivot.y,angle,shade,sx,sy])

# Sole outline relative to Cayn's ankle, in rig coordinates. As the boot
# rolls, use the lowest point of the rotated outline for ground contact.
const BOOT_PROFILE:=[Vector2(-81,146),Vector2(-35,151),Vector2(39,159),Vector2(82,159),Vector2(132,154),Vector2(169,146)]

# ViajeAnime sole relative to the ankle pivot in the 255 x 229 foot region.
const TRAVEL_SOLE:=[Vector2(-63,155),Vector2(-52,157),Vector2(63,161),Vector2(95,161),Vector2(133,155),Vector2(144,152),Vector2(160,144),Vector2(164,141)]

func boot_depth(angle:float,profile:Array=BOOT_PROFILE)->float:
 var depth:=0.0
 var vertical:=Vector2(sin(angle),cos(angle))
 for point:Vector2 in profile:
  depth=maxf(depth,point.dot(vertical))
 return depth

func leg(parts:Array,id:int,root:Vector2,phase:float,drive:float,air:float,arc:float,near:bool)->void:
 var hip:Vector2=HIP[id]
 var knee:Vector2=KNEE[id]
 var ankle:Vector2=ANKLE[id]
 var a:=hip.distance_to(knee)
 var b:=knee.distance_to(ankle)
 var length:=a+b
 var sprint:bool=game.run_blend>=0.5 or air>0
 var path:Array=(CAYN_RUN if id==0 else FOOT_PATH) if sprint else WALK_PATH
 var count:=path.size()
 var p:=fposmod(phase+(0.0 if near else 0.5),1.0)*count
 var i:=int(p)
 var step:Vector3=path[i].cubic_interpolate(path[(i+1)%count],path[(i+count-1)%count],path[(i+2)%count],p-i)
 var sole:float=SOLE[id]
 # Match foot speed to the scrolling surface during the support phase.
 var travel:float=game.stride_length()*PIXELS[id]/SIZE[id]
 step.x*=travel/(3.1*length)
 var target:=Vector2(0.22 if near else -0.22,0).lerp(Vector2(step.x,maxf(0,step.y)),drive)
 var angle:=step.z*drive
 if air>0:
  # Fold the lead leg first. The rear heel follows through past the apex.
  var high:=sin(arc*PI)
  var tuck:=smoothstep(0.045,0.37,arc)*(1-smoothstep(0.51,0.94,arc))
  var lead:=Vector2(0.28-0.20*tuck+0.12*sin(arc*TAU),0.59*tuck)
  var trail:=Vector2(-0.26-0.39*high,0.025+0.52*high-0.16*sin(arc*TAU))
  # A standing leap stays under the centre of mass. Open the stride in flight.
  lead.x*=0.71+0.29*drive
  trail.x*=0.58+0.42*drive
  trail.y+=0.065*high*(1-drive)
  var air_angle:=0.69*tuck if near else 0.08+1.04*high
  var airborne:=lead if near else trail
  if drive>0.0:
   # Prepare the foot for the next contact before the torso recovers.
   var prepare:=drive*smoothstep(0.62,0.985,arc)
   var landing:Vector3=path[0 if near else (count >> 1)]
   airborne=airborne.lerp(Vector2(landing.x*travel/(3.1*length),landing.y),prepare)
   air_angle=lerpf(air_angle,landing.z,prepare)
  var weight:=air
  if game.grounded:
   var recovery:=1-game.remaining("land")/0.18
   weight*=1-smoothstep(0,0.1,recovery)*drive
   if near or drive==0: airborne.y*=1-smoothstep(0,0.23,recovery)
  target=target.lerp(airborne,weight)
  angle=lerpf(angle,air_angle,weight)
 var lift:=maxf(length*target.y,sin(angle)*float([31,29,25,28][id]))
 var foot:=Vector2(length*target.x,-sole-lift)
 if id==0 and drive>0:
  var support:=smoothstep(11.0,12.0,p) if p>7 else 1.0-smoothstep(2.1 if sprint else 5.0,3.8 if sprint else 7.0,p)
  var lock:=support*drive*(1-air)
  var local_phase:float=(p-count if p>7 else p)/count
  # The ankle travels forward a little as the runner pivots over the toe.
  var roll:=angle*159.0*247.0/1790.0
  var planted:=Vector2(travel*((0.113 if sprint else 0.25)-local_phase)+roll,-boot_depth(angle)*247.0/1790.0)
  foot=foot.lerp(planted,lock)
 if sit_weight>0.:
  foot.x=lerpf(foot.x,length*(.59 if near else .8),sit_weight)
 if id!=0 and game.hero==id and world_actors:
  var tuck:float=roll_tuck(game.roll_progress())
  foot=foot.lerp(root+Vector2(12 if near else 26,41),tuck)
  angle=lerpf(angle,.52,tuck)
 var reach:=clampf(foot.distance_to(root),absf(b-a)+0.01,length-0.18)
 var axis:=(foot-root).normalized()
 var along:=(a*a+reach*reach-b*b)/(2*reach)
 var joint:=root+axis*along+Vector2(axis.y,-axis.x)*sqrt(maxf(0,a*a-along*along))
 foot=root+axis*reach
 var shade:=1.0 if near else 0.73
 pin(parts,5,foot,ankle,angle,shade)
 pin(parts,4,joint,knee,(ankle-knee).angle_to(foot-joint),shade)
 pin(parts,3,root,hip,(knee-hip).angle_to(joint-root),shade)

func locomotion(id:int)->Array:
 var g:=game
 var parts:Array=[]
 var t:=g.stride*TAU
 var arc:=0.5*clampf(g.air_time/(9.9/23.0),0,1) if g.vy>=0 else 0.5+0.5*clampf(-g.vy/11.1,0,1)
 var land:=clampf(1-g.remaining("land")/0.18,0,1)
 var air:=0.0 if g.grounded else smoothstep(0,0.135,g.air_time)
 if land<1 and g.grounded:
  air=1-smoothstep(0,0.98,land)
  arc=g.contact_arc
 var load:=sin(PI*pow(land,0.72)) if g.grounded else 0.0
 var drive:=smoothstep(0,1,g.gait)
 var activity:=maxf(drive,air)
 var rolling:bool=id!=0 and g.hero==id and world_actors and g.remaining("dash")>0.
 var tuck:float=roll_tuck(g.roll_progress()) if rolling else 0.
 var transfer:=maxf(sit_weight,smoothstep(0.035,0.235,activity))
 var shift:=breathing(id,clock+0.75)+Vector2(5,-1)*smoothstep(0,0.3,activity)
 parts.append([-1,PIXELS[id],1.0 if rolling else transfer,shift.x,shift.y])
 # The painted torso already leans forward. Unwind it around the pelvis.
 # Both stance and flight use the same scale, including during acceleration.
 var wave:=drive*(1-air)
 var rest:=1-activity
 # Opposing shoulder leads the foot. The forearm follows the elbow.
 var swing:=wave*(0.5-0.5*cos(t+0.78))
 var follow:=wave*(0.5-0.5*cos(t+0.45))
 var upright:float=[-0.58,-0.59,-0.54,-0.54,-0.57][id]
 var pitch:=upright+wave*(lerpf(0.065,0.207,g.run_blend)+0.012*sin(2*t-1.6))
 pitch+=0.08*load+air*(0.09+0.105*drive-0.10*sin(TAU*arc))
 var standing:float=[124,132,121,125,111][id]
 var support:float=[123,128,115,115,111][id]
 # Lowest just after contact. Rise through toe-off and peak during flight.
 var bob:=wave*lerpf(2.15,3.1,g.run_blend)*cos(2*t-0.65-0.67*g.run_blend)
 var root:=Vector2(-3+wave*(3.0+1.3*sin(2*t)),-lerpf(standing,support,wave)+bob)
 root.y+=load*(12-8*drive)-air*3.2*sin(PI*arc)
 root.x-=rest*float([4,3,4,6,6][id])
 root.y=lerpf(root.y,-26.,sit_weight)
 pitch+=.15*sit_weight
 root=root.lerp(Vector2(-.15,-.29)*PIXELS[id],tuck)
 pitch=lerpf(pitch,1.08,tuck)
 var hip:Vector2=HIP[id]
 var tail:=breeze()*0.06+wave*(0.115+sin(t*2-1.4)*0.048)+air*((arc-0.43)*0.49-0.28*(1-drive))
 if id==4:
  var wing:=Vector2(118,63)
  var at:=root+(wing-hip).rotated(pitch)
  pin(parts,7,at+Vector2(6,1),wing,(0.15+0.105*sin(t*2-1.1))*wave-0.49*rest+air*(0.26*cos(arc*PI)+0.23*sin(PI*arc)-0.10))
  # Anchor the hem independently of the shoulders.
  pin(parts,6,Vector2(0,-air*8),Vector2(117,208),-air*0.24*sin(arc*PI),1,0.61+0.37*activity+0.12*wave*sin(t*2-0.8),(-root.y-air*8)/97)
  pin(parts,0,root,hip,pitch)
  return parts
 if id==0: pin(parts,9,root,hip,pitch)
 var near:Vector2=SHOULDER[id]
 var far:Vector2=FAR_ARM[id]
 # The shoulder follows the opposing foot. The wrist follows the elbow
 # with less angular travel and a small phase lag.
 var cycle:=cos(t+0.78)
 var reach:float=[0.0,1.25,1.7,1.1][id]*swing
 var rear:=pitch+reach+wave*0.04+air*(0.36-0.56*sin(TAU*arc))+rest*1.75
 if id==0:
  rear=rest*1.17+wave*(0.67-0.225*cycle)+air*(0.63-0.16*sin(TAU*arc))
 pin(parts,1,root+(far-hip).rotated(pitch),far,rear)
 leg(parts,id,root,g.stride,drive,air,arc,false)
 if id==2 or id==3:
  var hair:=Vector2(139,35) if id==2 else Vector2(151,51)
  pin(parts,7,root+(hair-hip).rotated(pitch),hair,tail-0.97*rest)
 leg(parts,id,root,g.stride,drive,air,arc,true)
 if id!=0:
  var drape:float=[0,0.185,0.11,0.15][id]*wave*cos(t+0.5)
  pin(parts,6,root,hip,tail-float([0,0.28,0.68,0.61][id])*rest+drape+0.17*air*sin(arc*PI),1,1+0.06*rest,1+float([0,0.28,0.09,0.24][id])*rest)
 pin(parts,0,root,hip,pitch)
 var neck:Vector2=[Vector2(145,39),Vector2(173,43),Vector2(143,43),Vector2(151,53)][id]
 pin(parts,8,root+(neck-hip).rotated(pitch),neck,pitch*0.45+0.009*wave*sin(t*2-2.4)-0.055*air*sin(arc*TAU))
 var arm:float=pitch+activity*float([0.33,0.31,0.31,0.02][id])-[2.08,0.29,1.46,0.12][id]*swing+air*float([-0.56,0.07,-0.17,0][id])
 arm+=wave*float([0.24,0.105,0.09,0.0][id])
 arm+=rest*float([0.11,0.21,-0.32,0.04][id])+air*sin(arc*TAU)*float([0.62,0.16,0.54,0.06][id])
 # Shoulder protraction carries the forward fist past the chest.
 var socket:=root+(near-hip).rotated(pitch)
 if id==0:
  arm=rest*(pitch+0.11)+wave*(-0.61+0.235*cycle)+air*(-0.66+0.18*sin(arc*TAU))
  socket+=Vector2(1.7-1.6*cycle,0.55*sin(t+0.78))*wave
 else:
  socket+=Vector2(float([0,2,7,1][id])*swing,-2.0*swing)
 arm=lerpf(arm,.5,tuck)
 pin(parts,2,socket,near,arm)
 if id==0:
  var elbow:=Vector2(77,67)
  var forearm:=rest*(pitch+0.29)+wave*(-1.16+0.155*cos(t+0.44))+air*(-1.13+0.14*sin(arc*TAU))
  pin(parts,7,socket+(elbow-near).rotated(arm),elbow,forearm)
 elif id==2:
  var elbow:=Vector2(79,62)
  var flex:=0.22*activity+0.26*wave+0.84*follow+0.36*air
  pin(parts,9,socket+(elbow-near).rotated(arm),elbow,arm-flex)
 return parts

func breathing(id:int,time:float)->Vector2:
 if id==0:
  var cycle:=fposmod(time,REST_PERIOD[0])/REST_PERIOD[0]
  var lift:=smoothstep(0,0.39,cycle)-smoothstep(0.39,0.97,cycle)
  return Vector2(0.17*sin(TAU*cycle-0.8)+0.025*sin(PI*time/REST_PERIOD[0]),1.45*(lift-0.48))
 var phase:float=time*TAU/REST_PERIOD[id]
 var lift:float=sin(phase)+0.16*sin(phase*2-0.9)
 return Vector2(1.25*sin(phase-0.85)+0.24*sin(phase*0.5),lift*float([2.35,1.85,2.1,2.05,2.6][id]))

func stand(id:int,p:Vector2,face:int,tint:Color,breath:Vector2)->void:
 if id==1:
  eva_pose(p,SIZE[id]*u,face,tint)
  return
 if id==0:
  cayn_pose(p,SIZE[0]*u,face,breath,tint)
  return
 var data:Array=CELS[id][0]
 var size:=Vector2(data[2],data[3])
 var tex:=art[BODY_BASE+id]
 var s:float=SIZE[id]*u/size.y
 var start:=Vector2(data[0],data[1])
 var region:=Rect2(start,size)
 var kit:=tailored(id,0,region,BODY_BASE+id)
 if kit:
  tex=kit
  start=Vector2.ZERO
 if projecting_hero:
  project_piece(tex,Rect2(-data[4]*size.x,-size.y,size.x,size.y),Rect2(start,size),Transform2D(0.,Vector2(face*s,s),0.,p))
 canvas.draw_set_transform(p+Vector2.DOWN,0,Vector2(face*s,s))
 if worn(id,0) and id<2:
  blade(id,0,Vector2(-data[4]*size.x,-size.y)+breath*0.68,grip_axis(id,0,region),tint)
 if worn(id,0) and id>=2:
  gear_icon(id,0,worn(id,0),Rect2(20+breath.x,-size.y*0.91,46,size.y*0.88))
 # The shoulders lead the head. Nothing below the hips moves.
 var corners:=PackedVector2Array()
 var uv:=PackedVector2Array()
 for i:int in range(9):
  var y:=i/8.0
  var delta:=Vector2(breath.x*(1-0.65*y),-breath.y*(0.88+0.12*sin(PI*y*2)))*(1-smoothstep(0.2,0.64,y))
  for x:int in range(2):
   var local:=Vector2(x,y)*size
   corners.append(local-Vector2(data[4]*size.x,size.y)+delta)
   uv.append((start+local)/tex.get_size()+(Vector2(2,0) if world_actors else Vector2.ZERO))
  if i>0:
   var j:=i*2
   canvas.draw_colored_polygon(PackedVector2Array([corners[j-2],corners[j-1],corners[j+1],corners[j]]),tint,PackedVector2Array([uv[j-2],uv[j-1],uv[j+1],uv[j]]),tex)
 canvas.draw_set_transform(Vector2.ZERO)

func draw_rig(id:int,p:Vector2,face:int,tint:Color)->void:
 var parts:=locomotion(id)
 var meta:Array=parts.pop_front()
 var mix:float=meta[2]
 if mix<1:
  stand(id,p,face,Color(tint,tint.a*(1-mix*mix)),Vector2(meta[3],meta[4]))
 if mix<=0: return
 tint.a*=mix
 var s:float=SIZE[id]*u/meta[1]
 var base:=Transform2D(0,p+Vector2.DOWN)*Transform2D(0,Vector2(face*s,s),0,Vector2.ZERO)
 if id==game.hero and world_actors and game.remaining("dash")>0.:
  base=roll_mount(base,PIXELS[id],game.roll_progress())
 for part:Array in parts:
  var at:=Vector2(part[1],part[2])
  var tone:float=part[6]
  pose_transform(base*Transform2D(part[5],Vector2(part[7],part[8]),0,at))
  var index:int=part[0]
  if projecting_hero and index==0:
   soul_heart=base*(at+Vector2(22,-37).rotated(part[5]))
  var dst:=Rect2(-part[3],-part[4],256,256)
  var src:=Rect2(256*index,256*id,256,256)
  if worn(id,0)>0:
   if (id==0 and index==9) or (id==1 and index==2):
    blade(id,28,dst.position,grip_axis(id,28,src),tint)
    if id==0: continue
   if id>=2 and index==0: gear_icon(id,0,worn(id,0),Rect2(-53,-97,36,172))
  var kit:=tailored(id,28+index,src,LIMBS)
  actor_region(kit if kit else art[LIMBS],dst,Rect2(0,0,256,256) if kit else src,tint*Color(tone,tone,tone))
 draw_set_transform(Vector2.ZERO)

func character(id:int,frame:int,p:Vector2,face:int,tint:Color=Color.WHITE,lean:float=0.0,offset:float=0.75)->void:
 if id==1:
  eva_player(p,face,tint*lighting(p),frame)
  return
 tint*=lighting(p)
 if id==0:
  cayn_pose(p,SIZE[0]*u,face,breathing(0,clock+offset),tint,frame)
  return
 if frame==28:
  draw_rig(id,p,face,tint)
  return
 if frame==0:
  stand(id,p,face,tint,breathing(id,clock+offset))
  return
 var data:Array=CELS[id][frame]
 var region:=Rect2(data[0],data[1],data[2],data[3])
 var height_px:float=SIZE[id]*u*data[5]
 if projecting_hero: soul_heart=p-Vector2(0,height_px*.68)
 var width_px:float=height_px*region.size.x/region.size.y
 var sheet:=GUARD_ATLAS if frame>=24 else BODY_BASE+id
 var tex:=art[sheet]
 var kit:=tailored(id,frame,region,sheet)
 var s:=height_px/region.size.y
 pose_transform(Transform2D(lean*face,Vector2(face*s,s),0.,p+Vector2.DOWN))
 var origin:=Vector2(-region.size.x*data[4],-region.size.y)
 var weapon:=worn(id,0)
 if weapon and id<2:
  blade(id,frame,origin,grip_axis(id,frame,region),tint)
 if weapon and id>=2:
  gear_icon(id,0,weapon,Rect2(-41,-region.size.y*0.94,40,region.size.y*0.86))
 actor_region(kit if kit else tex,Rect2(origin,region.size),Rect2(Vector2.ZERO,region.size) if kit else region,tint)
 draw_set_transform(Vector2.ZERO)

func ladder_timber(a:Vector2,b:Vector2,width:float,tone:Color)->void:
 # Muestrear la madera entre las abrazaderas de la viga de la campana.
 var normal:Vector2=(b-a).normalized().orthogonal()*width*.5
 var uv:=PackedVector2Array([Vector2(256,47),Vector2(452,73),Vector2(452,121),Vector2(256,95)])
 for i:int in range(4): uv[i]/=CHAPEL.get_size()
 draw_line(a,b,Color("191619"),width+3.,true)
 draw_colored_polygon(PackedVector2Array([a+normal,b+normal,b-normal,a-normal]),tone,uv,CHAPEL)
 draw_line(a+normal,b+normal,Color("ae8c67")*tone,1.3,true)
 draw_line(a-normal,b-normal,Color("251e20"),2.,true)

func draw_refuge_ladder()->void:
 var base:Vector2=pos(Game.LADDER_X,0.0)
 var half:float=Game.PLATFORM_HALF_WIDTH*Game.REFUGE_UNIT
 if absf(base.x-800.)>800.+Game.PLATFORM_HALF_WIDTH*u+10.: return
 var top:float=-Game.PLATFORM_HEIGHT*Game.REFUGE_UNIT
 var tone:Color=daylight*lighting(base)
 if chapel.gallery:
  chapel.gallery.draw_ladder(self,base,2.*Game.PLATFORM_HALF_WIDTH*u,Game.PLATFORM_HEIGHT*u,tone)
  return
 draw_set_transform(base,0.,Vector2.ONE*u/Game.REFUGE_UNIT)
 var iron:=Color("3b3637")*tone
 var edge:=Color("a58b6a")*tone
 for sign_x:float in [-1.,1.]:
  var rail:float=sign_x*32.
  draw_texture_rect(glow,Rect2(rail-43.,-8.,86.,19.),false,Color("100e11ac"))
  ladder_timber(Vector2(rail,top+106.),Vector2(sign_x*(half-24.),top+10.),15.,tone*.84)
 ladder_timber(Vector2(-half,top+9.),Vector2(half,top+9.),19.,tone)
 draw_rect(Rect2(-half-2.,top-5.,half*2.+4.,6.),Color("79604b")*tone)
 draw_line(Vector2(-half-2.,top-5.),Vector2(half+2.,top-5.),edge,1.6,true)
 for i:int in range(-2,3):
  var band_x:float=i*half*.41
  draw_rect(Rect2(band_x-5.,top,10.,19.),iron)
  draw_line(Vector2(band_x-5.,top),Vector2(band_x-5.,top+18.),edge,1.)
  for h:float in [4.,14.]:
   draw_circle(Vector2(band_x,top+h),2.6,Color("19171a"))
   draw_circle(Vector2(band_x,top+h-.6),1.5,edge)
 for i:int in range(1,10):
  var row:float=top*i/10.
  ladder_timber(Vector2(-32.,row),Vector2(32.,row),8.,tone)
 for sign_x:float in [-1.,1.]:
  var rail:float=sign_x*32.
  ladder_timber(Vector2(rail,top+2.),Vector2(rail,0.),13.,tone)
  for row:float in [top+3.,-17.]:
   draw_rect(Rect2(rail-8.,row,16.,16.),iron)
   draw_line(Vector2(rail-8.,row),Vector2(rail+8.,row),edge,1.5)
   draw_circle(Vector2(rail,row+8.),3.,Color("161418"))
   draw_circle(Vector2(rail,row+7.),1.8,edge)
  for i:int in range(1,10):
   draw_circle(Vector2(rail,top*i/10.),2.,Color("241d1c"))
 draw_set_transform(Vector2.ZERO)

func camp_heat()->float:
 return smoothstep(0.,1.,camp_glow)

var active_camp_rect:Rect2

# El filo dorado sigue las pestañas de la talla, con las puntas afinadas.
var camp_lid:PackedVector2Array=PackedVector2Array([
 Vector2(-19,2),Vector2(-10,1),Vector2(-2,-1),Vector2(7,-4),Vector2(19,-10),
 Vector2(12,-3),Vector2(6,1),Vector2(-2,4),Vector2(-10,5)])
var camp_glint:PackedVector2Array=PackedVector2Array([
 Vector2(-12,3),Vector2(-3,1),Vector2(8,-2),Vector2(3,1),Vector2(-4,3.5)])

func draw_camp_eye(statue:Rect2,heat:float)->void:
 var opening:float=heat*smoothstep(.08,.94,sit_weight)
 if opening<.005: return
 var pulse:float=.91+.09*sin(clock*2.35)
 var strength:float=opening*pulse
 var scale_px:float=statue.size.x/1254.
 var eye:Vector2=statue.position+Vector2(628.,268.)*scale_px
 shine(eye,scale_px*69.,Color("edaa41",.35*strength))
 canvas.draw_set_transform(eye,-.29,Vector2.ONE*scale_px)
 canvas.draw_texture_rect(glow,Rect2(-38.,-15.,76.,30.),false,Color("ffb849",.68*strength))
 canvas.draw_set_transform(eye,0.,Vector2(sqrt(opening),opening)*scale_px)
 canvas.draw_colored_polygon(camp_lid,Color("efb94f",.92*strength))
 canvas.draw_colored_polygon(camp_glint,Color("ffebaa",.89*strength))
 canvas.draw_set_transform(Vector2.ZERO)

func draw_camp_shadow(relief:Texture2D,statue:Rect2,src:Rect2=Rect2(),base_ratio:float=.975)->void:
 var slope:float=shadow_shift/110.
 var depth:float=.18
 # El borde inferior del pedestal queda por encima del margen transparente.
 shadow_floor=statue.position.y+statue.size.y*base_ratio
 shadow_height=statue.size.y
 shadow_opacity=lerpf(.52,.32,dusk)
 floor_projection=Transform2D(Vector2.RIGHT,Vector2(-slope,-depth),Vector2(slope,1.+depth)*shadow_floor)
 project_piece(relief,statue,src if src.has_area() else Rect2(Vector2.ZERO,relief.get_size()),Transform2D.IDENTITY)

func draw_campfire(at:float=Game.CAMP_X,variant:int=0)->void:
 var hearth:Vector2=pos(at,0)
 var size_px:float=u*CAMP_SCALE
 var statue:=Rect2(hearth-Vector2(.5,.98)*size_px,Vector2.ONE*size_px)
 if statue.end.x<0. or statue.position.x>1600.: return
 draw_texture_rect(glow,Rect2(statue.position.x,hearth.y-.18*u,size_px,.36*u),false,Color("080613d9"))
 landscape.camp_statue(self,statue,variant,roundi(at*100.))
 var heat:float=camp_heat()
 if heat*u<1. or not is_equal_approx(at+WOOD_OFFSET,fire_x): return
 active_camp_rect=statue
 draw_camp_eye(statue,heat)
 var wood:Vector2=statue.position+CAMP_WOOD*size_px
 hearth.x=wood.x
 var flicker:float=.52+.19*sin(clock*7.7)+.13*sin(clock*14.)+.07*sin(clock*23.)
 var core:Vector2=wood-Vector2(0,u*.32*heat)
 shine(core,u*1.5,Color("ed8035",heat*(.23+.10*flicker)))
 draw_texture_rect(glow,Rect2(hearth-Vector2(1.25,.25)*u,Vector2(2.5,.5)*u),false,Color("db8248",heat*(.18+.09*flicker)))
 var extent:Vector2=Vector2(1.34,1.88)*u*heat
 var origin:=wood-extent*Vector2(.5,.76)
 draw_colored_polygon(PackedVector2Array([origin,origin+Vector2(extent.x,0),origin+extent,origin+Vector2(0,extent.y)]),WHITE,
  PackedVector2Array([Vector2(0,8),Vector2(1,8),Vector2(1,9),Vector2(0,9)]),glow)
 shine(wood,u*.56,Color("f38e48",heat*(.14+.11*flicker)))
 if heat>.25: atmosphere.refuge_embers(self,wood,u*heat*.75)

func residents(offset:float=0.)->void:
 for i:int in range(Game.PEOPLE.size()):
  if not game.resident_visible(i): continue
  var p:=pos(Game.PEOPLE[i]+offset,0)
  if p.x < -170 or p.x>1770: continue
  shadow(p)
  front_pose(i,p,clock+i*1.37)
  atmosphere.actor_precipitation(p-Vector2.DOWN*SIZE[i]*u,SIZE[i]*u,i+1)
  landscape.soul_entry(self,p,SIZE[i]*u,game.realm.soul_clock-game.realm.hero_entry)

var hud_pad:bool=false
var hud_keys_dirty:bool=true
var hud_device:int=-1
var hud_interact:String=""
var hud_shortcut:String=""
var hud_pause:String=""

func hud_binding(action:StringName)->String:
 if not InputMap.has_action(action): return ""
 for event:InputEvent in InputMap.action_get_events(action):
  if hud_device<0:
   if event is InputEventKey:
    return event.as_text_keycode() if event.keycode!=KEY_NONE else event.as_text_physical_keycode()
   if event is InputEventMouseButton: return event.as_text()
  elif event is InputEventJoypadButton:
   var device_name:String=Input.get_joy_name(hud_device).to_lower()
   var sony:bool=Input.get_joy_info(hud_device).get("vendor_id",0)==0x054c or "playstation" in device_name or "dualshock" in device_name or "dualsense" in device_name or "ps4" in device_name or "ps5" in device_name
   match event.button_index:
    JOY_BUTTON_A: return "×" if sony else tr("A")
    JOY_BUTTON_B: return "○" if sony else tr("B")
    JOY_BUTTON_X: return "□" if sony else tr("X")
    JOY_BUTTON_Y: return "△" if sony else tr("Y")
    JOY_BUTTON_RIGHT_STICK: return tr("R3") if sony else tr("RS")
    JOY_BUTTON_LEFT_STICK: return tr("L3") if sony else tr("LS")
    JOY_BUTTON_LEFT_SHOULDER: return tr("L1") if sony else tr("LB")
    JOY_BUTTON_RIGHT_SHOULDER: return tr("R1") if sony else tr("RB")
    JOY_BUTTON_START: return "≡"
    JOY_BUTTON_BACK: return "▣"
   return str(event.button_index+1)
 return ""

# Rebuild prompts on device changes and after leaving a menu, outside the draw loop.
func refresh_hud_keys(_id:int=-1,_connected:bool=false)->void:
 hud_keys_dirty=false
 hud_pad=game.using_pad
 var pads:PackedInt32Array=Input.get_connected_joypads()
 hud_device=pads[0] if hud_pad and not pads.is_empty() else -1
 hud_interact=hud_binding(&"interact")
 hud_shortcut=hud_binding(&"bag_toggle") if hud_device>=0 else tr("M")
 hud_pause=hud_binding(&"pause_game")
 if hud_device<0 and hud_pause.is_empty(): hud_pause=tr("P")

func direction_arrow(mid:Vector2,axis:Vector2,ink:Color)->void:
 var tip:=mid+axis*5.
 var wing:=axis.orthogonal()*3.5
 canvas.draw_line(mid-axis*5.,tip,ink,1.3,true)
 canvas.draw_polyline(PackedVector2Array([mid+wing,tip,mid-wing]),ink,1.3,true)

func direction_hint(text:String,at:Vector2,size:int,ink:Color,book:bool=false)->void:
 # U+2190 a U+2193 se dibujan en el espacio que reservaba cada flecha.
 const AXES:=[Vector2.LEFT,Vector2.UP,Vector2.RIGHT,Vector2.DOWN]
 var face:Font=serif if book else font
 var start:int=0
 var x:float=at.x
 for i:int in range(text.length()):
  var arrow:int=text.unicode_at(i)-0x2190
  if arrow<0 or arrow>=AXES.size(): continue
  if start==0: x-=face.get_string_size(text,0,-1,size).x*.5
  if i>start:
   var part:String=text.substr(start,i-start)
   if part!=" ": txt(part,Vector2(x,at.y),size,ink,0,-1,book)
   x+=face.get_string_size(part,0,-1,size).x
  var width:float=face.get_string_size(text[i],0,-1,size).x
  direction_arrow(Vector2(x+width*.5,at.y-roundf(size*.36)),AXES[arrow],ink)
  x+=width
  start=i+1
 if start==0: middle(text,at,size,ink,book)
 elif start<text.length(): txt(text.substr(start),Vector2(x,at.y),size,ink,0,-1,book)

func draw_key_label(right:Vector2,key:String,centered:bool=false)->float:
 if key==OS.get_keycode_string(KEY_ESCAPE): key=tr("Esc")
 var pt:int=14
 var side:float=24.0 if key.length()==1 else 30.0
 if key.length()>3: side=36.0
 while pt>10 and font.get_string_size(key,0,-1,pt).x>side-4.0:
  pt-=1
 side=maxf(side,ceilf(font.get_string_size(key,0,-1,pt).x)+4.0)
 side+=4.0
 if centered: right.x+=side*0.5
 item_style.draw_keycap(canvas,right-Vector2(side*0.5,0),side)
 txt(key,right+Vector2(-side,roundf(pt*0.36)),pt,IVORY,1,side)
 return side

func key_hint(at:Vector2,key:String,label:String,size:int,centered:bool=false,left_aligned:bool=false)->float:
 var name_width:float=ceilf(serif.get_string_size(label,0,-1,size).x)
 var arrows:String=key.replace(" ","") if key in ["↑ ↓","← →","← ↑ ↓ →"] else ""
 var key_width:float=clampf(font.get_string_size(key,0,-1,14).x+12.,22.,126.)
 const ARROW_SIDE:=24.0
 if arrows:
  key_width=arrows.length()*(ARROW_SIDE+2.0)-2.0
 elif hud_device<0:
  key_width+=8.0 if key.contains(" / ") else 4.0
 var width:float=name_width+(0. if key.is_empty() else key_width+9.)
 var end:=at+Vector2(width if left_aligned else (width*.5 if centered else 0.),0.)
 txt(label,end-Vector2(name_width,0),size,WHITE,0,-1,true)
 if not key.is_empty():
  var origin:=end-Vector2(name_width+9.+key_width,16)
  var plate:=Rect2(origin,Vector2(key_width,22))
  var right:=Vector2(plate.end.x,plate.get_center().y)
  var round_button:bool=hud_device>=0 and (key_width<=24. or key=="≡" or key=="▣")
  if round_button:
   canvas.draw_circle(plate.get_center(),11.5,OBSIDIAN,true,-1,true)
   canvas.draw_arc(plate.get_center(),11.5,0.,TAU,32,SILVER,1.,true)
  if arrows:
   for index:int in range(arrows.length()):
    var axis:Vector2=[Vector2.LEFT,Vector2.UP,Vector2.DOWN,Vector2.RIGHT]["←↑↓→".find(arrows[index])]
    var mid:=right-Vector2(ARROW_SIDE*.5+(arrows.length()-1-index)*(ARROW_SIDE+2.0),0)
    item_style.draw_keycap(canvas,mid,ARROW_SIDE)
    direction_arrow(mid,axis,IVORY)
  elif key.contains(" / "):
   var last_side:float=draw_key_label(right,key.get_slice(" / ",1))
   draw_key_label(right-Vector2(last_side+3.0,0),key.get_slice(" / ",0))
  elif not round_button:
   draw_key_label(right,key)
  elif key=="≡":
   for row:int in range(-1,2):
    var mid:=plate.get_center()+Vector2(0,row*3.5)
    canvas.draw_line(mid-Vector2(5,0),mid+Vector2(5,0),IVORY,1.3,true)
  elif key=="▣":
   var inner:=Rect2(plate.get_center()-Vector2(6,5),Vector2(9,7))
   box(inner,OBSIDIAN,IVORY)
   box(Rect2(inner.position+Vector2(3,3),inner.size),OBSIDIAN,IVORY)
  else:
   txt(key,origin+Vector2(1,16),14,IVORY,1,key_width-2.)
 return width

# Draw the active speaker above both sprites, even when they overlap.
func speaker_prompt()->void:
 var g:=game
 if not g.grounded or g.warp_light>0.:
  ui.age(&"speaker","")
  return
 var x:float
 var height:float
 var label:String
 var action:String
 var place:=g.realm.nearest(g.x)
 if g.near_ladder():
  x=Game.LADDER_X
  label=tr("Escalera")
  action=tr("Bajar") if g.y>0.0 else tr("Subir")
  height=g.y+SIZE[g.hero]
 elif not g.tile and g.y>0.0:
  ui.age(&"speaker","")
  return
 elif place:
  x=place.x
  if place.kind=="grave":
   label=tr("%d almas")%g.realm.grave.amount
   action=tr("Recuperar tus almas")
  else:
   label=place.label
   action=place.action
  height=3.45 if place.kind=="fire" else 2.67
 elif g.tile:
  ui.age(&"speaker","")
  return
 elif g.near_fire():
  x=Game.CAMP_X
  height=CAMP_HEIGHT
  label=tr("Estatua de la Diosa menor")
  action=tr("Sentarse")
 else:
  var speaker:=g.person()
  if not speaker:
   ui.age(&"speaker","")
   return
  var id:int=Game.CAYN_SLOT if speaker==Game.CAYN_SPEAKER else Game.FORMS.find(speaker)
  x=Game.PEOPLE[id]
  height=SIZE[id]
  label=tr(Game.NAMES[speaker])
  action=tr("Hablar")
 var p:=pos(x,0)-Vector2(0,maxf(height,SIZE[g.hero])*u+58)
 var show_prompt:float=ui.reveal(&"speaker",label)
 p.y=maxf(130.,p.y)+12.*(1.-show_prompt)
 var w:=serif.get_string_size(label,0,-1,21).x
 for side:int in [-1,1]:
  var tip:=p+Vector2(side*(w*.5+13.),-7)
  diamond(tip,3.2,SILVER)
  rule(tip+Vector2(21*side,0),42.,Color(SILVER,.72))
 draw_string_outline(serif,p-Vector2(w*.5,0),label,0,-1,21,3,Color("000000a8"))
 middle(label,p,21,IVORY,true)
 key_hint(p+Vector2(0,26),hud_interact,action,14,true)

# The active strike always coincides with the existing collision window.
func strike_frame(id:int,progress:float,strong:bool,combo:int)->int:
 var impact:=Duel.impact(strong)
 var reverse:=combo==2
 if progress<impact:
  var q:=progress/impact
  if q<0.17: return 2
  if q<WINDUP[id]+0.16: return 19 if reverse else 16
  if q<0.82: return 16 if reverse else 17
  return 24 if reverse else 17
 if progress<0.54: return 26 if reverse else 18
 if progress<0.68: return 25 if reverse else 19
 if progress<0.82: return 27
 if progress<0.93: return 24 if id<2 else 20
 return 2

func player_frame()->int:
 var g:=game
 if g.remaining("flinch")>0:
  var hurt:=g.remaining("flinch")
  return 22 if hurt>0.17 else (12 if hurt>0.075 else 2)
 if g.combo_attack() and g.linked_phase>0. and g.phase()<.12: return strike_frame(g.hero,g.linked_phase,false,g.combo-1)
 if g.phase()<1: return strike_frame(g.hero,g.phase(),g.strong,g.combo)
 if g.remaining("dash")>0: return 28
 if g.remaining("heal")>0:
  return 0
 if g.remaining("riposte")>0:
  return 26 if g.remaining("riposte")>0.13 else (27 if g.remaining("riposte")>0.055 else 20)
 if g.remaining("guard_raise")>0:
  var t:=1-g.remaining("guard_raise")/Game.PARRY_MOTION
  return [2,24,25,26,27,24,2][mini(6,int(t*7))]
 if not g.grounded or g.remaining("land")>0 or g.stride_visible(): return 28
 return 0

var tracks:PackedVector4Array=PackedVector4Array()
var next_track:int=0
var track_mode:int=-1
var last_half:int=-1
var airborne:bool=false
var last_x:float=0.0

func _physics_process(delta:float)->void:
 if game.panel!="": return
 if track_mode!=climate() or absf(game.x-last_x)>1.0:
  tracks.fill(Vector4.ZERO)
  track_mode=climate()
  last_half=-1
  airborne=false
 last_x=game.x
 if track_mode==0: return
 for i:int in range(tracks.size()):
  if tracks[i].w>0.0:
   tracks[i].w=maxf(0.0,tracks[i].w-delta)
 var half:int=floori(game.stride*2.0)
 var running:bool=game.grounded and game.stride_visible()
 if game.grounded and (airborne or (running and half!=last_half)):
  var side:float=game.side
  tracks[next_track]=Vector4(game.x+side*game.stride_length()*0.25*game.gait,2.0 if half==0 else -2.0,side,2.0)
  next_track=(next_track+1)%tracks.size()
 last_half=half if running else -1
 airborne=not game.grounded

func draw_tracks()->void:
 var m:int=climate()
 if m==0 or m!=track_mode: return
 for mark:Vector4 in tracks:
  if mark.w<=0: continue
  var p:Vector2=pos(mark.x,0)+Vector2(0,mark.y)
  var age:float=2.0-mark.w
  if m==4 or m==1:
   draw_set_transform(p,0,Vector2(mark.z,0.28))
   draw_circle(Vector2(-4,0),4,Color("27364b",mark.w*0.23*weather_strength),true,-1,true)
   draw_circle(Vector2(4,0),6,Color("27364b",mark.w*0.23*weather_strength),true,-1,true)
   draw_set_transform(Vector2.ZERO)
   if m==1 and age<0.6: atmosphere.footprint(self,p,age)
  if age>0.41: continue
  atmosphere.kick(self,p,age/.41,mark.z,roundi(mark.x*100.),weather_strength,m)

func dust(p:Vector2,age:float,dir:int)->void:
 if weather_strength>=1.: return
 atmosphere.kick(self,p,age,dir,floori((clock-age*.18)*.5),1.-weather_strength,0)

func roll_tuck(t:float)->float:
 return smoothstep(0.,.235,t)*(1.-smoothstep(.745,1.,t))

func roll_mount(base:Transform2D,height:float,t:float)->Transform2D:
 var turn:float=Game.roll_curve(t)
 var pivot:=Vector2(.065,-.31)*height
 var tuck:float=roll_tuck(t)
 var center:Vector2=pivot.lerp(Vector2(.0,-.31)*height,tuck)
 center.y-=height*.046*sin(PI*turn)
 return mount(base,pivot,center,TAU*turn)

func roll_trail(p:Vector2,face:int,t:float,ink:Color)->void:
 if not game.playing_beta():
  var weight:float=roll_tuck(t)
  var center:Vector2=p-Vector2(0,u*.83)
  draw_set_transform(center,0.,Vector2(face,1))
  for i:int in range(2):
   var turn:float=FemaleMotion.roll_turn(t) if game.is_mfu() else Game.roll_curve(t)
   var end:float=PI*(1.12+2.*turn-.17*i)
   draw_arc(Vector2(-u*.18*i,0.),u*(.78+.055*i),end-weight*(1.9-.3*i),end,20,Color(ink,.19*weight/(i+1)),2.-.4*i,true)
  draw_set_transform(Vector2.ZERO)
 if game.grounded:
  if t<.44: dust(p,t/.44,face)
  elif t>.73: dust(p,(t-.73)/.27,face)

var rain_crown:Vector2
var rain_contact:=Air.RainContact.new()

var death_view:SubViewport
var death_body:Node2D
var death_captured:bool=false
var death_points:PackedVector4Array=PackedVector4Array()

func _prepare_death()->void:
 if is_instance_valid(death_view): return
 death_view=SubViewport.new()
 death_view.name="DeathPose"
 death_view.size=Vector2i(512,512)
 death_view.transparent_bg=true
 death_view.disable_3d=true
 death_view.render_target_update_mode=SubViewport.UPDATE_DISABLED
 add_child(death_view)
 death_body=Node2D.new()
 death_body.name="Body"
 death_body.material=stage_ink
 death_view.add_child(death_body)
 death_body.draw.connect(_capture_death)
 var rng:=RandomNumberGenerator.new()
 rng.seed=427
 for i:int in range(420):
  var v:float=rng.randf_range(.15,.92)
  var width:float=.05 if v<.26 else .13
  var release:float=.65*(1.-v)+.1725+rng.randf_range(-.075,.075)
  death_points.append(Vector4(.5+rng.randf_range(-width,width),v,release,rng.randf()))

func _capture_death()->void:
 var previous:Node2D=canvas
 canvas=death_body
 world_actors=true
 var foot:Vector2=pos(game.x,game.y)
 if game.warp_light<=0. or game.life<=0:
  character(game.hero,22,foot,game.side,Color.WHITE)
 elif game.playing_beta():
  draw_beta_player(foot)
 else:
  character(game.hero,0,foot,game.side)
 world_actors=false
 canvas=previous

func draw_death()->void:
 var foot:Vector2=pos(game.x,game.y)
 var extent:Vector2=Vector2.ONE*SIZE[game.hero]*u*1.3
 var origin:Vector2=foot-extent*Vector2(.5,.92)
 if game.death_time>=Game.PETRIFICATION_SECONDS: return
 var age:float=defeat_age(game.death_time,Game.PETRIFICATION_SECONDS)
 if not death_captured:
  death_captured=true
  var factor:float=512./extent.x
  death_view.canvas_transform=Transform2D(0.,Vector2.ONE*factor,0.,-origin*factor)
  death_body.queue_redraw()
  death_view.render_target_update_mode=SubViewport.UPDATE_ONCE
  character(game.hero,22,foot,game.side,Color.WHITE)
  return
 if age<.82:
  canvas.draw_set_transform(origin,0.,extent)
  actor_region(death_view.get_texture(),Rect2(0,0,1,1),Rect2(0,0,512,512),Color(landscape.SUN,maxf(.004,age)),0)
  canvas.draw_set_transform(Vector2.ZERO)
 if age<=.105:
  ash_dust.stone_chips(death_points,origin,extent,age/.105,u,landscape.SUN)
 else:
  ash_dust.cinders(death_points,origin,extent,1.08*age/.82-.06,u,landscape.SUN,landscape.SOUL_PEARL)
 ash_dust.flush(canvas)

# El viaje y la derrota nunca coinciden. Compartir la captura transparente de la pose.
var warp_motes:ArrayMesh

func build_warp_motes()->ArrayMesh:
 var vertices:=PackedVector2Array()
 var samples:=PackedVector2Array()
 var corners:=PackedVector2Array([Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)])
 var indices:=PackedInt32Array()
 var order:=PackedInt32Array([0,1,2,0,2,3])
 var rng:=RandomNumberGenerator.new()
 rng.seed=427
 for i:int in 4800:
  var uv:=Vector2(2.5+rng.randf_range(-.37,.37),50.+rng.randf_range(.04,.94))
  vertices.append_array(corners)
  for corner:int in 4: samples.append(uv)
  for index:int in order: indices.append(i*4+index)
 var arrays:Array=[]
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=vertices
 arrays[Mesh.ARRAY_TEX_UV]=samples
 arrays[Mesh.ARRAY_INDEX]=indices
 var mesh:=ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 return mesh

func draw_warp(foot:Vector2,height:float,phase:float)->void:
 var extent:=Vector2.ONE*height*1.48
 var origin:Vector2=foot-extent*Vector2(.5,.91)
 var factor:float=512./extent.x
 death_view.canvas_transform=Transform2D(0.,Vector2.ONE*factor,0.,-origin*factor)
 death_body.queue_redraw()
 death_view.render_target_update_mode=SubViewport.UPDATE_ONCE
 if phase<.08:
  draw_hero()
  return
 var progress:float=clampf((phase-.16)/.59,0.,1.)
 var lift:float=smoothstep(.08,.72,phase)
 var pose:Texture2D=death_view.get_texture()
 shadow(foot,1.-smoothstep(.16,.75,phase),0.,SIZE[game.hero]/2.45)
 if shadow_opacity>0. and game.support_height()<=0.:
  project_piece(pose,Rect2(origin,extent),Rect2(Vector2.ZERO,pose.get_size()),Transform2D.IDENTITY)
 origin.y-=height*.12*lift
 var focus:Vector2=origin+extent*Vector2(.5,.91-.68*progress)
 var energy:float=smoothstep(.08,.26,phase)*(1.-smoothstep(.69,.98,phase))
 shine(focus,height*.54,Color(landscape.SUN,.37*energy))
 canvas.draw_set_transform(origin,0.,extent)
 if phase<.80: actor_region(pose,Rect2(0,0,1,1),Rect2(0,0,512,512),Color(Color.WHITE,phase),16)
 if warp_motes==null: warp_motes=build_warp_motes()
 canvas.draw_mesh(warp_motes,pose,Transform2D.IDENTITY,Color(Color.WHITE,phase))
 canvas.draw_set_transform(Vector2.ZERO)
 for i:int in 9:
  var t:float=clampf((phase-.18-i*.052)/.39,0.,1.)
  if t<=0. or t>=1.: continue
  var power:float=sin(PI*t)
  var angle:float=i*2.4+t*3.6
  var at:Vector2=foot+Vector2(cos(angle)*(.08+t*.32),-.08-i*.097-t*(.64+.26*sin(i*1.7)))*height
  landscape.soul_veil(self,at,height*.24*power,height*.054*power,angle,Color(landscape.SOUL_PEARL,.84*power),Color(landscape.SUN,.0))
  shine(at,height*.108,Color(landscape.SUN,.8*power))
  CombatFX.star(self,at,PI*.5,height*.046*power,height*.01*power,Color(landscape.SOUL_PEARL,power))

func draw_level_glow(foot:Vector2,height:float,t:float)->void:
 var pulse:float=smoothstep(0.,.16,t)*(1.-smoothstep(.24,.86,t))
 var radius:float=height*(.18+.23*(1.-pow(1.-t,3.)))
 canvas.draw_set_transform(foot,0.,Vector2(1.,.22))
 shine(Vector2.ZERO,radius*1.35,Color(UI_ACCENT,.5*pulse))
 canvas.draw_arc(Vector2.ZERO,radius,0.,TAU,64,Color(UI_ACCENT,.68*pulse),1.5,true)
 canvas.draw_set_transform(Vector2.ZERO)
 for i:int in range(12):
  var phase:float=clampf((t-.023*i)/.74,0.,1.)
  var alpha:float=sin(PI*phase)
  var angle:float=i*2.4+phase*.75
  var at:Vector2=foot+height*Vector2(.32*cos(angle),.055*sin(angle)-phase*(.48+.24*fposmod(i*.61,1.)))
  shine(at,height*.063,Color(UI_ACCENT,.64*alpha))
  diamond(at,height*.012*alpha,Color(PEARL.lerp(UI_ACCENT,.55),alpha))

func draw_hero()->void:
 var g:=game
 if g.playing_beta():
  mfu_colors(g.profile.look,true)
  stage_ink.set_shader_parameter(&"mfu_world_shape",MfuProportions.shape(g.profile.look))
 stage_ink.set_shader_parameter(&"mfu_damage",clampf(1.-float(g.life)/maxi(1,g.max_life),0.,1.) if g.is_mfu() else 0.)
 var p:=pos(g.x,g.y)
 var a:=g.weapon_phase()
 var frame:=player_frame()
 var accent:Color=ENAMEL[g.item(g.hero,0)] if g.item(g.hero,0)>0 else ACCENTS[g.hero]
 var root:=p
 var lean:=0.0
 var flash:bool=false
 var strike_hit:bool=false
 if g.remaining("flinch")>0.:
  for event:Dictionary in g.fx:
   if event.kind!=Game.Feedback.HURT: continue
   if event.age<.034: flash=true
   if event.has("strike_ms"):
    strike_hit=true
    continue
   if not event.get("heavy",false): continue
   var recoil:float=smoothstep(.03,.105,event.age)*(1.-smoothstep(.105,.29,event.age))
   root.x+=event.axis.x*u*.14*recoil
   lean=g.side*event.axis.x*.105*recoil
 stage_ink.set_shader_parameter(&"strike_flash",flash)
 var lift:float=g.y-g.support_height()
 shadow(Vector2(p.x,p.y+lift*u),1.,lift,SIZE[g.hero]/2.45)
 if g.support_height()>0.0: shadow_opacity=0.0
 if a<1:
  var impact:=Duel.impact(g.strong)
  var lunge:=smoothstep(impact-0.09,impact+0.08,a)*(1-smoothstep(0.58,0.90,a))
  root.x+=g.side*u*(0.14*lunge-0.065*sin(PI*minf(1,a/impact)))
 elif g.remaining("dash")>0:
  if g.remaining("eva_dash")==0.0:
   roll_trail(p,g.side,g.roll_progress(),accent)
 elif frame==28 and g.grounded and g.gait>0.8:
  var q:=fposmod(g.stride,0.5)
  if q<0.12: dust(p-Vector2(g.side*u*(0.25+q)*g.stride_length(),0),q/0.12,g.side)
 if g.remaining("land")>0 and g.grounded:
  var land_seconds: float = Game.MFU_LAND_SECONDS if g.playing_beta() else 0.18
  for dir:int in [-1,1]: dust(p,1-g.remaining("land")/land_seconds,dir)
 soul_heart=root-Vector2(0,SIZE[g.hero]*u*.69)
 projecting_hero=true
 var pickup:Game.SoulFlight=g.statue_flight()
 var rain_height:float=SIZE[g.hero]*u
 var crouch:float=sin(PI*g.roll_progress()) if g.remaining("dash")>0. else 0.
 rain_crown=root-Vector2.DOWN*rain_height*(1.-.44*sit_weight-.56*crouch)
 rain_contact.clear()
 if pickup!=null and (pickup.elapsed<soul_turn.RETURN_END if g.playing_beta() else (pickup.elapsed>=.075 and pickup.elapsed<1.925)):
  soul_heart=soul_turn.draw(self,root,pickup)
 elif g.is_mfu() and g.combat_arm()==OriginWeapon.KATANA and g.remaining("flinch")==0. and not g.profile.is_empty() and (a<1. or g.remaining("guard_raise")+g.remaining("riposte")+g.remaining("draw")>0.):
  KatanaSheets.draw_action(self,p,a)
 elif g.playing_beta() and ((strike_hit and g.combat_arm()!=OriginWeapon.KATANA) or sit_weight>0. or g.remaining("stand")>0.0 or (frame in [0,28] and a>=1.0 and not g.guarding and not g.charge_held and g.remaining("heal")+g.remaining("flinch")+g.remaining("draw")==0.0)):
  draw_beta_player(root)
 elif g.hero==1 and g.remaining("dash")>0.:
  var dash: bool = g.remaining("eva_dash")>0.0
  var cel: int = roundi(g.roll_progress()*(19.0 if dash else 47.0))
  var region: Rect2 = Rect2((cel%5)*960,floori(cel/5.0)*864,960,864) if dash else Rect2((cel%8)*768,(cel>>3)*864,768,864)
  pose_transform(Transform2D(0.0,Vector2(g.side,1)*(SIZE[1]*u/822.0),0.0,root))
  actor_region(EVA_DASH if dash else EVA_ROLL,Rect2(Vector2(-region.size.x*0.5,-842),region.size),region,lighting(root))
  canvas.draw_set_transform(Vector2.ZERO)
 elif (sit_weight>0. or g.remaining("dash")>0.) and g.hero!=0:
  draw_rig(g.hero,root,g.side,lighting(root))
 else:
  character(g.hero,frame,root,g.side,Color("ffbdb3") if g.remaining("flinch")>0.2 else Color.WHITE,lean)
 projecting_hero=false
 atmosphere.actor_precipitation(rain_crown,rain_height,0,rain_contact)
 atmosphere.draw_splashes(self)
 if g.remaining("heal")>0:
  var elapsed:float=.94-g.remaining("heal")
  var warmth:float=smoothstep(.28,.64,elapsed)*(1.-smoothstep(.64,.94,elapsed))
  if warmth>0.:
   var heart:=p-Vector2(0,u*1.48)
   shine(heart,u*.89,Color(GOLD,.44*warmth))
   shine(heart,u*.32,Color(PEARL,.32*warmth*warmth))
   for i:int in range(12):
    var phase:float=clampf((elapsed-.28-.032*(i%6))/.5,0.,1.)
    if phase<=0. or phase>=1.: continue
    var glow_strength:float=sin(PI*phase)
    var angle:float=i*2.4+phase*2.1
    var spread:float=.28+.24*sin(phase*PI)
    var mote:=p+Vector2(cos(angle)*spread,-.42-.17*(i%3)-phase*1.58)*u
    var tint:Color=GOLD.lerp(PEARL,phase)
    var tail:=Vector2(-sin(angle)*spread,-.75)*u*.13*glow_strength
    draw_line(mote-tail,mote,Color(tint,.42*glow_strength),1.,true)
    shine(mote,u*.095,Color(GOLD,.46*glow_strength))
    diamond(mote,u*.029*glow_strength,Color(tint,glow_strength))
  if g.hero!=0: drink_fx(p)
 # Al desviar, el arco de contacto sustituye al aviso de guardia.
 if g.remaining("parry")>0. and not (g.is_mfu() and g.combat_arm()==OriginWeapon.KATANA):
  var fade:float=g.remaining("parry")/Game.PARRY_WINDOW
  var c:=p+Vector2(g.side*0.78,-1.23)*u
  shine(c,u*.66,Color(accent,fade*.75))
  var radius:=u*(0.30+0.35*(1-fade))
  var angle:=PI if g.side<0 else 0.0
  draw_arc(c,radius,angle-1.08,angle+1.08,32,Color(WHITE,fade),2.5,true)
  var age:float=Game.PARRY_WINDOW-g.remaining("parry")
  var focus:float=1.-smoothstep(0.,Duel.PRECISION,age)
  for direction:int in [-1,1]:
   var tip:Vector2=c+Vector2.from_angle(angle+direction*(.18+.9*focus))*radius
   shine(tip,u*.22*fade,Color(CombatFX.ICE,.7*fade))
   diamond(tip,fade*(1.8+2.2*focus),Color(WHITE,fade))
 if a<1.:
  if g.duel.ranged:
   var source:Vector2=shot_origin if g.is_mfu() else p+Vector2(g.side*.76,-1.36)*u
   CombatFX.shot(self,g,source,u,pos(g.duel.endpoint.x,g.duel.endpoint.y))
  elif not g.is_mfu(): CombatFX.blade(self,g,p,u,accent)
 if g.remaining("glow")>0: shine(p-Vector2(0,u),110,Color(1,1,1,g.remaining("glow")*2))

# Hand-trimmed regions and ground anchors in the irregular 1254 px atlas.
const DEMON_CELLS:Array[Rect2]=[
 Rect2(64,0,252,407),Rect2(448,10,330,397),Rect2(889,13,335,395),
 Rect2(24,512,341,310),Rect2(392,413,317,402),Rect2(712,475,542,338),
 Rect2(1,921,416,205),Rect2(419,843,324,283),Rect2(732,1072,522,150)]
const DEMON_PIVOTS:Array[Vector2]=[
 Vector2(98,402),Vector2(134,392),Vector2(128,387),
 Vector2(130,303),Vector2(118,396),Vector2(213,332),
 Vector2(156,287),Vector2(175,361),Vector2(268,143)]

const ASH_END:float=.94
# Las bandas 16 y 17 de tinta.gdshader están reservadas al viaje.
const BOSS_ASH_BAND:int=18
var ash_samples:Array[PackedVector4Array]=[]
var rival_masks:Dictionary[Texture2D,BitMap]={}

func prepare_ash()->void:
 ash_samples.clear()
 var rng:=RandomNumberGenerator.new()
 rng.seed=2719
 for id:int in range(Game.CREATURES.size()):
  var kind:int=Game.GRADE[id/3]
  var sheet:Texture2D=idle_sheet(id)
  if not rival_masks.has(sheet):
   var image:Image=sheet.get_image()
   if image.is_compressed(): image.decompress()
   var mask:=BitMap.new()
   mask.create_from_image_alpha(image,.5)
   rival_masks[sheet]=mask
  var cell:Rect2=idle_cell(id)
  if id in [Game.Tactics.WATCHMAN,Game.Tactics.SENTINEL,Game.Tactics.SOLDIER,Game.Tactics.LANCER]:
   sheet=RivalRig.GuardSkin.texture_for(id)
   cell=Rect2(Vector2.ZERO,sheet.get_size())
   if not rival_masks.has(sheet):
    var guard_mask:=BitMap.new()
    guard_mask.create_from_image_alpha(sheet.get_image(),.5)
    rival_masks[sheet]=guard_mask
  if Game.Tactics.is_wolf(id):
   sheet=RivalRig.WolfSkin.ART
   cell=RivalRig.WolfSkin.CELL
   if not rival_masks.has(sheet):
    var wolf_mask:=BitMap.new()
    wolf_mask.create_from_image_alpha(sheet.get_image(),.5)
    rival_masks[sheet]=wolf_mask
  if id==Game.Tactics.RODENT:
   sheet=RivalRig.RoedorSkin.ART
   cell=RivalRig.RoedorSkin.CELL
   if not rival_masks.has(sheet):
    var rat_mask:=BitMap.new()
    rat_mask.create_from_image_alpha(sheet.get_image(),.5)
    rival_masks[sheet]=rat_mask
  if Procession.Atlas.POSES.has(id):
   sheet=Procession.Atlas.texture(id)
   cell=Procession.Atlas.POSES[id][1]
   if not rival_masks.has(sheet):
    var profile_mask:=BitMap.new()
    profile_mask.create_from_image_alpha(sheet.get_image(),.5)
    rival_masks[sheet]=profile_mask
  var silhouette:BitMap=rival_masks[sheet]
  var points:=PackedVector4Array()
  for i:int in range(720+kind*90):
   var uv:=Vector2(rng.randf(),rng.randf())
   if not silhouette.get_bitv(Vector2i(cell.position+uv*cell.size)): continue
   # Centro del frente de tinta.gdshader, con dispersión para las tres octavas de ruido.
   var release:float=.65*(1.-uv.y)+.1725+rng.randf_range(-.075,.075)
   points.append(Vector4(uv.x,uv.y,release,rng.randf()))
  ash_samples.append(points)

func pulverize(id:int,foot:Vector2,facing:int,age:float,portrait_size:Vector2=Vector2.ZERO,posed:bool=false,boss:bool=false,stone:bool=false)->void:
 var family:int=id/3
 var kind:int=Game.GRADE[family]
 var row:int=ARMED_ROW[kind]*ARMED_POSES
 var cell:Rect2=idle_cell(id)
 var extra:int=extra_index(Game.Tactics.model_id(id))
 var pivot:Vector2=Vector2(ARMED_FEET[row],cell.size.y) if row>=0 else DEMON_PIVOTS[0]
 if id==Game.Tactics.SENTINEL: pivot=Vector2(105,cell.size.y)
 elif id>=Crypt.FIRST and id!=Game.Tactics.ELDER_WOLF: pivot=Vector2(Crypt.STANCE[id-Crypt.FIRST][5]*.01*cell.size.x,cell.size.y)
 elif extra>=0: pivot=Vector2(FORM_PIVOTS[extra],cell.size.y)
 var factor:float=u*Game.ENEMY_HEIGHT[family]/(cell.size.y if id>=Crypt.FIRST or extra>=0 or row>=0 else 396.)
 var source:Texture2D=idle_sheet(id)
 if id in [Game.Tactics.WATCHMAN,Game.Tactics.SENTINEL,Game.Tactics.SOLDIER,Game.Tactics.LANCER]:
  source=RivalRig.GuardSkin.texture_for(id)
  cell=Rect2(Vector2.ZERO,source.get_size())
  pivot=RivalRig.GuardSkin.base_for(id)
  factor=u*Game.ENEMY_HEIGHT[family]*RivalRig.GuardSkin.scale_for(id)
 if Game.Tactics.is_wolf(id):
  pivot=RivalRig.WolfSkin.BASE-RivalRig.WolfSkin.CELL.position
  cell=RivalRig.WolfSkin.CELL
  source=RivalRig.WolfSkin.ART
  factor=u*Game.wolf_mount(id)/RivalRig.WolfSkin.SCALE
 if id==Game.Tactics.RODENT:
  pivot=RivalRig.RoedorSkin.BASE
  cell=RivalRig.RoedorSkin.CELL
  source=RivalRig.RoedorSkin.ART
  factor=u/RivalRig.RoedorSkin.SCALE
 if Procession.Atlas.POSES.has(id):
  var profile:Array=Procession.Atlas.POSES[id]
  source=Procession.Atlas.texture(id)
  cell=profile[1]
  pivot=profile[2]-cell.position
  factor=u*Game.ENEMY_HEIGHT[family]/profile[3]
 var extent:Vector2=cell.size*factor
 var origin:Vector2=-pivot*factor
 var portrait:bool=portrait_size!=Vector2.ZERO
 if portrait:
  extent=portrait_size
  origin=Vector2(-extent.x*.5,-extent.y)
 var ink:Color=RANK_COLORS[Game.BOSS_RANK if boss else Game.RANKS[kind]]
 if age<.82 and not posed:
  canvas.draw_set_transform(foot+origin*Vector2(facing,1),0.,extent*Vector2(facing,1))
  actor_region(source,Rect2(0,0,1,1),cell,Color(ink,maxf(.004,age)),BOSS_ASH_BAND if boss else kind)
 canvas.draw_set_transform(foot,0.,Vector2(facing,1))
 if stone and age<=.105:
  ash_dust.stone_chips(ash_samples[id],origin,extent,age/.105,u,ink)
  ash_dust.flush(canvas)
  canvas.draw_set_transform(Vector2.ZERO)
  return
 # Las muestras conservan la orientación original para apariciones y retratos.
 var front:float=1.08*age/.82-.06
 var scale_px:float=extent.y/450.
 var wind:float=portrait_wind*32. if portrait else 0.
 var points:PackedVector4Array=ash_samples[id]
 if boss:
  ash_dust.cinders(points,origin,extent,front,u,ink,ink.lerp(WHITE,.28))
  ash_dust.flush(canvas)
  canvas.draw_set_transform(Vector2.ZERO)
  return
 for i:int in range(points.size()):
  var grain:Vector4=points[i]
  var weight:float=grain.w
  var release:float=grain.z+.65*(2.*grain.y-1.) if stone else grain.z
  var life:float=(front-release)/(.17+.27*weight)
  if life<=0. or life>=1.: continue
  var phase:float=i+(portrait_seed if portrait else 0.)
  var drift:float=(grain.x-.5)*170.+34.*sin(phase+life*5.)+wind
  var travel:Vector2=Vector2(drift,-(65.+weight*135.)*(.6+life*.4))
  var point:Vector2=origin+Vector2(grain.x,grain.y)*extent+travel*life*scale_px
  var heat:float=smoothstep(0.,.055,life)*(1.-smoothstep(.2,1.,life))
  heat*=(.78+.22*sin(phase+life*20.))*smoothstep(0.,.12,ASH_END-age)
  if portrait:
   heat*=smoothstep(100.,140.,point.y+foot.y)*(1.-smoothstep(256.,298.,absf(point.x)))
  if heat<.01: continue
  var radius:float=maxf(1.,(.9+1.5*weight)*scale_px)
  var tone:Color=ink.lerp(WHITE,(.22 if stone else .48)*(1.-life))
  ash_dust.halo(point,radius*5.,Color(ink,(.42 if stone else .64)*heat))
  ash_dust.add(point,Vector2(-.52,1.9)*radius,radius,Color(tone,heat))
 ash_dust.flush(canvas)
 canvas.draw_set_transform(Vector2.ZERO)

const RANK_COLORS:={
 "X":Color("ff6821"),
 "F":Color("b5b5b7"), "C":Color("a5c9a6"), "B":Color("98c5ed"),
 "A":Color("c4be72"), "A+":Color("f1a574"), "S":Color("ff6565"),
 "S+":Color("f3c45f"), "S++":Color("f3c45f")
}

const ARMED_ROW:=[0,-1,2,1,-1,3,-1,3]
const ARMED_POSES:=9
const ARMED_CELLS:Array[Rect2]=[
 Rect2(70,32,241,372),Rect2(462,37,308,365),Rect2(900,41,294,364),
 Rect2(37,524,313,285),Rect2(403,429,285,380),Rect2(724,484,529,323),
 Rect2(15,918,426,292),Rect2(430,838,315,372),Rect2(870,881,297,329),
 Rect2(58,16,310,367),Rect2(443,22,359,362),Rect2(884,27,346,357),
 Rect2(16,524,347,281),Rect2(394,411,289,395),Rect2(717,479,537,326),
 Rect2(19,917,396,309),Rect2(422,847,366,382),Rect2(859,898,370,331),
 Rect2(39,4,252,387),Rect2(442,10,309,382),Rect2(876,17,324,375),
 Rect2(29,513,305,292),Rect2(389,433,326,372),Rect2(746,488,496,316),
 Rect2(11,916,388,295),Rect2(399,855,351,358),Rect2(828,881,338,333),
 Rect2(29,21,354,340),Rect2(438,27,363,333),Rect2(853,23,371,336),
 Rect2(10,504,374,275),Rect2(377,437,318,342),Rect2(735,488,512,292),
 Rect2(11,922,412,284),Rect2(429,887,337,319),Rect2(831,892,398,314)]
const ARMED_FEET:=[
 102,139,145,116,122,177,170,162,122,
 95,130,137,102,131,169,132,174,132,
 144,158,168,123,150,194,163,198,180,
 163,161,188,153,176,178,171,180,185]

const RivalMotion=preload("res://scripts/rival_motion.gd")
const RivalRig=preload("res://scripts/rival_rig.gd")
const Cel=RivalMotion.Cel
var choreography:=RivalMotion.new()
var rigs:Dictionary[int,Array]={}

func rival_parts(id:int,cel:int)->Array:
 # Las variantes tienen tres ilustraciones. Cada una conserva los mismos
 # huesos y la misma silueta también al agacharse y recuperar el equilibrio.
 if id>=Crypt.FIRST: cel=Cel.REST
 elif id%3!=0: cel=[Cel.REST,Cel.LOAD,Cel.STRIKE][form_pose(cel)]
 var key:int=id*8+cel
 if rigs.has(key): return rigs[key]
 var texture:=idle_sheet(id)
 var parts:=build_rival_parts(id,cel,texture,rival_masks[texture])
 rigs[key]=parts
 return parts

static func procession_skin(id:int)->RivalRig.GuardSkin:
 if id==Game.Tactics.SPINNER: return preload("res://scripts/spinner_skin.gd").new()
 if id==Game.Tactics.ORACLE: return preload("res://scripts/oracle_skin.gd").new()
 return Procession.new(id)

static func build_rival_parts(id:int,cel:int,texture:Texture2D,mask:BitMap)->Array[RivalRig]:
 if id==Game.Tactics.ELDER_WOLF:
  var elder:=build_rival_parts(Game.Tactics.WOLF,Cel.REST,texture,mask)
  elder[0].wolf_skin=RivalRig.WolfSkin.new(id)
  return elder
 if id==Game.Tactics.SENTINEL:
  var skeleton:=build_rival_parts(Game.Tactics.WATCHMAN,Cel.REST,texture,mask)
  skeleton[0].soft_ink=false
  skeleton[0].guard_skin=RivalRig.GuardSkin.new(true)
  return skeleton
 if id>=Crypt.FIRST:
  var n:int=id-Crypt.FIRST
  var cell:Rect2=Crypt.CELLS[n]
  var foot:=Vector2(cell.size.x*Crypt.STANCE[n][5]*.01,cell.size.y)
  var rig:=RivalRig.new(id,Cel.REST,texture,cell,foot,cell.size.y,0,-1,mask,cell)
  if Procession.Atlas.POSES.has(id): rig.guard_skin=Procession.new(id)
  if id==Game.Tactics.SOLDIER: rig.guard_skin=preload("res://scripts/soldier_skin.gd").new(false)
  if id==Game.Tactics.LANCER: rig.guard_skin=preload("res://scripts/lancer_skin.gd").new(false)
  return [rig]
 var base:int=extra_index(id)
 var sheet:int=ARMED_ROW[id/3]
 var src:Rect2
 var pivot:Vector2
 var reference:float
 var extra:=Rect2()
 if base>=0:
  var index:int=base+form_pose(cel)
  src=FORMS_CELLS[index]
  pivot=Vector2(FORM_PIVOTS[index],src.size.y)
  reference=FORMS_CELLS[base].size.y
 else:
  var frame:int=[0,3,4,5,6,7,8,2][cel]
  if sheet>=0:
   var index:int=sheet*ARMED_POSES+frame
   src=ARMED_CELLS[index]
   pivot=Vector2(ARMED_FEET[index],src.size.y)
   reference=ARMED_CELLS[sheet*ARMED_POSES].size.y
   if sheet==0 and frame==6:
    extra=Rect2(423,1130,18,80)
    src.size.x-=extra.size.x
  else:
   if frame==8: frame=3
   src=DEMON_CELLS[frame]
   pivot=DEMON_PIVOTS[frame]
   reference=396.
   if frame==6: extra=Rect2(1,1126,454,90)
   if frame==7: extra=Rect2(463,1126,266,82)
 var guide_index:int=base+form_pose(cel) if base>=0 else -1
 var limb:=Rect2()
 var step:int=RivalRig.Stride.pose_index(id)
 if cel==Cel.REST and step>=0:
  if base>=0: limb=FORMS_CELLS[base+step]
  elif sheet>=0: limb=ARMED_CELLS[sheet*ARMED_POSES+step]
  else: limb=DEMON_CELLS[step]
 var parts:Array[RivalRig]=[RivalRig.new(id,cel,texture,src,pivot,reference,sheet,guide_index,mask,limb)]
 if cel==Cel.REST and Procession.Atlas.POSES.has(id): parts[0].guard_skin=procession_skin(id)
 if id==Game.Tactics.WATCHMAN and cel==Cel.REST: parts[0].guard_skin=RivalRig.GuardSkin.new(false)
 if extra.has_area():
  parts.append(RivalRig.new(id,cel,texture,extra,pivot+src.position-extra.position,reference,sheet,guide_index,mask))
  # El límite del filo debe mover los dos recortes como una sola pieza.
  parts[0].tip.x=maxf(parts[0].tip.x,parts[1].tip.x)
  parts[1].tip=parts[0].tip
 return parts

static func form_pose(cel:int)->int:
 if cel==Cel.LOAD: return 1
 if cel==Cel.STRIKE or cel==Cel.LOW: return 2
 return 0

func posed_rival(id:int,m:RivalMotion)->RivalRig:
 # El atlas de referencia cambia de postura. La malla visible mantiene los
 # mismos vértices, articulaciones y coordenadas de textura durante el gesto.
 var main:RivalRig=rival_parts(id,Cel.REST)[0]
 main.pose(m)
 return main

func draw_rival(e:Dictionary,id:int,foot:Vector2,height:float,tone:Color,veil:float=1.)->RivalRig:
 var m:=choreography
 var ink:Color=RivalArt.MARK[id]
 var mount:=Transform2D(0.,Vector2(m.facing,1.)*u*height,0.,foot)
 var main:RivalRig=posed_rival(id,m)
 if main.wing!=null and e.flight>0.:
  var shoulder:Vector2=mount*main.wing.anchor(main.posed,main.wing.pivot)
  RivalArt.draft(canvas,shoulder,height*u,id,m,e.flight/Game.Gait.FLIGHT[id])
 if id in [18,21]:
  var chest:=Vector2(.0,-.68)
  var center:Vector2=mount*(main.head_pose*chest-chest)
  rival_regalia(e.kind,center,height,1.,m)
 main.shadow(canvas,mount,floor_projection,shadow_opacity)
 if veil<1.: (main.guard_skin as Procession).veil_phase=veil
 if id==Game.Tactics.ORACLE:
  var crown:Vector2=mount*(main.guard_skin.eye+Vector2(-.076,.016))
  RivalArt.oracle_crown(canvas,crown,height*u,e.clock,tone)
 main.draw(canvas,mount,tone)
 if veil<1.: (main.guard_skin as Procession).veil_phase=1.
 if id==22:
  var index:int=0
  var eye:Vector2=main.offset+RivalArt.EYE[index]/main.height
  var head:=mount*main.head_pose*Transform2D(0.,Vector2.ONE/main.height,0.,eye)
  draw_set_transform_matrix(head)
  RivalArt.draco(canvas,index,clampf(e.clock/Game.CLAW_START,0.,1.))
 draw_set_transform(Vector2.ZERO)
 if id>=Crypt.FIRST and main.guard_skin==null and id!=Game.Tactics.ELDER_WOLF and e.clock>0. and e.clock<Game.CLAW_END and e.stun<=0.:
  RivalArt.weapon_light(canvas,main.stride,mount,id,e,u,Game.CLAW_START,Game.CLAW_END)
 if m.intensity>0. or m.landing>0.:
  var brow:Vector2=mount*(main.head_pose*(main.neck+Vector2(.012,-.15)))
  if main.guard_skin!=null: brow=mount*main.guard_skin.eye
  if main.wolf_skin!=null: brow=mount*main.wolf_skin.eye
  if main.roedor_skin!=null: brow=mount*main.roedor_skin.eye
  RivalArt.stagger(canvas,foot,brow,u,m,ink,e.opened>0.)
 if e.brace>0. and e.clock<=0. and e.dazed<=0.: CombatFX.shield(canvas,e,foot,u)
 return main

func rival_regalia(kind:int,foot:Vector2,height:float,opacity:float,m:RivalMotion=null)->void:
 var ice:bool=kind==4
 var king:bool=kind==7
 var ink:Color=GOLD if king else (AQUA if ice else Color("da6366"))
 if opacity<1.: ink=RANK_COLORS[Game.RANKS[kind]]
 var origin:Vector2=foot-Vector2(0,height*u*.68)
 var count:int=7 if king else (5 if ice else 6)
 for i:int in range(count):
  var angle:float=lerpf(-1.26,1.26,float(i)/(count-1))
  var sway:float=0.
  if m!=null:
   var phase:float=m.gait-.27*i
   sway=.044*cos(phase)*m.weight+.078*m.intensity*sin(phase+game.elapsed*16.)
   angle+=m.facing*(.36*m.body.x+.18*m.detail.x+sway)
  var axis:Vector2=Vector2.UP.rotated(angle)
  var edge:Vector2=axis.orthogonal()*u*(.038 if king else .06)
  var radius:float=u*(.84+.04*sin(game.elapsed*2.+i)+sway)
  var base:Vector2=origin+axis*radius
  var tip:Vector2=base+axis*u*(.26 if king else (.19 if ice else .38))
  var root:Vector2=base-axis*u*.38
  canvas.draw_colored_polygon(PackedVector2Array([root,base-edge,tip,base+edge]),Color("261d28",opacity))
  canvas.draw_colored_polygon(PackedVector2Array([root,base-edge,tip]),Color(ink,.72*opacity))
  canvas.draw_line(base+edge,tip,Color(ink,opacity),1.2,true)
  if king:
   shine(tip,14,Color(ink,.48*opacity))
   diamond(tip,3,Color(WHITE,opacity))

func rival_step(mark:Vector4,id:int)->void:
 var at:Vector2=pos(mark.x,0)
 var strength:float=mark.w*(.29+Game.Gait.SWAY[Game.Tactics.model_id(id)].y*11.)
 var key:int=roundi(mark.x*100.)
 if climate()==Air.RAIN: atmosphere.footprint(self,at,mark.y)
 var element:int=Air.CLEAR
 if id in [12,13,14]: element=Air.ICE
 if id in [17,21,22]: element=Air.EMBERS
 if id==16: element=Air.GALE
 if element!=Air.CLEAR or weather_strength<1.:
  var amount:float=.62 if element!=Air.CLEAR else 1.-weather_strength
  atmosphere.kick(self,at,mark.y/.36,mark.z,key,strength*amount,element)
 if weather_strength>0.:
  atmosphere.kick(self,at,mark.y/.36,mark.z,key+7,strength*weather_strength,climate())

const STONE_SET:float=.26

static func defeat_age(seconds:float,duration:float)->float:
 # El primer tramo del sombreado petrifica sin desprender material.
 var hold:float=minf(.55,.31+duration*.04)
 if seconds<hold: return .105*minf(1.,seconds/STONE_SET)
 return lerpf(.105,ASH_END,inverse_lerp(hold,duration,seconds))

func monster(e:Dictionary,shift:float=0.,foe_index:int=0)->void:
 # La coreografía usa una escala común de 0 a 1.5 en todos los rangos.
 var forming:bool=e.hp>0 and e.arrival>0.
 var ash_age:float=1.5*Game.ash_progress(e) if e.hp<=0 else 0.
 if forming: ash_age=1.5*e.arrival/Game.ARRIVAL_SECONDS
 if ash_age>=1.5: return
 var p:=pos(e.x+shift,0)
 if p.x< -230 or p.x>1830: return
 var duration:float=Game.ash_duration(e) if e.hp<=0 else 0.
 var seconds:float=ash_age/1.5*duration
 var boss:bool=e.hp<=0 and Game.is_boss(e)
 var opacity:float=1.-smoothstep(.24,.81,ash_age*ASH_END/1.5)
 var id:int=Game.creature_id(e)
 var height:float=1. if id==Game.Tactics.RODENT else Game.ENEMY_HEIGHT[e.kind]
 if Game.Tactics.is_wolf(id): height=Game.wolf_mount(id)
 if e.hp<=0 or forming:
  var t:float=1.-ash_age/1.5 if forming else ash_age/1.5
  var state:=RivalMotion.State.ARRIVE if forming else RivalMotion.State.DEFEAT
  choreography.sample(id,state,e.move,t*(RivalMotion.FRAMES-1))
  var drift:Vector4=choreography.body
  var fading:Vector2=p+Vector2(e.side*drift.w,drift.y-e.lift)*u
  if not forming:
   var direction:float=e.get("hit_side",-e.side)
   var impact:float=1.-pow(1.-minf(1.,seconds/.13),3.)
   fading=p+Vector2(direction*.105*impact,-e.lift)*u
  if opacity>0.: shadow(p,opacity,e.lift,height/2.45)
  if id in [18,21]:
   var regalia:float=1.-smoothstep(.0,.47,ash_age) if forming else 1.-smoothstep(0.,STONE_SET,seconds)
   if regalia>0.: rival_regalia(e.kind,fading,height,regalia)
  var age:float=choreography.detail.z*ASH_END/1.5
  if not forming: age=defeat_age(seconds,duration)
  var flow:RivalMotion.Flow=e.get("_flow")
  var posed:bool=not forming and flow!=null and flow.id==Game.Tactics.model_id(id) and age<.82
  if forming and age<.82:
   choreography.solve(e,id,game.elapsed)
   choreography.turn_pose(e.side)
   var ink:Color=lighting(p)*creature_tint(id)
   for part:RivalRig in rival_parts(id,Cel.REST):
    part.pose(choreography)
    part.ash(self,fading+Vector2.UP*choreography.float_height*u,Vector2(e.side,1.)*height*u,ink,age,Game.GRADE[e.kind],true)
   posed=true
  elif posed:
   # La piedra conserva la postura del impacto.
   var recoil:float=.145*(1.-pow(1.-minf(1.,seconds/.16),3.))
   choreography.last_pose(flow,id,recoil)
   var ink:Color=RANK_COLORS[Game.BOSS_RANK if boss else Game.RANKS[Game.GRADE[e.kind]]]
   for part:RivalRig in rival_parts(id,Cel.REST):
    part.pose(choreography)
    part.ash(self,fading+Vector2.UP*(flow.altitude-e.lift)*u,Vector2(choreography.facing,1.)*height*u,ink,age,BOSS_ASH_BAND if boss else Game.GRADE[e.kind])
  if forming and t>.9: choreography.arriving(e,id,game.elapsed)
  pulverize(id,fading,e.side,age,Vector2.ZERO,posed,boss,not forming)
  return
 choreography.present(e,id,game.elapsed-float(e.get("pose_delay",0.)))
 var support:bool=vault_index>=0 and is_same(game.fx[vault_index].target,e)
 if support:
  var age:float=game.fx[vault_index].age
  var press:float=smoothstep(0.,.042,age)*(1.-smoothstep(Game.VAULT_HOLD_SECONDS,Game.VAULT_HOLD_SECONDS+.17,age))
  choreography.body.y+=.075*press
  choreography.detail.x+=.18*press
 var lift:float=e.lift+choreography.fall+choreography.float_height
 var veiling:bool=id==Game.Tactics.WIDOW and e.stun<=0. and (e.has("veil_wind") or (e.clock>=Game.CLAW_END and e.has("veil_target")) or e.get("veil_arrival",0.)>0.)
 var veil:float=RivalArt.veil_phase(e) if veiling else 1.
 if veiling:
  var gather:float=1.-absf(veil)
  choreography.body.x+=.12*gather
  choreography.body.y+=.043*gather
  lift+=.17*gather*gather
  opacity*=RivalArt.veil_opacity(veil)
 shadow(p,opacity,lift,height/2.45)
 if shift==0. and e.has("footfalls"):
  for mark:Vector4 in e.footfalls: rival_step(mark,id)
 var tone:Color=lighting(p)*creature_tint(id)
 tone=tone.lerp(Color(1.9,.94,.87),choreography.shock*.83)
 if e.get("white_time",0.)>0.: tone=Color(8.,8.,8.)
 var rig:RivalRig=draw_rival(e,id,p-Vector2(0,lift*u),height,tone,veil)
 if shift==0.:
  var center_local:Vector2=(soul_center(rig)+SOUL_ADJUST[id])*Vector2(choreography.facing,1.)*height
  e.soul_center=center_local+Vector2.UP*(lift-e.lift)
 if atmosphere.mode==Air.RAIN or atmosphere.mode==Air.SNOW:
  var skull:Vector2=rig.head_pose*Vector2(rig.upper.x,rig.upper.y-.085)
  if rig.guard_skin!=null: skull=rig.guard_skin.crown
  if rig.wolf_skin!=null: skull=rig.wolf_skin.crown
  if rig.roedor_skin!=null: skull=rig.roedor_skin.crown
  var top:=p-Vector2.DOWN*lift*u+skull*Vector2(choreography.facing,1.)*height*u
  var sheet:Texture2D=rig.roedor_skin.visible_sheet() if rig.roedor_skin!=null else rig.source
  if rig.guard_skin!=null: sheet=rig.guard_skin.art
  if rig.wolf_skin!=null: sheet=rig.wolf_skin.visible_sheet()
  if rig.turn_view!=null: sheet=rig.turn_view.art
  if not rival_masks.has(sheet):
   var mask:=BitMap.new()
   mask.create_from_image_alpha(sheet.get_image(),.5)
   rival_masks[sheet]=mask
  var region:=Rect2i(Procession.Atlas.POSES[id][1]) if Procession.Atlas.POSES.has(id) else Rect2i()
  rain_contact.creature(rig,rival_masks[sheet],Transform2D(0.,Vector2(choreography.facing,1.)*u*height,0.,p-Vector2(0.,lift*u)),region)
  atmosphere.actor_precipitation(top,height*u,16+foe_index,rain_contact)
 var stepping:bool=game.vaulting() and is_same(game.vault_foe,e)
 if stepping: vault_weight=smoothstep(0.,Game.VAULT_REACH_SECONDS,game.vault_elapsed())
 if support or stepping:
  var crown:Vector2=rig.head_pose*Vector2(rig.upper.x,rig.upper.y-.085)
  if rig.guard_skin!=null: crown=rig.guard_skin.crown
  if rig.wolf_skin!=null: crown=rig.wolf_skin.crown
  if rig.roedor_skin!=null: crown=rig.roedor_skin.crown
  vault_point=p-Vector2.DOWN*lift*u+crown*Vector2(choreography.facing,1.)*height*u
  # Apoyar el pie en el lado del hombro por el que entra el personaje.
  var entry_x:float=game.vault_start.x if stepping else game.fx[vault_index].takeoff_x
  var shoulder:float=clampf((entry_x-e.x)/height,-.19,.19)
  vault_point.x=lerpf(vault_point.x,p.x+shoulder*height*u,.78)
 if (game.panel.is_empty() or game.panel=="inventory") and e.clock>0. and e.clock<Game.CLAW_END and e.stun<=0.:
  RivalArt.attack(canvas,e,id,p,u,Game.CLAW_START,Game.CLAW_END,rig.stride,rig.head_pose)
 elif veiling and game.panel.is_empty():
  var other:float=e.veil_origin if veil>=0. else e.veil_target
  RivalArt.veil_step(canvas,e,p,u,game.local_height(other,e.x,0.))
 elif id==Game.Tactics.HOMUNCULUS and e.clock>=Game.CLAW_END and e.stun<=0.:
  RivalArt.settling_ground(canvas,e,p,u)

func rival_marker_anchor(e:Dictionary)->Vector2:
 return pos(e.x+marker_offset(Game.creature_id(e),e.side),e.lift)

func marker_offset(id:int,side:int)->float:
 # Keep the center stable when attacks extend the weapon beyond the body.
 if id>=Crypt.FIRST or id in [Game.Tactics.RODENT,Game.Tactics.WOLF,Game.Tactics.ELDER_WOLF]: return 0.
 var kind:int=id/3
 var cell:Rect2=idle_cell(id)
 var extra:int=extra_index(id)
 var row:int=ARMED_ROW[kind]*ARMED_POSES
 var pivot:float=DEMON_PIVOTS[0].x
 if extra>=0: pivot=FORM_PIVOTS[extra]
 elif row>=0: pivot=ARMED_FEET[row]
 var height:float=cell.size.y if extra>=0 or row>=0 else 396.
 return side*(cell.size.x*.5-pivot)*Game.ENEMY_HEIGHT[kind]/height

var target_soul:ColorRect
var target_material:ShaderMaterial
var target_foe:Dictionary={}
var target_start:float=0.

func _bind_target_soul()->void:
 if is_instance_valid(target_soul): return
 target_material=ShaderMaterial.new()
 target_material.shader=preload("res://scripts/target_soul.gdshader")
 target_soul=ColorRect.new()
 target_soul.name="Ascua"
 target_soul.mouse_filter=Control.MOUSE_FILTER_IGNORE
 target_soul.material=target_material
 target_soul.size=Vector2(72,72)
 target_soul.hide()
 add_child(target_soul)

# Corrección desde la referencia móvil hasta el centro del torso, en fracciones
# de la altura del modelo. Una fila por cada ocho entradas del bestiario.
const SOUL_ADJUST:Array[Vector2]=[
 Vector2(0,-.04),Vector2.ZERO,Vector2(-.07,-.04),Vector2(0,.04),Vector2(-.1,.03),Vector2(-.11,-.04),Vector2(-.02,0),Vector2(-.08,-.04),
 Vector2(-.08,-.08),Vector2(-.09,-.03),Vector2(-.09,-.03),Vector2(-.09,0),Vector2(-.14,-.07),Vector2(-.11,-.04),Vector2(-.04,.02),Vector2(-.04,-.03),
 Vector2(-.04,-.04),Vector2(-.01,-.02),Vector2(-.03,-.05),Vector2(-.02,-.01),Vector2(-.02,0),Vector2(-.04,0),Vector2(-.05,-.03),Vector2(-.01,-.01),
 Vector2(-.08,-.06),Vector2(-.09,-.06),Vector2(-.06,-.05),Vector2(-.13,-.04),Vector2(-.07,-.04),Vector2(-.07,-.02),Vector2(-.09,-.03),Vector2(-.14,-.06),
 Vector2(-.06,-.03),Vector2(-.05,-.03),Vector2(-.08,-.02),Vector2(-.04,-.01),Vector2(-.08,.02),Vector2(-.09,-.04),Vector2(-.05,-.03),Vector2(-.09,-.04),
 Vector2(-.15,-.04),Vector2(-.03,-.01),Vector2(-.06,-.01),Vector2(-.06,0),Vector2(-.06,-.02),Vector2(-.05,-.02),Vector2(-.07,-.02),Vector2(-.06,-.01),
 Vector2(-.07,-.03),Vector2(-.04,-.01),Vector2(-.06,-.02),Vector2(-.04,-.01),Vector2(-.05,-.01),Vector2(-.07,-.02),Vector2(-.07,-.04),Vector2(-.1,.03)
]

func soul_center(rig:RivalRig)->Vector2:
 if rig.wolf_skin!=null: return rig.wolf_skin.crown*Vector2(.6,.62)
 if rig.roedor_skin!=null: return rig.roedor_skin.crown*Vector2(.65,.55)
 if rig.homunculus_skin!=null: return rig.homunculus_skin.chest+Vector2.DOWN*.07
 if rig.guard_skin!=null: return rig.guard_skin.eye*Vector2(.55,.72)
 return rig.torso*Vector2(rig.upper.x*.45,-.59)

const TARGET_GROWTH:=.32

func soul_scale(id:int)->float:
 if id==Game.Tactics.RODENT: return 1.04
 if Game.Tactics.is_wolf(id): return 1.12*Game.Tactics.wolf_scale(id)
 return clampf(1.16+(.1*(Game.ENEMY_HEIGHT[id/3]-2.2)),1.1,1.24)

func rival_status(e:Dictionary,anchor:Vector2)->void:
 if not is_same(target_foe,e):
  target_foe=e
  target_start=clock
 var rank:String=Game.BOSS_RANK if Game.is_boss(e) else Game.rank_for(Game.creature_id(e))
 target_soul.color=RANK_COLORS[rank]
 target_soul.scale=Vector2.ONE*soul_scale(Game.creature_id(e))*(1.+TARGET_GROWTH)
 var offset:Vector2=e.get("soul_center",Vector2(0.,-Game.creature_height(e)*.5))
 target_soul.position=pos(e.x,e.lift)+offset*u-target_soul.size*target_soul.scale*.5
 target_material.set_shader_parameter(&"age",clock-target_start)
 target_material.set_shader_parameter(&"pulse_time",clock)
 target_soul.show()
 if Game.is_boss(e): return
 var opacity:float=game.lock_blend
 var at:Vector2=anchor-Vector2(0,u*(Game.creature_height(e)+.28))
 at.y=maxf(12.,at.y-27.+2.*(1.+sin(clock*4.2)))
 var label:String=tr(Game.CREATURES[Game.creature_id(e)][0]).to_upper()
 const NAME_SIZE:int=16
 var width:float=capitals.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,NAME_SIZE).x
 var start:=Vector2(clampf(at.x-width*.5,16.,1584.-width),at.y+32.).round()
 canvas.draw_string_outline(capitals,start,label,HORIZONTAL_ALIGNMENT_LEFT,-1,NAME_SIZE,4,Color(OBSIDIAN,.85*opacity))
 canvas.draw_string(capitals,start,label,HORIZONTAL_ALIGNMENT_LEFT,-1,NAME_SIZE,Color(IVORY.lerp(GOLD,.3),opacity))

# El rival se dibuja antes que el personaje y comparte el apoyo con el destello.
var vault_weight:float=0.
var vault_index:int=-1
var vault_point:Vector2=Vector2.ZERO
# Distancia entre el apoyo físico y la cabeza dibujada, en unidades del mundo.
var vault_offset:Vector2=Vector2.ZERO
# Celdas de MFU-Salto: aterrizar, flexionar y empujar.
const VAULT_POSES:Array[int]=[35,2,2,3]

func vault_flash(p: Vector2, t: float)->void:
 var spread: float = 1.0-pow(1.0-t,3.0)
 var fade: float = 1.0-smoothstep(0.08,1.0,t)
 var pearl: Color = Color(CombatFX.PEARL,fade)
 var radius: float = u*(0.14+0.58*spread)
 shine(p,u*0.68,Color(0.67,0.83,1.0,0.52*fade*fade))
 CombatFX.star(self,p,0.0,u*0.48*(1.0-t),u*0.05*fade,pearl)
 draw_set_transform(p,0.0,Vector2(1.0,0.25))
 draw_arc(Vector2.ZERO,radius,0.0,TAU,40,pearl,u*0.055*fade+0.6,true)
 draw_set_transform(Vector2.ZERO)
 for i: int in range(8):
  var angle: float = i*TAU/8.0
  var offset: Vector2 = Vector2(cos(angle),0.23*sin(angle))*radius
  offset.y-=u*spread*(0.12+0.13*(i%3))
  diamond(p+offset,u*0.045*fade,pearl)

var combat_feedback:=CombatFX.new()

func effects()->void:
 if game.fx.is_empty(): return
 for o:Dictionary in game.fx:
  if o.age<0 or absf(o.p.x-game.cam.x)>17.: continue
  var q:float=clampf(o.age/o.duration,0,1)
  # Fijar la chispa una vez, sobre la púa dibujada durante la pausa.
  if o.has("maul_source"):
   var source:Dictionary=o.maul_source
   var pose:RivalMotion.Flow=source.get("_flow")
   if pose!=null and pose.maul_contact.is_finite():
    var strike:Vector2=pose.maul_contact*Game.ENEMY_HEIGHT[source.kind]
    var at:float=source.x+strike.x*source.side
    var z:float=game.local_height(source.x,at,pose.altitude-strike.y)
    o.p=Vector2(at,maxf(game.y,z))
   o.erase("maul_source")
  var p:=pos(o.p.x,o.p.y)
  if o.kind==Game.Feedback.VAULT:
   vault_flash(vault_point,q)
   continue
  if o.kind in [Game.Feedback.PARRY,Game.Feedback.SHATTER,Game.Feedback.BLOCK,Game.Feedback.EVADE]:
   var ink:Color=o.color
   var shattered:bool=o.kind==Game.Feedback.SHATTER
   if o.age<.14 and o.kind!=Game.Feedback.PARRY:
    shine(p,u*.9,Color(ink,.64*(1.-smoothstep(.0,.14,o.age))))
   if shattered:
    combat_feedback.rupture(self,p,u,o.age,o.side)
   elif o.kind==Game.Feedback.PARRY:
    var source:int=o.get("deflected",-1)
    var glint:Color=RivalArt.MARK[source] if source>=0 else CombatFX.SILVER
    combat_feedback.deflection(self,p,u,o.age,o.side,o.value==1,glint)
   elif o.kind==Game.Feedback.BLOCK or o.get("fenced",false):
    combat_feedback.block(self,p,u,o.age,o.side,o.get("fenced",false))
   elif o.age<CombatFX.ROLL_TIME:
    combat_feedback.perfect_roll(self,p,pos(game.x,game.y+1.),u,o.age,o.side)
   if shattered or o.kind==Game.Feedback.BLOCK:
    var pos_text:Vector2=p-Vector2(0.,u*(.87+.39*q))
    middle(tr("Ruptura") if shattered else tr("Bloqueo"),pos_text,22,Color(ink,1.-q*q),true)
   continue
  if o.kind==Game.Feedback.PULSE:
   var color:=Color(o.color,1-q)
   draw_arc(p,u*smoothstep(0,1,q),0,TAU,50,color,2,true)
   for j:int in range(9):
    var ray:=Vector2.RIGHT.rotated(j*2.4)*u*(0.62+0.45*sin(j*87))
    draw_line(p+ray*q,p+ray*(0.46+0.76*q),color,2,true)
   continue
  var heal:bool=o.kind==Game.Feedback.HEAL
  var hurt:bool=o.kind==Game.Feedback.HURT
  var heavy:bool=o.get("heavy",false)
  var axis:Vector2=o.get("axis",Vector2(-o.side,.48))
  var direction:float=signf(axis.x)
  if hurt:
   if o.age<.24:
    var chest:Vector2=pos(game.x,game.y+SIZE[game.hero]*.56)
    CombatFX.wound(self,chest,u,o.age,axis,heavy)
   continue
  if heal:
   p=pos(game.x,game.y+1.)
   healing_light(p,q)
  elif o.get("echo",false):
   combat_feedback.echo(self,p,u,o.age,direction)
  else:
   var duration:float=.245 if heavy else .155
   if o.age<duration:
    var tint:Color=CombatFX.ICE if o.timed else CombatFX.SUN
    impact_light(p,o.age/duration,axis,tint,heavy)
    if not heavy and o.kind==Game.Feedback.HIT:
     light_cut_glint(p,axis,tint,o.age/duration)
  if not heal: continue
  var ease:float=1.-pow(1.-q,3.)
  var fade:float=1.-smoothstep(.59,1.,q)
  var at:=p+Vector2(direction*(.61+.22*ease+.21*o.lane),-.14-.61*ease+.32*o.lane)*u
  at.x=clampf(at.x,48.,1552.)
  at.y=maxf(42.,at.y)
  var size:int=24
  shine(at-Vector2(0,size*.35),42,Color(INK,.64*fade))
  middle(o.text,at+Vector2(0,2),size,Color(INK,fade),true)
  middle(o.text,at,size,Color(AQUA,fade),true)

func healing_light(p:Vector2,q:float)->void:
 var pulse_alpha:float=sin(q*PI)
 shine(p,u*.97,Color(JADE,.32*pulse_alpha))
 for i:int in range(12):
  var t:float=clampf((q-.028*i)/.69,0.,1.)
  if t<=0. or t>=1.: continue
  var alpha:float=sin(t*PI)
  var flank:float=1. if i%2==0 else -1.
  var offset:float=.29+.21*sin(i*3.7+t*2.)+.13*(1.-t)
  var tip:=p+Vector2(flank*offset,.92-t*(1.55+.45*cos(i*2.3)))*u
  var tail:=tip+Vector2(0,u*alpha*(.12+.05*(i%4)))
  wash(Rect2(tip-Vector2(.8,0),Vector2(1.6,tail.y-tip.y)),Color(AQUA,.75*alpha),Color(JADE,0))
  shine(tip,14.*alpha,Color(AQUA,.62*alpha))
  diamond(tip,(3.+i%3)*alpha,Color(PEARL,alpha))

func light_cut_glint(p:Vector2,axis:Vector2,tint:Color,t:float)->void:
 # El reflejo alcanza la punta del corte al apagarse el destello inicial.
 var fade:float=smoothstep(.04,.26,t)*(1.-smoothstep(.26,.9,t))
 if fade<=0.: return
 var reach:float=u*(.26+.85*(1.-(1.-t)**2))
 var tip:Vector2=p+axis*reach
 var normal:Vector2=axis.orthogonal()*u*.17*fade
 shine(tip,u*.31*fade,Color(tint,.65*fade))
 draw_line(tip-normal,tip+normal,Color(PEARL,fade),1.25,true)
 diamond(tip,3.2*fade,Color(PEARL,fade))
 var angle:float=axis.angle()
 draw_arc(p,reach,angle-.44*fade,angle+.44*fade,14,Color(tint,.72*fade),1.4,true)

func impact_light(p:Vector2,t:float,axis:Vector2,tint:Color,heavy:bool)->void:
 var reach:float=u*(1.34 if heavy else .79)
 var flash:float=1.-smoothstep(0.,.28,t)
 if flash>0.:
  shine(p,reach,Color(tint,.78*flash))
  CombatFX.star(self,p,axis.angle(),reach*.74*flash,6.*flash,Color(PEARL,flash))
 # La marca viaja con la hoja y se afina por ambos extremos.
 var fade:float=1.-smoothstep(.12,.77,t)
 if fade>0.:
  var mid:Vector2=p+axis*reach*(t-.11)
  var span:Vector2=axis*reach*(.54+.71*t)
  var edge:Vector2=axis.orthogonal()*(7. if heavy else 3.5)*fade
  draw_colored_polygon(PackedVector2Array([mid-span,mid-edge,mid+span,mid+edge]),Color(tint,fade))
  draw_line(mid-span*.7,mid+span,Color(PEARL,fade),1.6,true)
 for i:int in range(4 if heavy else 2):
  var ray:Vector2=axis.rotated(1.24*sin(i*4.3))
  if i%4==0: ray=-ray
  var distance_px:float=reach*(.95+.56*cos(i*2.8))
  var tip:Vector2=p+ray*distance_px*(.09+1.-(1.-t)**3)+Vector2.DOWN*reach*t*t*.62
  draw_line(tip-ray*distance_px*.28*(1.-t),tip,Color(tint,1.-t),2. if heavy else 1.4,true)
  diamond(tip,3.*(1.-t),Color(PEARL,1.-t))

const BRASS:=Color("ffffff48")
const BLOOD:=Color("af3942")
const JADE:=Color("739b86")

func rule(p:Vector2,length:float,col:Color)->void:
 var half:=Vector2(length/2,1.2)
 wash(Rect2(p-half,half),Color(col,0),col,false)
 wash(Rect2(p-Vector2(0,1.2),half),col,Color(col,0),false)

func marker(p:Vector2,kind:String,k:float=1.0)->void:
 canvas.draw_circle(p,8*k,Color("000000bc"))
 match kind:
  "player":
   var d:=Vector2(game.side,0)*k
   var normal:=Vector2(0,7)*k
   shine(p,21*k,Color("ffffff66"))
   canvas.draw_colored_polygon(PackedVector2Array([p+d*10,p-d*7+normal,p-d*4,p-d*7-normal]),PEARL)
  "merchant":
   canvas.draw_arc(p,7*k,0,TAU,32,UI_ACCENT,1.5,true)
   diamond(p,5*k,UI_ACCENT)
  "rival":
   for i:int in [-1,1]:
    var v:=Vector2(4*i,5)*k
    canvas.draw_line(p-v,p+v,Color("f38379"),2*k,true)
  "pin":
   canvas.draw_line(p,p-Vector2(0,14*k),UI_ACCENT,1.5,true)
   diamond(p-Vector2(0,15*k),7*k,UI_ACCENT)
  "resident":
   diamond(p,6*k,WHITE)

func grave_marker(at:Vector2,k:float)->void:
 var size:int=roundi(20.*k)
 draw_soul_flame(at+Vector2(.86,.43)*size,size,0.)

func minimap()->void:
 charts.compass(self)

const REFUGE_PLATE:=preload("res://art/mundo/refugio_ceniza/Capilla.png")
func refuge_plate()->Texture2D:
 return chapel.gallery.plate if chapel.gallery else REFUGE_PLATE

func atlas_point(x:float)->Vector2:
 return Vector2(game.atlas.screen_x(x),charts.AXIS_Y)

func atlas_caption(label:String,p:Vector2,size:int,tone:Color)->void:
 var width:=serif.get_string_size(label,0,-1,size).x
 var start:=Vector2(clampf(p.x-width/2,24,1576-width),p.y)
 canvas.draw_string_outline(serif,start,label,0,-1,size,5,Color("000000da"))
 canvas.draw_string(serif,start,label,0,-1,size,tone)

const MERCHANT_FACE:=Rect2(1495,80,196,196)
var map_face_points:=PackedVector2Array()
var map_face_uv:Array[PackedVector2Array]=[]

func resident_icon(id:int)->Texture2D:
 if id==Game.CAYN_SLOT: return CAYN_ICON
 return EVA_ICON if id==Game.EVA_SLOT else cast_art

func prepare_map_faces()->void:
 map_face_points=PackedVector2Array([Vector2(-17,-17),Vector2(17,-17),Vector2(17,9),Vector2(0,19),Vector2(-17,9)])
 map_face_uv.clear()
 for id:int in range(FACE.size()+1):
  var source:Rect2=MERCHANT_FACE if id==FACE.size() else FACE[id]
  if id==Game.CAYN_SLOT: source=Rect2(854,72,540,540)
  var texture_size:Vector2=resident_icon(id).get_size()
  var uv:=PackedVector2Array()
  for vertex:Vector2 in map_face_points:
   uv.append((source.get_center()+vertex*source.size/34.)/texture_size)
  map_face_uv.append(uv)

func map_face(point:Vector2,id:int,hover:float,offset:Vector2)->void:
 canvas.draw_set_transform(offset+point,0.,Vector2.ONE*(1.+.13*hover))
 shine(Vector2.ZERO,34,INK)
 canvas.draw_colored_polygon(map_face_points,Color.WHITE,map_face_uv[id],resident_icon(id))
 canvas.draw_polyline(PackedVector2Array([Vector2(-17,9),Vector2(0,19),Vector2(17,9)]),SILVER.lerp(PEARL,hover),1.5,true)
 canvas.draw_set_transform(offset)

func world_plan()->void:
 if game.tile or game.realm.global_view:
  charts.draw(self)
  return
 var g:=game
 var a:=g.atlas
 var plan:=Game.Atlas.PLAN
 var region:Dictionary=Game.Atlas.REGIONS[a.region]
 var offset:=g.atlas_offset()
 canvas.draw_set_transform(offset)
 var mouse:=get_viewport().get_mouse_position()-offset
 var keyboard:=g.realm.point_x
 if not g.realm.mouse_active: mouse=Vector2(-800,-800)
 var magnification:=a.zoom*Game.Atlas.PLATE_SCALE
 var origin:=Vector2(a.screen_x(a.bounds().x)-180*magnification,520*(1-magnification))
 var frame:=Rect2(-offset,FULL.size+offset*2.0)
 var plate:=Rect2(origin,FULL.size*magnification)
 # Extend the outermost painted pixels under the vignette beyond 16:9.
 var source:=Rect2((frame.position-origin)/plate.size,frame.size/plate.size)
 var forest:bool=a.region=="poniente"
 var map_art:Texture2D=RefugePassage.Valley.VISTAS[1] if forest else refuge_plate()
 var crop:=Rect2(source.position*map_art.get_size(),source.size*map_art.get_size())
 canvas.draw_texture_rect_region(map_art,frame,crop,Color("d3d4d7"),false,false)
 if not forest: charts.refuge(self,frame,crop,offset)
 wash(Rect2(frame.position,Vector2(frame.size.x,200+offset.y)),Color.BLACK,Color("00000000"))
 wash(Rect2(frame.position.x,580,frame.size.x,320+offset.y),Color("00000000"),Color.BLACK)
 if offset.x>0:
  var edge:=Vector2(offset.x+64,frame.size.y)
  wash(Rect2(frame.position,edge),Color.BLACK,Color("00000000"),false)
  wash(Rect2(Vector2(1536,frame.position.y),edge),Color("00000000"),Color.BLACK,false)
 wash(Rect2(frame.position,Vector2(frame.size.x,268.+offset.y)),Color("08080be8"),Color("08080b00"))
 menu_embers(false,true)
 charts.header(self,mouse)
 wash(Rect2(frame.position.x,270,frame.size.x,200),Color("07080d00"),Color("07080dc8"))
 wash(Rect2(frame.position.x,470,frame.size.x,frame.end.y-470.),Color("07080dc8"),Color("07080d99"))
 charts.local_title(self,region.name,a.bounds().y-a.bounds().x)
 charts.scale_axis(self)
 for area:Array in region.areas:
  var left:=maxf(plan.position.x,a.screen_x(area[0]))
  var right:=minf(plan.end.x,a.screen_x(area[1]))
  if right-left<155: continue
  var x:float=(left+right)*0.5
  var active:bool=g.x>=area[0] and g.x<area[1]+(0.01 if area[1]==a.bounds().y else 0.0)
  atlas_caption(tr(area[2]),Vector2(x,679),26,UI_ACCENT if active else PEARL)
  if active:
   rule(Vector2(x,700),164,UI_ACCENT)
   diamond(Vector2(x,699),5,UI_ACCENT)
 var sites:Array[Array]=[]
 if forest:
  sites.append([Game.Atlas.FOREST_GATE,"pin",tr(Game.Realm.Atlas.zone(2)[0]),-34])
  sites.append([Game.Atlas.WEST_EDGE,"pin",tr(Game.Atlas.REFUGE.name),-34])
 for i:int in range(Game.PEOPLE.size()):
  if forest: break
  if not g.resident_visible(i): continue
  var name_tag:String=tr(Game.NAMES[Game.CAYN_SPEAKER]) if i==Game.CAYN_SLOT else g.hero_name(i)
  sites.append([Game.PEOPLE[i],"resident",name_tag,-48,i])
 for e:Dictionary in g.foes:
  if not forest and e.hp>0: sites.append([e.x,"rival",tr(Game.CREATURES[Game.creature_id(e)][0]) if is_same(g.focus_enemy,e) else "",74])
 a.targets.clear()
 var destination:float=a.pins.get(a.region,INF)
 var pin_age:float=ui.age(&"destination",destination)
 var marked:=false
 if not forest: sites.append([Game.CAMP_X,"fire",tr("Hoguera"),-48])
 var hovered:=""
 var cursor:=atlas_point(clampf(a.world_x(mouse.x),a.bounds().x,a.bounds().y))
 for index:int in range(sites.size()):
  var site:Array=sites[index]
  var foot:=atlas_point(site[0])
  if foot.x<plan.position.x or foot.x>plan.end.x: continue
  var point:=foot+Vector2(0,site[3])
  var hot:=point.distance_to(mouse)<Game.Atlas.HIT_RADIUS
  var hover:float=ui.weight(index,hot)
  if hover>0.: shine(point,36.,Color(UI_ACCENT,.35*hover))
  a.targets[point]=site[0]
  if hot:
   hovered=site[2]
   cursor=foot
  if site[1]=="resident":
   map_face(point,site[4],hover,offset)
  elif site[1]=="rival":
   diamond(point,6,Color("f18d77"))
  else:
   charts.icon(self,"fire" if site[1]=="fire" else "road",point,28.,UI_ACCENT)
  if site[0]==destination:
   marked=true
   charts.icon(self,"pin",point-Vector2(0,33),22.,UI_ACCENT)
 if is_finite(destination) and not marked:
  var foot:=atlas_point(destination)
  if foot.x>=plan.position.x and foot.x<=plan.end.x:
   var point:=foot-Vector2(0,30+16.*(1.-smoothstep(0.,.19,pin_age)))
   canvas.draw_line(foot,point,UI_ACCENT,1.5,true)
   charts.icon(self,"pin",point,24.,UI_ACCENT)
   if point.distance_to(mouse)<Game.Atlas.HIT_RADIUS:
    hovered=tr("Destino")
    cursor=foot
 if a.on_plate(mouse) and not a.dragged:
  if hovered.is_empty():
   diamond(cursor,6,INK)
   diamond(cursor,4,PEARL)
  var distance:=absf(a.world_x(cursor.x)-g.x)
  var label:="%.1f m"%distance
  if not hovered.is_empty(): label=hovered+"    ·    "+label
  atlas_caption(label,cursor-Vector2(0,119 if marked and cursor.x==a.screen_x(destination) else 92),20,PEARL)
 if is_finite(keyboard):
  var key_at:=atlas_point(keyboard)
  var title:=tr("Claro de los faroles") if forest else tr("Armería") if keyboard==Game.MERCHANT else tr("Salida al valle")
  for site:Array in sites:
   if site[0]==keyboard:
    title=site[2]
    key_at.y+=site[3]
    break
  charts.highlight(self,key_at,25.)
  var caption:=Vector2(clampf(key_at.x,148.,1452.),key_at.y-68.)
  atlas_caption("%s    ·    %.1f m"%[title,absf(keyboard-g.x)],caption,21,UI_ACCENT)
 if not forest:
  for i:int in 4:
   var p:=Vector2(453+205*i,766)
   if i==2: diamond(p,6,Color("f18d77"))
   else: charts.icon(self,["fire","npc","","pin"][i],p,20.,SILVER)
   txt(tr(["Hoguera","Habitante","Rival","Destino"][i]),p+Vector2(20,6),17,WHITE,0,-1,true)
 charts.footer(self)

var meter_colors:PackedColorArray=PackedColorArray([Color.WHITE,Color.WHITE,Color.WHITE,Color.WHITE])

func blade_meter(p:Vector2,width:float,h:float,fill:float,color:Color,gradient:bool=false)->void:
 var length:=width*fill
 if length<0.35: return
 var bevel:=minf(h*0.84,length*0.5)
 var edge:=p+Vector2(length,0)
 var shape:=PackedVector2Array([p,edge,edge+Vector2(-bevel,h),p+Vector2(0,h)])
 if not gradient:
  canvas.draw_colored_polygon(shape,color)
  return
 var shade:Color=color.darkened(0.52)
 meter_colors[0]=shade
 meter_colors[1]=color
 meter_colors[2]=color.lerp(shade,bevel/length)
 meter_colors[3]=shade
 canvas.draw_polygon(shape,meter_colors)

var mfu_portrait_key:int=-1
var mfu_layers:Dictionary={}
var mfu_layer_keys:Dictionary={}

static func mfu_accent(a:Array)->Color:
 var base:=CreatorPortrait.hair_color(Game.HAIR,a[5])
 var tone:=CreatorPortrait.hair_color(Game.HAIR,a[33])
 if a[33]==Game.AUTO_STREAK:
  tone=base.darkened(.68) if a[34] else base.lightened(.55)
 return Color(tone,a[25]*(-.01 if a[34] else .01))

func mfu_colors(a:Array,world:bool,ink:ShaderMaterial=stage_ink)->void:
 var face:=Vector4(a[20],a[21],a[22],a[37] if a.size()>37 else 50)
 var limbs:=Vector4(a[16],a[17],a[18],a[19])
 var ear_size:float=(a[41]-50)*.02 if a.size()>41 and a[30]==0 else 0.
 var features:=Vector4(a[6],a[8],(a[38]-50)*.02 if a.size()>38 else 0.,ear_size)
 ink.set_shader_parameter(&"face_world" if world else &"face_menu",face*.02-Vector4.ONE)
 ink.set_shader_parameter(&"limbs_world" if world else &"limbs_menu",limbs*.02-Vector4.ONE)
 ink.set_shader_parameter(&"features_world" if world else &"features_menu",features)
 ink.set_shader_parameter(&"brows_world" if world else &"brows_menu",CreatorPortrait.hair_color(Game.HAIR,a[12]))
 ink.set_shader_parameter(&"root_world" if world else &"root_menu",a[43]*.01 if a.size()>43 else .28)
 ink.set_shader_parameter(&"accent_world" if world else &"accent_menu",mfu_accent(a))
 var skin:Color=Game.complexion(a)
 ink.set_shader_parameter(&"mfu_skin_world" if world else &"mfu_skin_menu",skin)
 ink.set_shader_parameter(&"mfu_iris_world" if world else &"mfu_iris_menu",CreatorPortrait.hair_color(Game.VALUES[7],a[7]))

func mfu_traits(data:Dictionary,mount_at:Transform2D,pose:int,index:int,tint:Color)->void:
 var a:Array=data.look
 if not (a[26] or a[30] or a[31] or a[9]): return
 var side:bool=pose!=MfuPose.FRONT and not (pose==MfuPose.TURN and index>=7 and index<=15)
 var hidden_mark:bool=side and a[9]!=0 and (mount_at.determinant()<0.)!=(a[35]==1)
 var slot:int=int(side)+2*int(creator_view)+4*int(hidden_mark)
 var key:int=hash(a)
 if mfu_layer_keys.get(slot,-1)!=key:
  var layer:Image=mfu_detail(a,side,hidden_mark)
  mfu_layers[slot]=ImageTexture.create_from_image(layer)
  mfu_layer_keys[slot]=key
 var anchor:Vector3=mfu_hair.HEAD[pose][index%mfu_hair.HEAD[pose].size()]
 var origin:=Vector2(anchor.x,anchor.y)
 var unit:float=.227 if side else .43
 var eye:=Vector2(15,4) if side else Vector2(0,20)
 var local:=Transform2D(deg_to_rad(anchor.z),origin)
 canvas.draw_set_transform_matrix(mount_at*local)
 canvas.draw_texture_rect(mfu_layers[slot],Rect2(eye-Lineage.ORIGIN*unit,Vector2(544,364)*unit),false,tint)

static func mfu_detail(a:Array,side:bool,hidden_mark:bool=false)->Image:
 var layer:Image=Lineage.render(a,side,1.,false,true)
 if not layer: layer=Image.create_empty(544,364,false,Image.FORMAT_RGBA8)
 if a[9] and not hidden_mark:
  var masks:Dictionary={}
  var mask:Image=mark_texture(a[9],masks).get_image()
  if mask.get_width()!=144: mask.resize(144,160,Image.INTERPOLATE_LANCZOS)
  var color:Color=CreatorPortrait.hair_color(Game.VALUES[23],a[23])
  if not side and a[35]: mask.flip_x()
  var offset:=Vector2i(-88,-70) if side else Vector2i(-132 if not a[35] else -12,-70)
  if a.size()>40:
   var target:=Vector2i((Vector2(mask.get_size())*(.65+.007*a[40])).round())
   offset+=(mask.get_size()-target)/2
   offset.y+=roundi((a[39]-50)*.45)
   if target!=mask.get_size(): mask.resize(target.x,target.y,Image.INTERPOLATE_LANCZOS)
  # Centrar el pigmento visible, sin contar el margen transparente del diseño.
  var center:=mask.get_used_rect().get_center()
  var pos:=offset+center
  offset.y+=clampi(pos.y,-58,61)-pos.y
  var span:int=clampi(68-maxi(0,pos.y)*2/3,25,68)
  var target_x:int=clampi(absi(pos.x),mini(39,span),span)*(-1 if not a[35] else 1)
  offset.x+=(clampi(pos.x,4,8) if side else target_x)-pos.x
  # Recortar solo la marca después del filtrado, dejando libres orejas y cuernos.
  for y:int in mask.get_height():
   var height:int=y+offset.y
   var width:int=mini(70,mini(83-height*2/3,97-height))
   var left:int=-21 if side else -width
   var right:int=mini(24,111-height) if side else width
   for x:int in mask.get_width():
    var alpha:float=mask.get_pixel(x,y).a
    if alpha==0.: continue
    var u:int=x+offset.x
    if height < -76 or height>94 or u<left or u>right: alpha=0.
    mask.set_pixel(x,y,Color(color,alpha*a[24]*.01))
  layer.blend_rect(mask,Rect2i(Vector2i.ZERO,mask.get_size()),Vector2i(Lineage.ORIGIN)+offset)
 return layer

var mfu_portrait_texture:Texture2D

func current_mfu_portrait()->Texture2D:
 var key:int=hash(game.profile)
 if key!=mfu_portrait_key:
  mfu_portrait_texture=ImageTexture.create_from_image(mfu_portrait(game.profile.get("mfu_hair",0),appearance()[5],appearance()))
  mfu_portrait_key=key
 return mfu_portrait_texture

static func mfu_portrait(style:int,dye_index:int,a:Array=[])->Image:
 var views:Texture2D=preload("res://art/MFU/MFU_Alma.res")
 var face:=Image.create_empty(224,224,false,Image.FORMAT_RGBA8)
 face.blit_rect(views.get_image(),Rect2i(54,0,224,200),Vector2i(0,20))
 if not a.is_empty():
  var skin:Color=Game.complexion(a)/Color(Game.MFU_SKIN)
  var iris:Color=CreatorPortrait.hair_color(Game.VALUES[7],a[7])
  for y:int in 224:
   for x:int in 224:
    var c:Color=face.get_pixel(x,y)
    if c.a==0.: continue
    var warm:float=smoothstep(.008,.045,c.r-c.g)*smoothstep(.0,.04,c.g-c.b)*smoothstep(.32,.68,c.r)
    var dyed:Color=c.lerp(c*skin,warm)
    face.set_pixel(x,y,Color(dyed.lerp(iris*(c.g/.78),smoothstep(.04,.18,minf(c.b,c.g)-c.r)),c.a))
 if style>0 and style<Game.MFU_HAIR_COUNT:
  var dye:Color=CreatorPortrait.hair_color(Game.HAIR,dye_index)
  var accent:=mfu_accent(a) if not a.is_empty() else Color.TRANSPARENT
  var locks:=Image.create_empty(224,224,false,Image.FORMAT_RGBA8)
  const Fringe=preload("res://scripts/mfu_fringe.gd")
  var fringe:Image=Fringe.image(style,1.1)
  var bounds:=fringe.get_used_rect()
  var coverage:float=a[43]*.01 if a.size()>43 else .28
  var blend:float=minf(.08,minf(coverage,1.-coverage))
  var origin:=Vector2i(112,88)+Vector2i(Fringe.AREA.position*1.1)
  for y:int in mini(224-origin.y,fringe.get_height()):
   for x:int in fringe.get_width():
    var strand:Color=fringe.get_pixel(x,y)
    if strand.a==0. or y+origin.y<0: continue
    var value:float=.299*strand.r+.587*strand.g+.114*strand.b
    var weight:float=smoothstep(.16,.42,value)
    if accent.a<0.:
     var depth:float=(y+.5-bounds.position.y)/maxi(1,bounds.size.y)
     weight=1.-smoothstep(coverage-blend,coverage+blend,depth) if blend>0. else coverage
    var tone:=dye.lerp(Color(accent,1.),absf(accent.a)*weight)
    var shadow:=Color(.026,.019,.045).lerp(tone*.43,smoothstep(.03,.12,value))
    var base:=shadow.lerp(tone,smoothstep(.12,.25,value))
    var light:=tone.lerp(Color(.97,.96,1.),.62)
    locks.set_pixel(x+origin.x,y+origin.y,Color(base.lerp(light,smoothstep(.27,.72,value)),strand.a))
  face.blend_rect(locks,Rect2i(0,0,224,224),Vector2i.ZERO)
 if not a.is_empty() and (a[26] or a[30] or a[31] or a[9]):
  var traits:Image=mfu_detail(a,false)
  traits.resize(256,171,Image.INTERPOLATE_LANCZOS)
  face.blend_rect(traits,Rect2i(0,0,256,171),Vector2i(-35,-1))
 for y:int in range(171,224):
  for x:int in 224:
   var pixel:Color=face.get_pixel(x,y)
   face.set_pixel(x,y,Color(pixel,pixel.a*(1.-smoothstep(171.,219.,y))))
 face.generate_mipmaps()
 return face

func hud_portrait(center_at:Vector2,tint:Color,origin_at:Vector2)->void:
 var id:=game.hero
 if game.playing_beta():
  draw_texture_rect(current_mfu_portrait(),Rect2(center_at-Vector2(40,39),Vector2.ONE*80.),false,tint)
  return
 if hud_face.visible:
  # Align the eye midpoint with the HUD anchor, retaining the collar fade.
  hud_face.position=origin_at+center_at-Vector2(415,456)*.11
  hud_face.modulate=tint
  hud_face.modulate.a*=1.-smoothstep(0.,.45,game.remaining("death_reveal"))
  return
 var tex:Texture2D=EVA_ICON if id==1 else cast_art
 var src:Rect2=FACE[id]
 if id==0 and (game.female or not game.profile.is_empty()):
  var key:=Vector3i(int(game.female),0,0)
  if not bound_sets.has(Vector2i(key.x,0)): bind_skin(game.female,false)
  var head:=face_layer(key,appearance())
  tex=head[0]
  var offset:Vector2=Vector2(294 if game.female else 350,0)-head[1].position
  src=Rect2(offset*head[3],Vector2.ONE*284*head[3])
 var size:=Vector2.ONE*80
 if id==1:
  var origin:Vector2=center_at-size*0.5
  var region:=Rect2(813,148,600,660)
  var uv_start:Vector2=region.position/tex.get_size()
  var uv_span:Vector2=region.size/tex.get_size()
  var clear:=Color(tint,0.0)
  for band:int in range(2):
   var top:float=0.0 if band==0 else 0.75
   var bottom:float=0.75 if band==0 else 1.0
   var points:=PackedVector2Array()
   var uvs:=PackedVector2Array()
   for corner:Vector2 in [Vector2(0,top),Vector2(1,top),Vector2(1,bottom),Vector2(0,bottom)]:
    points.append(origin+corner*Vector2(80,88))
    uvs.append(uv_start+corner*uv_span)
   var edge:Color=tint if band==0 else clear
   draw_polygon(points,PackedColorArray([tint,tint,edge,edge]),uvs,tex)
  return
 draw_texture_rect_region(tex,Rect2(center_at-size*0.5,size),src,tint)

const VITAL_ROW_POINTS:float=170.0
const HUD_ROW_WIDTH:float=350.0
const BAG_ROW_WIDTH:float=267.0

static func vital_tip(at:Vector2,points:float,unit:float,step:float)->Vector2:
 if points>VITAL_ROW_POINTS:
  return at+Vector2((points-VITAL_ROW_POINTS)*unit,step)
 return at+Vector2(points*unit,0.)

func draw_vital_rows(at:Vector2,capacity:float,fill:float,trail:float,unit:float,height:float,step:float,ink:Color,echo:Color,hud:bool,health:bool)->Vector2:
 var current:float=capacity*fill
 var delayed:float=capacity*trail
 for row:int in range(2 if capacity>VITAL_ROW_POINTS else 1):
  var start:float=row*VITAL_ROW_POINTS
  var count:float=minf(capacity-start,VITAL_ROW_POINTS)
  var pos:Vector2=at+Vector2(0,row*step)
  var width:float=count*unit
  if hud:
   blade_meter(pos,width,height,1.,Color("080e0c"))
  elif health:
   blade_meter(pos-Vector2(1,2),width+6,height+4,1.,Color("080e0c"))
  else:
   blade_meter(pos-Vector2(1,0),width+5,height+1,1.,Color("080e0c"))
  blade_meter(pos,width,height,clampf((delayed-start)/count,0.,1.),echo)
  blade_meter(pos,width,height,clampf((current-start)/count,0.,1.),ink,hud)
 return vital_tip(at,current,unit,step)+Vector2(0,(height-1.)*.5)

func draw_parry_meter(base:Vector2,width:float)->void:
 var progress:float=game.parry_progress()
 var fade:float=smoothstep(0.,Game.PARRY_FADE,game.remaining("parry_meter"))
 var ready:bool=game.remaining("parry_cd")<=Game.PARRY_EPSILON
 var queued:bool=game.remaining("parry_buffer")>0.
 var tip:Vector2=base+Vector2.RIGHT*width*progress
 var end:Vector2=base+Vector2.RIGHT*width
 var blue:Color=Color("559cda").lerp(AQUA,progress*progress)
 canvas.draw_line(base,end,Color(Color("080e0c"),.9*fade),4.,true)
 canvas.draw_line(base,end,Color(blue,.24*fade),2.,true)
 if progress>0.:
  canvas.draw_line(base,tip,Color(blue,fade),2.,true)
 canvas.draw_line(end+Vector2.UP*2.,end+Vector2.DOWN*2.,Color(PEARL,fade*(1. if queued else .48)),1.5,true)
 if queued: shine(end,9.,Color(AQUA,.75*fade))
 shine(tip,14. if ready else 7.,Color(blue,fade))
 canvas.draw_circle(tip,2. if ready else 1.4,Color(PEARL,fade),true,-1.,true)

func vital_bars(hp:Vector2,beat:float,kick:float,hud:bool=false)->void:
 var v:=vitals
 var t:=v.time
 var life_max:float=game.max_life
 var energy_max:float=game.effect(4)
 var unit:float=(HUD_ROW_WIDTH if hud else BAG_ROW_WIDTH)/VITAL_ROW_POINTS
 var double_hp:bool=life_max>VITAL_ROW_POINTS
 var double_energy:bool=energy_max>VITAL_ROW_POINTS
 var height:float=7. if hud else 11.
 var energy_height:float=5.
 var energy:Vector2=hp+Vector2(0,14 if hud else 17)
 if double_hp:
  height=5. if hud else 7.
  if not hud: energy.y+=7.
 if double_energy and hud: energy_height=4.
 var hp_step:float=7. if hud else 12.
 var en_step:float=6. if hud else 7.
 var ruby:Color=Color("c5555c") if hud else Color("e95062")
 ruby=ruby.lerp(Color("ff975c"),beat)
 var jade:=Color("7be1ca")
 var stamina_color:Color=Color("74bba9") if hud else jade
 var hp_tip:Vector2=draw_vital_rows(hp,life_max,v.hp,v.trail,unit,height,hp_step,ruby.lerp(Color("efece3"),kick),Color("eb885a"),hud,true)
 var en_tip:Vector2=draw_vital_rows(energy,energy_max,v.stamina,v.echo,unit,energy_height,en_step,stamina_color.lerp(Color("efece3"),v.recharge),Color("cf9d5a"),hud,false)
 if hud and game.remaining("parry_meter")>0.:
  draw_parry_meter(energy+Vector2(0,12 if double_energy else 10),minf(energy_max,VITAL_ROW_POINTS)*unit)
 if v.heal>0:
  var sweep:float=(1.-v.heal)*life_max
  if sweep<life_max*v.hp:
   var point:Vector2=vital_tip(hp,sweep,unit,hp_step)
   var row_start:float=VITAL_ROW_POINTS if sweep>VITAL_ROW_POINTS else 0.
   var row_fill:float=minf(VITAL_ROW_POINTS,life_max*v.hp-row_start)
   var end_x:float=minf(hp.x+unit*row_fill,point.x+8.)
   canvas.draw_line(point+Vector2(0,height-1),Vector2(end_x,point.y),Color(Color("efece3"),v.heal),3,true)
   shine(point+Vector2(0,(height-1.)*.5),22,Color(jade,v.heal*0.8))
 # Fragment trails radiate on impact and drift upward on recovery.
 for effect:int in range(3):
  var power:float=[v.hit,v.heal,maxf(v.spend,v.recharge)][effect]
  if power<=0: continue
  var origin:=en_tip if effect==2 else hp_tip
  var color:Color=[Color("ffac8c"),jade,Color("f5f5f5")][effect]
  for i:int in range(10):
   var age:=1-power
   var ray:=Vector2.from_angle(i*2.4)
   var end:=origin+ray*age*(16+i*3)
   if effect==1: end=origin+Vector2(-i*11+4*sin(i+t*5),-age*(24+i*3))
   if effect==1: diamond(end,3*power,Color(color,power))
   else: canvas.draw_line(end,end-ray*(3+8*power),Color(color,power),1.5,true)

var soul_target:int=-1
var soul_start:int=0
var soul_display:int=0
var soul_progress:float=1.0
var soul_gain:int=0
var gain_age:float=0.
const GAIN_SECONDS:=1.38

func advance_souls(delta:float)->void:
 if soul_target<0:
  soul_target=game.souls
  soul_display=soul_target
 if soul_gain>0:
  gain_age+=delta
  if gain_age>=GAIN_SECONDS: soul_gain=0
 if soul_target!=game.souls:
  var amount:int=game.souls-soul_target
  soul_gain=soul_gain+amount if amount>0 else 0
  gain_age=0.
  soul_start=soul_display
  soul_target=game.souls
  soul_progress=0.0
 if soul_progress>=1.0: return
 soul_progress=move_toward(soul_progress,1.0,delta/0.75)
 soul_display=soul_target if soul_progress==1.0 else roundi(lerpf(soul_start,soul_target,smoothstep(0.0,1.0,soul_progress)))

const SOUL_FLAME:=preload("res://art/LlamaAlma.svg")

func draw_soul_flame(at:Vector2,size:int,flare:float)->void:
 var pulse:float=.5+.32*sin(clock*3.6)+.18*sin(clock*8.7)
 var center:=at-Vector2(.86,.43)*size
 var height:float=size*(1.22+.09*pulse+.12*flare)
 var dim:=Vector2(size*.85,height)
 var foot:=center+Vector2(0,size*.62)
 shine(center,size*1.35,Color("100e0cd0"))
 shine(center,size*(1.05+.28*pulse+.38*flare),Color(Color.WHITE,.28+.21*pulse+.31*flare))
 canvas.draw_texture_rect(SOUL_FLAME,Rect2(foot-Vector2(dim.x*.5,height),dim),false)

func draw_souls()->void:
 const BASE:=Vector2(64,69)
 const SIZE_PX:=16
 var flare:float=sin(PI*soul_progress) if soul_gain>0 else 0.
 var value:String=str(soul_display)
 var edge:float=BASE.x+ceilf(soul_digits.get_string_size(value,0,-1,SIZE_PX).x)
 draw_texture_rect(glow,Rect2(8,BASE.y-32.,edge+28.,52),false,Color("030304d0"))
 draw_soul_flame(BASE-Vector2(0,1),15,flare)
 soul_text(BASE,value,SIZE_PX,Color("e8e8e8").lerp(Color.WHITE,flare))
 if soul_gain<=0: return
 var sweep:=Vector2(lerpf(BASE.x,edge,soul_progress),BASE.y+1.)
 shine(sweep,12.,Color(Color.WHITE,.27*flare))
 draw_soul_gain(Vector2(edge+12.,BASE.y),SIZE_PX,flare)

func soul_text(at:Vector2,value:String,size:int,tint:Color)->void:
 canvas.draw_string(soul_digits,at+Vector2(0,1.3),value,0,-1,size,Color("0c0806",.95*tint.a))
 canvas.draw_string(soul_digits,at,value,0,-1,size,tint)

func draw_soul_gain(at:Vector2,size:int,flare:float,right_aligned:bool=false)->void:
 var rise:float=1.-pow(1.-smoothstep(.0,.32,gain_age),2.)
 var fade:float=smoothstep(.0,.09,gain_age)*(1.-smoothstep(.92,GAIN_SECONDS,gain_age))
 var gain:String="+"+str(soul_gain)
 var width:float=soul_digits.get_string_size(gain,0,-1,size).x
 if right_aligned: at.x-=width
 at.y+=10.-12.*rise-6.*(1.-fade)
 shine(at+Vector2(width*.5,-6),39.,Color("110e09",.84*fade))
 shine(at+Vector2(width*.5,-6),32.,Color(Color.WHITE,.24*flare*fade))
 soul_text(at,gain,size,Color("ffe5b6",fade))

func critical_edges(critical:float,beat:float)->void:
 var extra:Vector2=game.atlas_offset()
 var width:float=(1600.+extra.x*2.)*(.105+.045*beat)
 var height:float=900.+extra.y*2.
 var red:=Color("a82837",.13*critical+.23*beat)
 var clear:=Color(red,0.)
 wash(Rect2(-extra.x,-extra.y,width,height),red,clear,false)
 wash(Rect2(1600.+extra.x-width,-extra.y,width,height),clear,red,false)

const HUD_NAME_WIDTH:float=300.
const FLASK_MARGIN:float=12.
var hud_name:String=""
var hud_label:String=""
var hud_name_size:int=17
var hud_label_width:float=0.

func fit_hud_name(value:String)->void:
 hud_name=value
 hud_label=value
 hud_name_size=17
 while hud_name_size>15 and serif.get_string_size(value,0,-1,hud_name_size).x>HUD_NAME_WIDTH:
  hud_name_size-=1
 if serif.get_string_size(value,0,-1,hud_name_size).x>HUD_NAME_WIDTH:
  var length:int=value.length()
  while length>0:
   length-=1
   hud_label=value.left(length)+"…"
   if serif.get_string_size(hud_label,0,-1,hud_name_size).x<=HUD_NAME_WIDTH: break
 hud_label_width=serif.get_string_size(hud_label,0,-1,hud_name_size).x

func vital_shake(kick:float)->Vector2:
 return Vector2(sin(vitals.time*81)*5,cos(vitals.time*63)*3)*kick

func draw_vitals(beat:float)->void:
 var v:=vitals
 var t:=v.time
 var kick:=v.hit*v.hit*v.hit
 var hud_origin:Vector2=Vector2(74,26)+vital_shake(kick)
 draw_set_transform(hud_origin,0,Vector2.ONE)
 var hp:=Vector2(44,30)
 draw_texture_rect(glow,Rect2(-92,-38,554,155),false,Color("000000db"))
 var hero_label:String=game.hero_name(game.hero)
 if hero_label!=hud_name: fit_hud_name(hero_label)
 draw_string_outline(serif,Vector2(44,17),hud_label,0,HUD_NAME_WIDTH,hud_name_size,3,Color("000000a8"))
 txt(hud_label,Vector2(44,17),hud_name_size,WHITE,0,HUD_NAME_WIDTH,true)
 var flask_count:int=maxi(game.drink_capacity,game.drinks)
 var row_width:float=HUD_ROW_WIDTH*minf(game.max_life,VITAL_ROW_POINTS)/VITAL_ROW_POINTS
 var first_x:float=hp.x+maxf(hud_label_width+FLASK_MARGIN+8.,row_width-8.-(flask_count-1)*18.)
 for i:int in range(flask_count):
  var loc:=Vector2(first_x+i*18,10)
  var full:=i<game.drinks
  var pulse:=0.5+0.5*sin(t*2.7-i*0.65)
  if full: shine(loc,13.+pulse*4.,Color(Color("dbbf90"),.38+.22*pulse))
  draw_flask(Rect2(loc-Vector2(8,10.4),Vector2(16,20.8)),0. if full else 1.,WHITE if full else Color("93908ccc"))
  if full: diamond(loc+Vector2(-1.,-2.-5.*pulse),1.+pulse,Color(PEARL,.85*pulse))
 vital_bars(hp,beat,kick,true)
 var face_center:=Vector2(-7,24 if game.hero==1 else 30)
 var flash:=maxf(v.parry,v.heal)
 var tint:=Color.WHITE.lerp(Color("ff908c"),kick+0.18*beat).lerp(Color("acffeb"),flash*0.42)
 if flash>0 or beat>0:
  shine(face_center,54,Color(Color("7be1ca") if flash>0 else Color("e95062").lerp(Color("ff975c"),beat),0.45*maxf(flash,beat)))
 hud_portrait(face_center,tint,hud_origin)
 draw_souls()
 if v.demo>=0: txt(tr("F6   ·   PRUEBA"),Vector2(244,84),13,UI_ACCENT)
 draw_set_transform(Vector2.ZERO)

const PHASE_METALS: Array[Color] = [
 Color("e6ad7c"), GOLD, UI_ACCENT, Color("db8566"), Color("c2cedf")
]

func phase_enamel(phase: int)->Color:
 return OBSIDIAN.lerp(Color(SKY_TONES[phase],1.0),0.29)

func phase_panel(bounds:Rect2)->void:
 var center:Vector2=bounds.get_center()
 var half:Vector2=Vector2(bounds.size.x*.5,bounds.size.y)
 var shade:Color=Color(OBSIDIAN,.63)
 var clear:Color=Color(OBSIDIAN,0.)
 wash(Rect2(bounds.position,half),clear,shade,false)
 wash(Rect2(Vector2(center.x,bounds.position.y),half),shade,clear,false)
 for edge:float in [bounds.position.y,bounds.end.y]:
  rule(Vector2(center.x,edge),bounds.size.x,Color(GOLD,.58))

func phase_icon(p:Vector2,phase:int,lift:float)->void:
 var metal:Color=PHASE_METALS[phase]
 var ink:Color=metal.lerp(IVORY,.22*lift)
 shine(p,37.,Color(metal,.08+lift*(.22+.04*sin(clock*2.4))))
 phase_engraving(p,phase,ink,phase_enamel(phase))

func phase_engraving(p: Vector2, phase: int, ink: Color, enamel: Color)->void:
 match phase:
  0:
   var dawn: Vector2 = p+Vector2(0,5)
   canvas.draw_arc(dawn,7.0,PI,TAU,24,ink,2.0,true)
   for i: int in range(-2,3):
    var beam: Vector2 = Vector2.UP.rotated(i*PI/6.0)
    canvas.draw_line(dawn+beam*10.0,dawn+beam*(18.0-2.5*absf(i)),ink,1.5,true)
   diamond(p+Vector2(0,2),3.0,ink)
   rule(dawn,34,ink)
   rule(dawn+Vector2(0,4),19,Color(ink,0.75))
  1,2:
   var eclipse: bool = phase==2
   var radius: float = 9.0 if eclipse else 6.0
   canvas.draw_circle(p,radius,ink,true,-1,true)
   if eclipse:
    canvas.draw_circle(p+Vector2(0,-0.8),7.3,enamel,true,-1,true)
    diamond(p+Vector2(0,8),3.4,IVORY)
   else:
    canvas.draw_arc(p,8.5,0.0,TAU,36,Color(ink,0.65),1.0,true)
   var count: int = 16 if eclipse else 8
   for i: int in range(count):
    var ray: Vector2 = Vector2.UP.rotated(i*TAU/count)
    var length: float = 16.5 if i%2==0 else 13.0
    canvas.draw_line(p+ray*10.5,p+ray*length,ink,1.3 if eclipse else 1.7,true)
  3:
   var dusk: Vector2 = p+Vector2(0,-3)
   canvas.draw_circle(dusk,9.0,ink,true,-1,true)
   for i: int in range(3):
    var horizon: Vector2 = dusk+Vector2(0,i*3)
    rule(horizon,33-i*4,ink)
    canvas.draw_line(horizon-Vector2(9,0),horizon+Vector2(9,0),enamel,1.4,true)
   diamond(p+Vector2(0,11),3.5,ink)
  4:
   canvas.draw_circle(p+Vector2(-2,1),11.5,ink,true,-1,true)
   canvas.draw_circle(p+Vector2(3,-3),11.0,enamel,true,-1,true)
   diamond(p+Vector2(5,-5),5.0,IVORY)
   diamond(p+Vector2(12,1),2.0,ink)
   diamond(p+Vector2(-2,-11),1.8,ink)

func phase_symbol(p:Vector2,phase:int,ink:Color)->void:
 if phase==4:
  canvas.draw_arc(p,11,0.45,4.27,32,ink,2,true)
  canvas.draw_arc(p+Vector2(6,-5),10.7,1.19,3.65,24,ink,1.6,true)
  diamond(p+Vector2(7,-7),3,WHITE)
  diamond(p+Vector2(13,-2),1.6,ink)
  return
 var low:bool=phase==0 or phase==3
 var sun:Vector2=p+Vector2(0,4 if low else 0)
 var radius:float=8 if phase==2 else 6
 canvas.draw_arc(sun,radius,PI if low else 0.0,TAU,32,ink,1.8,true)
 if phase==2: canvas.draw_circle(sun,5,ink,true,-1,true)
 for i:int in range(1 if low else 0,8 if low else 16,1 if phase==2 or low else 2):
  var ray:Vector2=Vector2.LEFT.rotated(i*PI/8)
  canvas.draw_line(sun+ray*(radius+3),sun+ray*(16 if i%2==0 else 13),ink,1.5,true)
 if low:
  canvas.draw_line(sun-Vector2(15,0),sun+Vector2(15,0),ink,1.5,true)
  var tip:Vector2=p+Vector2(0,7 if phase==0 else 14)
  for side:int in [-1,1]:
   canvas.draw_line(tip,tip+Vector2(side*5,5 if phase==0 else -5),ink,1.6,true)

const SKY_TONES: Array[Color] = [Color("604037bf"),Color("354553bf"),Color("655136bf"),Color("512c32bf"),Color("151d36bf")]

func seconds_to_phase(upcoming:int)->int:
 var minutes:float=fposmod(Game.PHASE_STARTS[upcoming]-game.day_minutes(),Game.DAY_LENGTH)
 return ceili(minutes*Game.SECONDS_PER_WORLD_MINUTE)

func day_clock(center:Vector2)->void:
 var phase:int=game.day_phase()
 var upcoming:int=(phase+1)%Game.PHASE_STARTS.size()
 var current_at:Vector2=center-Vector2(83,0)
 var next_at:Vector2=center+Vector2(83,0)
 shine(center,98.,Color(OBSIDIAN,.76))
 shine(current_at,56.,Color(OBSIDIAN,.82))
 shine(next_at,52.,Color(OBSIDIAN,.72))
 canvas.draw_set_transform(current_at,0,Vector2.ONE*.9)
 phase_symbol(Vector2.ZERO,phase,PHASE_METALS[phase].lerp(WHITE,.28))
 canvas.draw_set_transform(next_at,0,Vector2.ONE*.9)
 phase_symbol(Vector2.ZERO,upcoming,Color(PHASE_METALS[upcoming],.84))
 canvas.draw_set_transform(Vector2.ZERO)
 var start:Vector2=center-Vector2(55,0)
 var end:Vector2=start+Vector2(110,0)
 var progress:float=game.phase_progress(phase)
 var tip:Vector2=start.lerp(end,progress)
 canvas.draw_line(start,end,Color(SILVER,.48),1.4,true)
 blade_meter(start-Vector2(0,1.5),end.x-start.x,3.,progress,UI_ACCENT,true)
 var pulse:float=.5+.5*sin(clock*4.)
 shine(tip,11.+4.*pulse,Color(UI_ACCENT,.55+.25*pulse))
 if tip.x-start.x>=5.:
  canvas.draw_line(tip+Vector2(-2.5,1.5),tip-Vector2(0,1.5),Color(WHITE,.65+.35*pulse),1.5,true)
 diamond(tip,4.,WHITE)
 for side:int in [-1,1]:
  canvas.draw_line(end+Vector2(-5,side*4),end,UI_ACCENT,1.6,true)

func heavy_charge()->void:
 var amount:float=game.charge_ratio
 if amount<=0.: return
 var phase:float=game.phase()
 var release:float=smoothstep(Game.CHARGE_POSE,Duel.impact(true),phase)
 if release>=1.: return
 var height:float=SIZE[game.hero]
 if game.hero==0: height*=appearance()[13]/175.
 var center_at:Vector2=pos(game.x,game.y+height+.18).clamp(Vector2(50,102),Vector2(1550,880))
 var start:=center_at-Vector2(35,1.5)
 var tip:Vector2=center_at+Vector2.RIGHT*(70.*amount-35.)
 var opacity:float=1.-release
 var power:float=amount*amount
 var flash:float=opacity if amount>=1. else 0.
 var ink:Color=STAMINA_GOLD.lerp(WHITE,flash)
 draw_rect(Rect2(start-Vector2.ONE,Vector2(72,5)),Color("080e0c",opacity))
 draw_rect(Rect2(start,Vector2(70.*amount,3)),Color(ink,opacity))
 shine(tip,7.+12.*power+12.*flash,Color(ink,opacity*(.45+.5*power)))
 diamond(tip,1.8+1.6*power+3.*flash,Color(WHITE,opacity))
 # Las chispas confluyen en el extremo de la barra y se abren al descargar.
 for i:int in range(6):
  var angle:float=i*TAU/6.+amount*.8
  var axis:Vector2=Vector2.from_angle(angle)*Vector2(1.45,.72)
  var radius:float=3.+(1.-amount)*(23.+6.*(i%3))+release*26.*power
  var point:Vector2=tip+axis*radius
  draw_line(point,point+axis*(2.+power*5.),Color(ink,opacity*amount*.9),1.,true)
 if amount>=1.:
  var span:Vector2=Vector2.RIGHT*(36.+release*32.)
  draw_line(center_at-span,center_at+span,Color(WHITE,flash),1.5,true)
  draw_line(tip-Vector2.UP*13.*flash,tip+Vector2.UP*13.*flash,Color(WHITE,flash),1.,true)

func stamina_ring()->void:
 if game.stamina_alpha<=0.: return
 var height:float=SIZE[game.hero]
 if game.hero==0: height*=appearance()[13]/175.
 var anchor:Vector2=pos(game.x,game.y)+Vector2(-.66*game.side,-height*.97)*u
 anchor=anchor.clamp(Vector2(24,24),Vector2(1576,876))
 draw_stamina_ring(anchor,smoothstep(0.,1.,game.stamina_alpha))

func draw_stamina_ring(anchor:Vector2,opacity:float=1.)->void:
 var ratio:float=game.stamina/Game.STAMINA_MAX
 var radius:float=11.+(game.stamina_trail-game.stamina)/Game.STAMINA_MAX
 radius*=lerpf(.82,1.,opacity)
 var start:float=-PI*.5
 var end:float=start-TAU*ratio
 var ink:=Color("ed4245") if game.exhausted or ratio<=.2 else STAMINA_GOLD
 if ratio<1.:
  canvas.draw_arc(anchor,radius,end,start-TAU,64,Color("080e0c",opacity),5.,true)
 if ratio>0.:
  canvas.draw_arc(anchor,radius,start,end,64,Color(ink,opacity),5.,true)


func draw_zone_name(rise:float)->void:
 if zone_age<=0. or zone_age>=ZONE_DURATION: return
 var title:String=tr(zone_key)
 var visibility:float=1.-smoothstep(0.,1.,zone_exit)
 var reveal:float=smoothstep(.12,1.05,zone_age)
 var fade:float=smoothstep(3.,ZONE_DURATION,zone_age)
 var alpha:float=reveal*(1.-fade)*visibility
 var y:float=810.-rise+5.*(1.-reveal)
 var size:int=clampi(floori(38.*840./maxf(1.,capitals.get_string_size(title,0,-1,38).x)),18,38)
 var width:float=capitals.get_string_size(title,0,-1,size).x
 var span:float=maxf(310.,width+110.)
 veil(Rect2(800.-span*.5,y-39.,span,54.),.29*alpha,110.)
 var at:=Vector2(800.-width*.5,y)
 draw_string_outline(capitals,at,title,0,-1,size,4,Color(INK,.84*alpha))
 draw_string(capitals,at,title,0,-1,size,Color(PEARL,alpha))
 var center:=Vector2(800.,y+15.)
 var spread:float=smoothstep(0.,1.35,zone_age)
 var glint:float=smoothstep(0.,.72,zone_age)*(1.-smoothstep(2.8,3.95,zone_age))
 rule(center,span*lerpf(.42,1.12,spread),Color(GOLD.lerp(PEARL,.28),.74*glint*visibility))

func draw_recovery_notice(left:float,rise:float)->void:
 var age:float=Game.Realm.RECOVERY_NOTICE-left
 var reveal:float=smoothstep(.78,Game.SoulFlight.ARRIVAL,age)
 var fade:float=smoothstep(0.,.56,left)
 var alpha:float=reveal*fade
 if alpha<=0.: return
 var label:String=tr("Alma recuperada")
 var size:int=32
 var width:float=capitals.get_string_size(label,0,-1,size).x
 var y:float=810.-rise+12.*(1.-reveal)-5.*(1.-fade)
 var origin:=Vector2(800.-width*.5,y)
 draw_string_outline(capitals,origin,label,0,-1,size,4,Color(INK,.84*alpha))
 draw_string(capitals,origin,label,0,-1,size,Color(charts.PEARL,alpha))
 var center:=Vector2(800.,y+18.)
 var span:float=(width*.5+55.)*smoothstep(.78,1.52,age)
 var tint:=Color(charts.GOLD,alpha)
 for side:int in [-1,1]:
  var start:=center+Vector2(side*15.,0)
  var end:=start+Vector2(side*span,0)
  canvas.draw_line(start,end,Color(charts.GOLD,.76*alpha),1.2,true)
  diamond(end,3.2,tint)
  shine(end,13.,Color(tint,alpha*(1.-smoothstep(1.38,1.85,age))))
 canvas.draw_texture_rect(charts.signs["grave"],Rect2(center-Vector2(12,12),Vector2(24,24)),false,tint)

func hud()->void:
 var g:=game
 if g.panel!="": return
 var critical:float=1.-smoothstep(.19,.34,vitals.hp)
 var beat:float=critical*pow(.5+.5*sin(vitals.time*8.4),4)
 if critical>0.: critical_edges(critical,beat)
 stamina_ring()
 heavy_charge()
 draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
 minimap()
 draw_vitals(beat)
 day_clock(Vector2(1425,charts.HUB.y))
 boss_display.draw(self)
 var rise:float=146.*boss_display.opacity
 speaker_prompt()
 var hint:=g.hint()
 var notice:float=ui.reveal(&"notice",hint)
 var remaining:=g.atlas.arrival_time
 var reserved:float=maxf(remaining,g.remaining("notice") if hint!="" else 0.)
 var recovery:float=g.remaining("soul_recovered")
 var recovering:bool=recovery>0. and recovery<Game.Realm.RECOVERY_NOTICE-.78
 if recovery>0.: reserved=maxf(reserved,minf(recovery,Game.Realm.RECOVERY_NOTICE-recovery))
 draw_zone_name(rise+74.*smoothstep(0.,.32,reserved))
 if recovering:
  draw_recovery_notice(recovery,rise)
 elif remaining>0:
  var age:=Game.Atlas.MESSAGE_DURATION-remaining
  var alpha:=smoothstep(0,0.18,age)*smoothstep(0,0.48,remaining)
  var y:=814.0-rise+6.0*(1.0-alpha)
  var message:String=tr("Has llegado al destino marcado")
  var width:=serif.get_string_size(message,0,-1,24).x
  var at:=Vector2(800-width/2,y)
  draw_string_outline(serif,at,message,0,-1,24,3,Color(INK,0.7*alpha))
  draw_string(serif,at,message,0,-1,24,Color(PEARL,alpha))
  for side:int in [-1,1]:
   diamond(Vector2(800+side*(width/2+21),y-8),5,Color(UI_ACCENT,alpha))
 elif hint!="":
  var alpha:float=smoothstep(0.,.32,g.remaining("notice"))*notice
  var width:float=minf(688.,serif.get_string_size(hint,0,-1,20).x+108.)
  veil(Rect2(800-width*.5,773-rise,width,56),.18*alpha,44)
  rule(Vector2(800,831-rise),width*notice,Color(SILVER,.73*alpha))
  direction_hint(hint,Vector2(800,809-rise+8.*(1.-notice)),20,Color(PEARL,alpha),true)
 var end:=Vector2(1552,858+10.*(1.-ui.reveal(&"hud_keys",hud_device)))
 draw_texture_rect(glow,Rect2(1300,822,300,65),false,Color("08060991"))
 var width:float=key_hint(end,hud_pause,tr("Menú"),15)
 key_hint(end-Vector2(width+24.,0),hud_shortcut,tr("Inventario") if hud_device>=0 else tr("Mapa"),15)

const EVA_DIALOGUE := preload("res://art/EVA FULL BODY.webp")
const DIALOGUE_HEIGHT:float=1240.
# Encuadre de referencia a 1600 × 900. La silueta de MFU mide 349 px de ancho.
const MFU_DIALOGUE_HEIGHT:float=1100.
const MFU_DIALOGUE_TOP:float=51.
# Altura que añade cada peinado sobre la coronilla en la vista frontal.
const MFU_DIALOGUE_HAIR:Array[float]=[0.,36.,41.,41.,33.,52.,33.,42.,31.,40.,45.,32.,40.,37.,35.,40.,38.,41.,42.,52.,39.,42.,40.,43.]
const DIALOGUE_SCALE:float=MFU_DIALOGUE_HEIGHT/3120.
var eva_bounds:=Rect2()

func full_figure(index:int,p:Vector2)->void:
 var src:Rect2=PORTRAITS[index]
 var tex:=cast_art
 if index==1:
  tex=EVA_DIALOGUE
  if not eva_bounds.has_area():
   eva_bounds=Rect2(tex.get_image().get_used_rect())
  src=eva_bounds
 elif index==Game.CAYN_SPEAKER:
  tex=CAYN_ICON
  src=CAYN_BOUNDS
 var anchor:float=[0.54,0.5,0.48,0.52,0.55,CAYN_ANCHOR][index]
 var h:float=DIALOGUE_HEIGHT
 var w:=h*src.size.x/src.size.y
 var dest:=Rect2(p.x-w*anchor,p.y,w,h)
 var alpha:=smoothstep(0,0.115,clock-entered)
 actor_region(tex,Rect2(dest.position+Vector2(-6,4),dest.size),src,Color(0.01,0.02,0.05,0.45*alpha))
 actor_region(tex,dest,src,Color(1,1,1,alpha))

func pause_choice(i:int,r:Rect2,label:String,selected:bool)->void:
 const PT:int=21
 var age:float=pause_motion.age(&"pause_open",true)-i*.055
 var reveal:float=smoothstep(0.,.36,age)
 var lift:Vector2=Vector2.DOWN*18.*pow(1.-reveal,2)
 if selected:
  var width:float=minf(r.size.x-70.,serif.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,PT).x)
  var target:Rect2=Rect2(r.get_center()-Vector2(width*.5,0),Vector2(width,0))
  var focus:Rect2=pause_motion.slide(&"title_focus",target,.18)
  var anchor:Vector2=focus.get_center()+lift
  item_style.draw_selection(canvas,anchor,anchor.y,r.size.x,focus.size.x,PT,smoothstep(.25,1.,reveal))
 var amount:float=pause_motion.weight(i,selected)
 var ink:Color=Color(item_style.SILVER.lerp(item_style.WHITE,amount),reveal)
 item_style.draw_title_text(canvas,serif,r.get_center()+lift,label,r.size.x,ink,amount,reveal,PT)

func choice(i:int,r:Rect2)->void:
 game.boxes.append(r)
 var selected:=game.focus==i
 var label:String=game.options[i]
 if game.panel in ["pause","settings"]:
  pause_choice(i,r,label,selected)
  return
 if game.panel=="shortcuts":
  item_style.draw(canvas,serif,ui,r,label,selected,21)
  return
 var size:int=21
 var dialogue:bool=game.panel in ["chat","reply","answer"]
 var phases:bool=game.panel=="day_phase"
 var pad:float=80. if phases else 38.
 while size>16 and serif.get_string_size(label,0,-1,size).x>r.size.x-pad-16.: size-=1
 var c:=r.get_center()
 rule(Vector2(c.x,r.end.y-2),r.size.x,Color(WHITE,.13))
 ui_tile(r,selected,r.has_point(get_viewport().get_mouse_position()),&"choices")
 var lift:float=ui.weight(r.position,selected)
 var enter:float=ui.reveal(i,game.panel,.17+.022*i)
 c.y+=7.*(1.-enter)
 if phases: phase_icon(c-Vector2(149,0),i,lift)
 pad+=6.*lift
 if dialogue:
  middle(label,c+Vector2(0,7),size,WHITE if selected else SILVER,true)
 else:
  txt(label,Vector2(r.position.x+pad,c.y+7),size,SILVER.lerp(WHITE,lift),0,r.size.x-pad,true)

const PEARL:=Color("e9e9ea")
const SILVER:=Color("b5b5b7")
var last_voice:=-1
var entered:=0.0

func talk()->void:
 var g:=game
 g.boxes.clear()
 menu_wash(360,.20,.8,260.)
 var lead:=g.hero
 var actor:int=lead if g.speaker==0 else [0,4,1,2,3,Game.CAYN_SPEAKER][g.speaker]
 if last_voice!=actor:
  last_voice=actor
  entered=clock
 var slide:=1.0-smoothstep(0.0,0.22,clock-entered)
 var portrait_at:=Vector2(273-18*slide,90-2.2*sin(clock*1.83+actor))
 dialogue_portrait=true
 if actor==0 and g.speaker==0 and g.playing_beta():
  var style:int=g.profile.get("mfu_hair",0)
  var hair_margin:float=MFU_DIALOGUE_HAIR[style] if style>=0 and style<MFU_DIALOGUE_HAIR.size() else 0.
  var foot:Vector2=portrait_at+Vector2.DOWN*(MFU_DIALOGUE_TOP+hair_margin+MFU_DIALOGUE_HEIGHT)
  var h:float=MFU_DIALOGUE_HEIGHT
  var alpha:float=smoothstep(0.,.115,clock-entered)
  draw_mfu(foot+Vector2(-6,4),h,1,Color(.01,.02,.05,.45*alpha),MfuPose.FRONT,0.)
  draw_mfu(foot,h,1,Color(Color.WHITE,alpha),MfuPose.FRONT,0.)
 elif dialogue_front.visible:
  dialogue_front.position=portrait_at+Vector2.DOWN*MFU_DIALOGUE_TOP-Vector2(585,170)*DIALOGUE_SCALE
  dialogue_front.modulate.a=smoothstep(0.,.115,clock-entered)
 elif actor==0 and g.speaker==0:
  cayn_pose(Vector2(257-18*slide,1330),1240,1,breathing(0,clock),Color.WHITE)
 else: full_figure(actor,portrait_at)
 dialogue_portrait=false
 veil(Rect2(493,458,1107,442),0.70,158)
 heading(g.title,Vector2(726,525),30,IVORY,600,1)
 txt(tr("Esc    Salir"),Vector2(1330,525),15,SILVER,2,170)
 rule(Vector2(1026,551),864,Color(SILVER,.55))
 eclipse(Vector2(1026,551),6)
 var size:=23
 while size>16 and serif.get_multiline_string_size(g.line,1,928,size).y>87: size-=1
 var speech:float=ui.reveal(&"speech",g.line,.18)
 canvas.draw_multiline_string(serif,Vector2(562,574+serif.get_ascent(size)+7.*(1.-speech)),g.line,1,928,size,-1,Color(WHITE,.28+.72*speech))
 for i:int in range(g.options.size()):
  choice(i,Rect2(548,830-(g.options.size()-i)*54,956,47))

func menu_embers(on_right:bool=false,both_edges:bool=false)->void:
 var radial:bool=game.panel=="wheel" or game.panel=="weather"
 var paused:bool=game.panel in ["pause","settings"]
 var ember_time:float=Time.get_ticks_usec()*0.000001 if game.pause_active else clock
 const EMBER_DUSK:=Color("491509")
 const EMBER_FIRE:=Color("80290b")
 for side:int in range(2 if both_edges else 1):
  var right:bool=on_right or side==1
  canvas.draw_texture_rect(glow,Rect2(620 if right else -520,158,1500,1400),false,Color(EMBER_DUSK,.36))
  canvas.draw_texture_rect(glow,Rect2(870 if right else -390,635,1120,620),false,Color(EMBER_FIRE,.24))
 for i:int in range(112):
  var seed:float=i*2.399963
  var depth:float=.5+.5*sin(seed*3.71)
  var age:float=fposmod(i*.618034+ember_time*(.047+.038*depth),1.)
  var y:float=924.-age*(525.+370.*sin(seed*1.41))
  var drift:float=seed+ember_time*(.53+.39*depth)
  var x:float=fposmod(i*313.71,824.)+52.*age+23.*sin(drift)
  var fade:float=smoothstep(0.,.09,age)*(1.-smoothstep(.48,1.,age))*(1.-smoothstep(510.,834.,x))
  if paused:
   var column:float=1.-smoothstep(145.,218.,absf(x-316.))
   fade*=1.-column*(1.-smoothstep(310.,391.,y)+smoothstep(704.,764.,y))
  else:
   fade*=1.-.86*smoothstep(740.,810.,y)
   if on_right or (both_edges and i%2==1): x=1600.-x
   if radial:
    fade*=smoothstep(Game.WeatherWheel.OUTER,Game.WeatherWheel.OUTER+55.,Vector2(x,y).distance_to(Game.WeatherWheel.CENTER))
   elif both_edges:
    fade*=1.-.74*smoothstep(50.,180.,minf(x,1600.-x))
   else:
    fade*=smoothstep(156.,246.,absf(x-(1270. if on_right else 316.)))
  if fade<.025: continue
  var light:float=fade*(.52+.22*sin(seed+ember_time*2.3)+.26*depth)
  var p:=Vector2(x,y)
  var tail:=Vector2(-.22-.61*cos(drift),1.)*(1.3+4.*depth*depth)
  shine(p,5.+8.*depth,Color(1.,.16,.045,.42*light))
  canvas.draw_line(p,p+tail,Color(1.,.32,.09,.68*light),.65+.74*depth,true)
  shine(p,1.3+1.6*depth,Color(1.,.69,.34,light))

func popup()->void:
 var g:=game
 g.boxes.clear()
 var camp:bool=g.seated
 var axis:float=1270. if camp else 316.
 if camp:
  inventory_backdrop()
 else:
  menu_wash(1060,.31)
  wash(Rect2(0,0,936,900),Color("020203e6"),Color("02020300"),false)
  menu_embers()
 var origin:=Vector2(axis,0)
 inscription(g.title,origin+Vector2(-193,138),386,30)
 middle(tr("V I G I L I A"),origin+Vector2(0,188),15,SILVER,true)
 if g.panel=="day_phase":
  phase_panel(Rect2(axis-192,218,384,54*g.options.size()))
 for i:int in range(g.options.size()):
  var row:=Rect2(axis-192,223+54*i,384,52)
  if g.panel=="pause" and i==2: row.position.y=760.0
  choice(i,row)
 var detail:String=g.line
 if detail.is_empty() and g.panel=="camp":
  detail=[tr("Recupera vida, energía y frascos."),tr("Usa almas para mejorar tus atributos."),tr("Elige en qué momento del día levantarte."),tr("Abandona la hoguera.")][g.focus]
 if not detail.is_empty():
  if g.panel!="pause": rule(origin+Vector2(0,647),397,STROKE)
  var reveal:float=ui.reveal(&"detail",detail,.16)
  canvas.draw_multiline_string(serif,origin+Vector2(-165,682+7.*(1.-reveal)),detail,0,330,18,4,Color(SILVER,.35+.65*reveal))
 var confirm:String=hud_binding(&"equipment_confirm")
 if g.panel=="settings":
  var back_rect:Rect2=g.SETTINGS_BACK
  var reveal_hints:float=pause_motion.reveal(&"settings_hints",true,.36)
  back_rect.position.y+=7.*(1.-reveal_hints)
  item_style.draw_back_hint(canvas,serif,back_rect,tr("Volver"),hud_binding(&"equipment_cancel") if hud_device>=0 else "")
  key_hint(Vector2(back_rect.end.x+12.,back_rect.get_center().y+5.),confirm,tr("Elegir"),17,false,true)
  return
 var back:String=hud_binding(&"equipment_cancel") if hud_device>=0 else "Esc"
 key_hint(origin+Vector2(-92,849),confirm,tr("Elegir"),17,true)
 key_hint(origin+Vector2(92,849),back,tr("Volver"),17,true)

const WEATHER_SECONDS:=[0.,3.2,1.8,2.6,4.,3.,3.5,4.]
const WEATHER_LIGHT:=[Color("d4dff8"),Color("c4d6ef"),WHITE,Color("d4d7de"),Color("e7faff"),Color("ffb690"),Color("afdfff"),Color("d5bdff")]
var active_weather:int=-1
var weather_progress:float=0.
var weather_strength:float=0.

# Temprano, día, mediodía, tarde y noche. Índices de Game.CLIMATES.
const NATURAL_WEATHER:=[0,2,0,2,1]

func advance_weather(delta:float)->void:
 var target:int=game.focus if game.panel=="weather" else game.weather
 if game.dev_weather>=0: target=game.dev_weather
 elif target==0: target=game.realm.climate(game.day_phase(),game.x) if game.tile else NATURAL_WEATHER[game.day_phase()]
 target=WorldWeather.reaching(game.tile,target)
 if game.tile>=Game.Realm.Atlas.FIRST_VAULT:
  active_weather=0
  weather_progress=0.
  target=0
 if active_weather<0:
  active_weather=target if game.dev_weather>=0 or game.panel!="weather" else game.weather
  weather_progress=0. if active_weather==0 else 1.
 # Switch particle types only when the previous effect has faded completely.
 if active_weather!=target:
  if weather_progress>0.:
   weather_progress=move_toward(weather_progress,0.,delta*1.5/WEATHER_SECONDS[active_weather])
  if weather_progress==0.: active_weather=target
 elif active_weather!=0:
  weather_progress=move_toward(weather_progress,1.,delta/WEATHER_SECONDS[active_weather])
 weather_strength=smoothstep(0.,1.,weather_progress)

func climate()->int:
 return maxi(0,active_weather)

func breeze()->float:
 return atmosphere.pressure

func lighting(p:Vector2)->Color:
 var base:Color=WEATHER_LIGHT[0].lerp(WEATHER_LIGHT[climate()],weather_strength)
 var warm:=0.12+0.07*sin(clock*3+p.x*0.013)
 if world_actors:
  base=base.lerp(WEATHER_LIGHT[0],.35*smoothstep(1.,Game.Realm.THRESHOLD,game.cam.x))
  var warmth:float=camp_heat()*(1.-smoothstep(0.,2.55*u,absf(p.x-pos(fire_x,0).x)))
  return (base.lerp(Color.WHITE,0.15)*Color.WHITE.lerp(zone_light,0.57)).lerp(Color(1.38,1.04,.78),warmth*(.62+.07*sin(clock*7.7)))
 warm+=0.44*maxf(0,1-absf(p.x-pos(Game.MERCHANT,0).x)/215)
 return base.lerp(Color(1.35,1.02,0.74),warm)

func icon(sheet:int,src:Rect2,dst:Rect2,col:Color=Color.WHITE)->void:
 var s:=art[sheet].get_width()/627.0
 canvas.draw_texture_rect_region(art[sheet],dst,Rect2(src.position*s,src.size*s),col)

const ENAMEL:=[WHITE,Color("ff684e"),Color("83ccff"),Color("ce89ff")]
func flask_frame(t:float)->Rect2:
 var frame:int=clampi(floori((t-.36)*10.),0,3)
 return Rect2(117+627*(frame%2),56+627*(frame>>1),393,510)
func gear_icon(id:int,s:int,n:int,r:Rect2)->void:
 var y:=(n-1)*209
 var row:=(n-1)*156.75
 match s:
  0:
   if id<2: icon(20,Rect2(493 if id==0 else 360,row,105 if id==0 else 66,155),r)
   else:
    MagicItems.draw(canvas,id+1,r,clock,[Color.WHITE,Color("ffb098"),Color("94deff"),Color("d89bff")][n])
  1: icon(19,Rect2(46,y,146,205),r)
  2: icon(19,Rect2(225,y,178,205),r)
  3: icon(20,Rect2(58,row,64,155),r)
  4: icon(20,Rect2(184,row,58,150),r)
  5: icon(19,Rect2(448,y,54,205),r)

# Coordinates are authored in half-resolution atlas space. Each pair is
# grip -> blade centre (axe) or grip -> point (sword), including guard cels.
const SOCKETS:=[
 [[61,16,48,72],[190,16,173,72],[320,23,291,74],[453,33,418,74],
 [78,168,39,201],[202,170,165,204],[329,167,292,198],[465,162,425,193],
 [77,292,42,325],[202,294,164,326],[330,290,295,318],[465,285,426,315],
 [72,426,32,456],[196,411,162,445],[320,405,290,437],[455,409,420,444],
 [52,589,21,585],[208,535,178,520],[342,594,367,613],[449,611,478,626],
 [60,663,35,706],[176,690,146,718],[287,676,312,715],[454,692,419,717],
 [84,73,111,50],[226,51,234,34],[383,61,413,54],[505,92,533,91]],
 [[55,76,17,137],[180,76,146,137],[305,77,266,136],[429,75,391,133],
 [50,205,7,256],[181,212,139,261],[309,207,269,259],[436,201,400,263],
 [55,330,11,381],[179,334,140,388],[312,330,273,383],[440,328,403,387],
 [48,463,13,507],[179,449,140,502],[305,437,265,487],[428,449,393,503],
 [47,577,4,621],[201,538,143,522],[332,570,390,585],[467,592,510,620],
 [60,700,58,643],[173,720,126,762],[290,714,267,761],[434,725,384,761],
 [84,215,114,152],[223,200,215,144],[370,191,427,174],[489,231,547,248]]
]
# Per-character fitting lines for the side rest pose (local, full resolution).
# Each row holds shoulder, belt, cuff, boot and head centre.
const CUTS:=[[44,117,127,194,76],[41,98,118,210,119],[47,96,123,209,55],[63,122,105,217,72],[51,110,133,203,89]]
const DYES:=[Color.WHITE,Color("d33440"),Color("559cda"),Color("9564cb")]
var originals:Dictionary={}
var wardrobe:Dictionary={}
var previewing:=false

func preview_selected_item()->bool:
 return previewing and not creator_view and (game.panel=="shop" or game.bag_page==0)

func worn(id:int,slot:int)->int:
 if creator_view and game.bare_preview: return 0
 if creator_view: return game.item(0,slot)
 if preview_selected_item() and slot==(game.inventory_slots[game.focus] if game.panel=="inventory" else game.slot):
  var entry:int=game.equipment_ids[game.focus]
  if entry<Game.ARM_ENTRY: return entry
 return game.item(id,slot)

func display_arm()->int:
 if preview_selected_item() and game.equipment_ids[game.focus]>=Game.ARM_ENTRY:
  return game.equipment_ids[game.focus]-Game.ARM_ENTRY
 return appearance()[Game.INITIAL_WEAPON_INDEX]

func source_pixels(sheet:int)->Image:
 if not originals.has(sheet):
  var source:=art[sheet].get_image()
  source.clear_mipmaps()
  source.convert(Image.FORMAT_RGBA8)
  originals[sheet]=source
 return originals[sheet]

func grip_axis(id:int,frame:int,region:Rect2)->Array:
 if frame>=28:
  return [Vector2(109,23),Vector2(50,82)] if id==0 else [Vector2(91,96),Vector2(3,198)]
 var a:Array=SOCKETS[id][frame]
 return [Vector2(a[0],a[1])*2-region.position,Vector2(a[2],a[3])*2-region.position]

func cut_blade(im:Image,id:int,frame:int,grip:Vector2,tip:Vector2)->void:
 var dir:=(tip-grip).normalized()
 var reach:=tip.distance_to(grip)
 var carried:=id==0 and (frame<16 or frame in [20,21,22,23])
 var radius:=64 if id==0 else 26
 var bounds:=Rect2(grip,Vector2.ZERO).expand(tip).grow(radius).intersection(Rect2(Vector2.ZERO,im.get_size()))
 for y:int in range(int(bounds.position.y),int(bounds.end.y)):
  for x:int in range(int(bounds.position.x),int(bounds.end.x)):
   var p:=Vector2(x,y)
   var c:=im.get_pixel(x,y)
   if c.a==0: continue
   var along:=(p-grip).dot(dir)
   var across:=absf((p-grip).cross(dir))
   if id==0 and frame==26 and x>=233 and y<62:
    im.set_pixel(x,y,Color.TRANSPARENT)
   elif carried:
    if frame==0 and ((x<42 and y>=100 and y<181) or (x<55 and x>26 and y<115 and x<54-y*0.13)):
     im.set_pixel(x,y,Color.TRANSPARENT)
    elif frame!=0 and along>0.52*reach and across<39 and absf(c.r-c.b)<0.092 and c.r<0.92:
     im.set_pixel(x,y,Color.TRANSPARENT)
   elif id==0:
    if frame in [16,17,18,19,24,25,26,27] and along>10 and (across<10 or (along>reach-32 and across<54)) and c.r-c.b<0.24: im.set_pixel(x,y,Color.TRANSPARENT)
   elif along>6 and (across<14 or (along<31 and across<26)) and c.r-c.b<0.16:
    im.set_pixel(x,y,Color.TRANSPARENT)

func blade(id:int,frame:int,origin:Vector2,axis:Array,tint:Color)->void:
 var variant:=maxi(1,worn(id,0))
 var grip:Vector2=axis[0]
 var tip:Vector2=axis[1]
 var dir:=(tip-grip).normalized()
 var h:=grip.distance_to(tip)*(1.43 if id==0 else 1.24)
 if id==0 and frame in [16,17,18,19,24,25,26,27]: h=maxf(115,h)
 var w:=h*(0.62 if id==0 else 0.32)
 var right:=dir.orthogonal()
 var top:=origin+grip+dir*h*(0.91 if id==0 else 0.81)-right*w*0.5
 var src:=Rect2(493 if id==0 else 360,(variant-1)*156.75,105 if id==0 else 66,155)
 var start:=src.position/Vector2(627,470.25)
 var dx:=Vector2(src.size.x/627,0)
 var dy:=Vector2(0,src.size.y/470.25)
 draw_colored_polygon(PackedVector2Array([top,top+right*w,top+right*w-dir*h,top-dir*h]),tint,PackedVector2Array([start,start+dx,start+dx+dy,start+dy]),art[20])

func part_slot(id:int,part:int,x:int,y:int)->int:
 match part:
  0:
   if id==4:
    if y<52: return 1 if x<165 else -1
    if y>110: return 3
   return 2
  1,2,7,9:
   if part==7 and id>=2: return -1
   if part==9 and id==0: return -1
   if id==1 and part==2 and y>101: return -1
   return 4
  3,6: return 3 if y<187 else 5
  4,5: return 5
  8: return 1 if x<int([151,182,154,163][id]) or y<23 else -1
 return -1

func cloth_slot(id:int,frame:int,p:Vector2,size:Vector2,c:Color)->int:
 var fit:Array=CUTS[id]
 var x:=p.x
 var y:=p.y
 var skin:=c.r-c.b>0.105 and c.r>0.51 and c.g>0.29
 if frame==0:
  if id==0:
   if y>=188: return 5 if y>194+4*sin(x*0.1) else 3
   if x<40 or (x<55 and y<49): return -1
   if y>107 and y<161:
    var center:=lerpf(51,64,smoothstep(109,150,y))
    if absf(x-center)<(11.0 if y<139 else 12.0) and (skin or c.r-c.b>0.14): return 4
    if x>102 and skin: return 4
   if y<fit[0] and x>65 and y>13 and (skin or c.r-c.b<0.09): return -1
  if id==1:
   if y>145 and x<83: return -1
   if y>88 and y<150 and (x<55 or x>99): return 4
  if id==2 and x<36 and y<129: return 1
  if id==4 and y>147 and x<78: return 4
  if id==3 and x>84 and y>68 and y<119: return -1
  if id==4 and x<52: return -1
  if y<fit[0]: return -1 if skin else 1
  if (id==2 and y>114 and y<155 and (x<50 or x>79)) or (id==3 and y>94 and y<133 and x<73) or (id==4 and x<78 and y>96 and y<159): return 4
  if y<fit[1]: return -1 if skin else 2
  if y<fit[3]: return 3
  return 5
 var v:=y/size.y
 if id<2:
  var cell:Array=CELS[id][frame]
  var axis:Array=SOCKETS[id][frame]
  var hand:=Vector2(axis[0]*2-cell[0],axis[1]*2-cell[1])
  if id==1 or frame in [16,17,18,19,24,25,26,27]:
   if p.distance_to(hand)<15: return 4
 if skin: return 4 if v>0.32 and v<0.63 else -1
 if id==0 and c.r>c.g*1.6 and v<0.41: return 1
 if v<0.19: return 1
 if v<0.46: return 2
 if v<0.75: return 3
 return 5

# A pose atlas has 24 cells. Row-major indices 0/1 are skin and weapon.
# 2..6 hold original clothes, 7..11 crimson, 12..16 ice, 17..21 violet.
# Six rows of four cells allow adding two slots later.
func build_layers(id:int,frame:int,region:Rect2,sheet:int)->Image:
 var source:=source_pixels(sheet).get_region(Rect2i(region))
 var im:=source.duplicate() as Image
 var part:=frame-28
 if id<2 and (part<0 or (id==1 and part==2)):
  var axis:=grip_axis(id,frame,region)
  cut_blade(im,id,frame,axis[0],axis[1])
 if id==0 and part==9: im.fill(Color.TRANSPARENT)
 var dim:=im.get_size()
 var layers:=Image.create(dim.x*4,dim.y*6,false,Image.FORMAT_RGBA8)
 layers.blit_rect(source,Rect2i(Vector2i.ZERO,dim),Vector2i.ZERO)
 var offsets:Array[Vector2i]=[]
 for j:int in range(22): offsets.append(Vector2i(j%4,j/4)*dim)
 var bounds:=source.get_used_rect()
 for y:int in range(bounds.position.y,bounds.end.y):
  for x:int in range(bounds.position.x,bounds.end.x):
   var c:=source.get_pixel(x,y)
   if c.a==0: continue
   var pt:=Vector2i(x,y)
   layers.set_pixelv(pt,Color.TRANSPARENT)
   if im.get_pixel(x,y).a==0:
    layers.set_pixelv(pt+offsets[1],c)
    continue
   var slot:=part_slot(id,part,x,y) if part>=0 else cloth_slot(id,frame,Vector2(pt),Vector2(dim),c)
   if slot<0:
    layers.set_pixelv(pt,c)
    continue
   layers.set_pixelv(pt+offsets[slot+1],c)
   var lum:=c.get_luminance()
   var metal:=slot in [2,4,5]
   var spec:=smoothstep(0.43,0.94,lum) if metal else 0.0
   for variant:int in range(1,4):
    var dye:Color=DYES[variant]
    var base:=dye*(0.11+lum*1.45)
    base=base.lerp(WHITE,spec*0.78)
    if frame==0 and (absf(y-CUTS[id][1])<2 or absf(y-CUTS[id][3])<2) and slot in [2,3,5]: base=GOLD*(0.42+lum)
    if frame==0 and slot==1:
     var crown:Vector2=[Vector2(78,28),Vector2(120,25),Vector2(52,25),Vector2(65,32),Vector2(78,33)][id]
     var seam:=absf((Vector2(pt)-crown).length()-20)
     base=base.darkened(0.25)
     if seam<1.1 and y<crown.y+8: base=GOLD*(lum+0.43)
    if frame==0 and slot==2:
     var chest:Vector2=[Vector2(79,78),Vector2(117,69),Vector2(68,73),Vector2(145,91),Vector2(89,86)][id]
     var delta:=Vector2(pt)-chest
     var edge:=absf(delta.x)+absf(delta.y)*0.66
     if edge<6: base=GOLD if edge>3.9 else ENAMEL[variant]
     elif absf(delta.y+0.76*absf(delta.x))<1.3: base=GOLD*(lum+0.36)
    layers.set_pixelv(pt+offsets[slot+1+variant*5],Color(c.lerp(base,0.86),c.a))
 return layers

func compose(layers:Image,levels:Array)->Image:
 var dim:=layers.get_size()/Vector2i(4,6)
 var im:=layers.get_region(Rect2i(Vector2i.ZERO,dim))
 for slot:int in range(6):
  if slot==0 and levels[0]: continue
  var j:int=slot+1+levels[slot]*5
  im.blit_rect_mask(layers,layers,Rect2i(Vector2i(j%4,j/4)*dim,dim),Vector2i.ZERO)
 return im

func tailored(id:int,frame:int,region:Rect2,sheet:int)->Texture2D:
 var levels:=[0,0,0,0,0,0]
 var signature:=0
 for i:int in range(6):
  levels[i]=worn(id,i)
  signature=signature*4+levels[i]
 if not signature: return null
 var key:=Vector3i(id,frame,signature)
 if wardrobe.has(key): return wardrobe[key]
 var layers:=build_layers(id,frame,region,sheet)
 var im:=compose(layers,levels)
 im.generate_mipmaps()
 var tex:=ImageTexture.create_from_image(im)
 if wardrobe.size()>=128: wardrobe.erase(wardrobe.keys()[0])
 wardrobe[key]=tex
 return tex

# The fitting room uses the full-resolution figures. Anchor coordinates
# are in a common 300 x 472 space, independent of the combat camera.
const PLATE_FIT:=[Rect2(62,63,158,138),Rect2(94,57,115,105),Rect2(114,64,91,93),Rect2(112,83,98,93),Rect2(117,72,109,112)]
const COWL_FIT:=[Rect2(92,-23,118,123),Rect2(102,-13,98,111),Rect2(92,-12,110,113),Rect2(87,0,125,124),Rect2(116,-13,99,116)]
const CUFFS:=[
 [Vector2(84,166),Vector2(72,260),Vector2(201,165),Vector2(186,261)],
 [Vector2(116,148),Vector2(175,206),Vector2(197,151),Vector2(174,209)],
 [Vector2(83,146),Vector2(125,215),Vector2(195,153),Vector2(223,254)],
 [Vector2(91,150),Vector2(150,198),Vector2(193,170),Vector2(261,139)],
 [Vector2(137,137),Vector2(126,221),Vector2(202,144),Vector2(211,222)]]
const GREAVES:=[
 [Vector2(105,304),Vector2(96,460),Vector2(173,306),Vector2(196,469)],
 [Vector2(93,386),Vector2(98,470),Vector2(195,389),Vector2(201,466)],
 [Vector2(132,392),Vector2(132,457),Vector2(164,344),Vector2(169,469)],
 [Vector2(119,315),Vector2(112,468),Vector2(157,381),Vector2(166,468)],
 [Vector2(152,319),Vector2(149,433),Vector2(189,318),Vector2(193,433)]]
var fitting_cache:Dictionary={}
func fitting_body(id:int,swap:bool)->Texture2D:
 var boots:=worn(id,5)>0
 var legs:=worn(id,3)>0
 var hood:=worn(id,1)>0
 var key:=id*16+int(swap)+int(boots)*2+int(legs)*4+int(hood)*8
 if fitting_cache.has(key): return fitting_cache[key]
 var body:=source_pixels(21+id).duplicate() as Image
 if id==1:
  if boots: body.fill_rect(Rect2i(0,1370,1000,203),Color.TRANSPARENT)
  if swap:
   # Continue the skirt behind the replacement crossguard.
   var folds:=body.get_region(Rect2i(341,759,103,581))
   folds.flip_x()
   folds.resize(254,581,Image.INTERPOLATE_CUBIC)
   body.blit_rect(folds,Rect2i(0,0,254,581),Vector2i(448,759))
   body.fill_rect(Rect2i(510,1340,183,233),Color.TRANSPARENT)
 if id==3 and hood:
  body.fill_rect(Rect2i(0,0,1000,156),Color.TRANSPARENT)
  body.fill_rect(Rect2i(0,156,414,93),Color.TRANSPARENT)
  body.fill_rect(Rect2i(573,156,427,93),Color.TRANSPARENT)
 body.generate_mipmaps()
 var tex:=ImageTexture.create_from_image(body)
 if fitting_cache.size()>=8: fitting_cache.erase(fitting_cache.keys()[0])
 fitting_cache[key]=tex
 return tex

func fitting_pair(id:int,s:int,n:int,base:Transform2D)->void:
 var anchors:Array=CUFFS[id] if s==4 else GREAVES[id]
 for j:int in range(2):
  var start:Vector2=anchors[j*2]
  var delta:Vector2=anchors[2*j+1]-start
  var width:=delta.length()*0.39 if s==4 else float([63,41,33,32,36][id])
  canvas.draw_set_transform_matrix(base*Transform2D(delta.angle()-PI/2,start))
  var rect:=Rect2(-width/2,0,width,delta.length())
  if s==4: icon(20,Rect2(184+57*j,(n-1)*156.75,57,149),rect)
  else: icon(19,Rect2(448+56*j,(n-1)*209,56,205),rect)
 canvas.draw_set_transform_matrix(base)

# Cayn's paper doll is registered to the same 853 x 1843 side pose in both
# sources. Each boundary below follows a seam, in source pixels.
# Bind space uses one coordinate system for both body types. Item art is
# registered once. Motion only consumes joints and attachment transforms.
var skins:Dictionary={}
var bound_sets:Dictionary={}
const ICON_AREA:=[Rect2(),Rect2(226,0,424,380),Rect2(202,268,495,480),Rect2(150,850,590,464),Rect2(196,664,280,369),Rect2(70,1197,730,606)]
const METAL:=[Color.WHITE,Color("ff6870"),Color("82caff"),Color("cf85ff")]
const FULL_BODY:=Rect2(0,0,853,1843)

static func seam(points:Array,x:int)->float:
 for i:int in range(2,points.size(),2):
  if x<=points[i]: return lerpf(points[i-1],points[i+1],inverse_lerp(points[i-2],points[i],x))
 return points[-1]

# Wrap the hood folds around the shirt collar. The breastplate has its
# own raised rim, so it uses the shorter tucked version instead.
func shirt_cowl(src:Image,cloth:Image,female:bool)->void:
 var top:=[324,268,345,257,379,257,410,266,442,279,470,291,503,312,526,322,550,324,572,318,584,311,590,340]
 var hem:=[324,268,338,287,374,297,409,312,441,338,465,358,488,369,510,372,536,369,571,359,588,351,590,340]
 if female:
  top=[267,283,300,269,337,276,368,286,404,301,441,314,462,326,488,331,510,327,518,354]
  hem=[267,283,290,305,330,315,369,340,414,376,439,384,459,384,491,378,515,366,518,354]
 for x:int in range(top[0],top[-2]):
  var upper:=seam(top,x)
  var lower:=seam(hem,x)
  var u:=inverse_lerp(top[0],top[-2],x)
  var sx:=int(355+77*u) if not female else int(283+67*u)
  var ridge:=seam([355,246,378,246,400,252,433,267],sx) if not female else seam([283,270,312,271,350,287],sx)
  for y:int in range(int(upper),ceili(lower)):
   var v:=clampf((y-upper)/maxf(1,lower-upper),0,1)
   var fold:=v+0.07*sin(u*TAU)*sin(v*PI)
   var color:=src.get_pixel(sx,int(ridge+fold*(27 if not female else 24)))
   var light:=(0.84+0.28*sin(PI*u))*(1-0.64*smoothstep(0.82,1,v))
   var alpha:=smoothstep(0,5,y-upper)*(1-smoothstep(lower-2,lower,y))
   cloth.set_pixel(x,y,Color(color.r*light,color.g*light,color.b*light,alpha))

func bind_anime_cloth(armor:bool)->void:
 if armor:
  for index:int in [3,5,8,10,14,15]:
   skins[Vector3i(1,1,index)]=skins[Vector3i(1,0,index)]
  skins[Vector3i(1,1,13)]=skins[Vector3i(1,0,3)]
  return
 var atlas:=preload("res://art/PlieguesAnime.png").get_image()
 var leg:=preload("res://art/CalzadoAnime.png").get_image()
 var regions:Dictionary={
  3:Rect2i(7,40,704,1186),5:Rect2i(210,78,350,1040),8:Rect2i(210,1050,590,382),
  10:Rect2i(765,758,185,412),14:Rect2i(1026,758,196,342)
 }
 var anchors:Dictionary={
  3:Rect2(125,790,528,668),5:Rect2(245,1185,162,481),8:Rect2(154,1613,273,177),
  10:Rect2(308,828,110,211),14:Rect2(306,831,106,166)
 }
 for index:int in regions:
  var key:=Vector3i(1,int(armor),index)
  var piece:Image=(leg if index in [5,8] else atlas).get_region(regions[index])
  if index==8:
   # Separate the exposed instep from the dark leather straps once on binding.
   var instep:=Image.create(piece.get_width(),piece.get_height(),false,Image.FORMAT_RGBA8)
   for y:int in range(300):
    for x:int in range(400):
     var pixel:=piece.get_pixel(x,y)
     if pixel.a>0 and pixel.r>.59 and pixel.g>.38 and pixel.r-pixel.b>.09:
      instep.set_pixel(x,y,pixel)
      piece.set_pixel(x,y,Color.TRANSPARENT)
   instep.fix_alpha_edges()
   instep.generate_mipmaps()
   skins[Vector3i(1,0,15)]=[ImageTexture.create_from_image(instep),anchors[8]]
  piece.fix_alpha_edges()
  piece.generate_mipmaps()
  skins[key]=[ImageTexture.create_from_image(piece),anchors[index]]

func bind_anime_layers(armor:bool)->void:
 if armor and not bound_sets.has(Vector2i(1,0)): bind_anime_layers(false)
 bind_anime_cloth(armor)
 var parts:=AnimeProfile.clothes(armor)
 var kit:=preload("res://art/AtuendoAnime.png").get_image()
 for index:int in parts:
  var top:int=[0,0,270,760,560,1180,455,290,1560,570,820,220,236,760][index]
  var height:int=[0,380,660,580,450,520,250,310,240,340,190,210,200,580][index]
  var svg:String='<svg xmlns="http://www.w3.org/2000/svg" width="640" height="%s" viewBox="0 %s 640 %s">'%[height,top,height]+parts[index]+'</svg>'
  var sheet:=Image.new()
  var error:=sheet.load_svg_from_string(svg)
  assert(error==OK)
  if index==2 and not armor:
   top=261
   sheet=kit.get_region(Rect2i(106,39,610,1202))
   sheet.resize(356,652,Image.INTERPOLATE_LANCZOS)
   # Cover the armhole behind the articulated sleeve during overhead swings.
   var lining:=Image.new()
   var ok:=lining.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="356" height="652"><ellipse cx="87" cy="214" rx="72" ry="92" fill="#432b34"/></svg>')
   assert(ok==OK)
   lining.blend_rect(sheet,Rect2i(Vector2i.ZERO,sheet.get_size()),Vector2i.ZERO)
   sheet=lining
  elif index==11 and not armor:
   top=261
   sheet=kit.get_region(Rect2i(106,39,610,244))
   sheet.resize(356,132,Image.INTERPOLATE_LANCZOS)
  elif index==7:
   var plate:=kit.get_region(Rect2i(792,69,396,402))
   plate.resize(230,179,Image.INTERPOLATE_LANCZOS)
   sheet.blend_rect(plate,Rect2i(Vector2i.ZERO,plate.get_size()),Vector2i(220,13))
  elif index==9 or index==4:
   if index==9: sheet.fill(Color.TRANSPARENT)
   var guard:=kit.get_region(Rect2i(847,561,288,578))
   guard.resize(145,276,Image.INTERPOLATE_LANCZOS)
   for row:int in range(guard.get_height()):
    var x:=244+roundi(row*.16)
    sheet.blend_rect(guard,Rect2i(0,row,145,1),Vector2i(x,612-top+row))
  var rect:=sheet.get_used_rect()
  var tile:=sheet.get_region(rect)
  tile.fix_alpha_edges()
  tile.generate_mipmaps()
  rect.position.y+=top
  if index in [2,11] and not armor: rect.position.x+=252
  skins[Vector3i(1,int(armor),index)]=[ImageTexture.create_from_image(tile),Rect2(rect)]
 bound_sets[Vector2i(1,int(armor))]=true

func bind_skin(female:bool,armor:bool)->void:
 # Keep textures alive for queued draw commands even if an optional piece is absent.
 var set_id:=Vector2i(int(female),int(armor))
 if bound_sets.has(set_id): return
 if female:
  bind_anime_layers(armor)
  return
 var src:=source_pixels(26 if armor else 27)
 if female:
  src=source_pixels(28).get_region(Rect2i(659 if armor else 51,0,568,1239))
  src.resize(853,1843,Image.INTERPOLATE_LANCZOS)
 var tiles:Array[Image]=[]
 for j:int in range(14): tiles.append(Image.create(853,1843,false,Image.FORMAT_RGBA8))
 # 0 skin, 1 hood, 2 torso, 3 thigh, 4 glove, 5 greave, 6 bare arm,
 # 7 sleeve, 8 foot, 9 forearm, 10 bare hand.
 var mirror:=src.duplicate() as Image
 mirror.flip_x()
 for y:int in range(1800):
  var collar:=int(seam([0,318,228,318,270,337,305,439,338,560,365,605],y))
  if y>=276 and y<975:
   var left:=int(seam([276,360,360,320,535,319,700,324,900,295,946,305],y))
   if y<340: left=maxi(left,collar)
   var end:=int(seam([276,510,340,626,430,723,560,669,695,635,758,655,927,660],y))
   if female: end+=int(21*sin((y-292)*0.012))
   if y>700:
    end=mini(end,int(seam([700,621,820,645,943,657],y))-(61 if female else 0))
   if y>=340 and y<381:
    var neck_row:=Rect2i(left,y,853-left,1)
    tiles[2].blit_rect(src,neck_row,neck_row.position)
   elif y>=381 and end>left:
    # Continue the fabric behind the moving arm, excluding the baked fist.
    var hidden:=int(seam([340,427,520,416,713,397,865,414,922,458,980,460],y))
    if female:
     hidden-=31
     if y>490 and y<722: hidden=maxi(hidden,410)
    var r:=Rect2i(hidden,y,end-hidden,1)
    tiles[2].blit_rect(src,r,r.position)
    var width:=mini(hidden-left,r.size.x)
    if width>0:
     tiles[2].blit_rect(mirror,Rect2i(853-hidden-width,y,width,1),Vector2i(hidden-width,y))
  if y>=340 and y<(969 if female else 1020):
   var edge:=int(seam([276,360,325,454,396,473,491,429,544,411,616,374,689,384,755,390,813,390,885,402,931,450,971,453,1020,396],y))
   if female: edge-=int(seam([276,0,366,8,544,37,748,18,829,23,937,29,1020,21],y))
   if not armor and y<545: edge=mini(edge,int(seam([276,324,342,409,428,425,546,380],y)))
   if female and not armor and y<410: edge=mini(edge,int(seam([340,327,374,371,410,403],y)))
   var begin:=0 if y<847 else int(seam([847,282,903,319,966,324,1020,360],y))-(54 if female else 0)
   if y<340: edge=mini(edge,collar)
   if y>705: begin=maxi(begin,int(seam([705,207,785,252,858,278,952,292,1020,355],y))-(18 if female else 0))
   var r:=Rect2i(begin,y,maxi(1,edge-begin),1)
   if female and y>=841:
    var palm_left:=int(seam([841,282,876,301,921,308,952,345,970,382],y))
    var palm_end:=int(seam([841,354,886,400,924,420,948,410,970,384],y))
    r=Rect2i(palm_left,y,palm_end-palm_left,1)
   if y<568: tiles[7].blit_rect(src,r,r.position)
   if y>=460 and y<684: tiles[6].blit_rect(src,r,r.position)
   if y>=600 and y<785: tiles[9].blit_rect(src,r,r.position)
   if y>=(680 if armor else 600): tiles[4 if armor else 10].blit_rect(src,r,r.position)
  # Reflect clean cloth into the hip joint. Keep folds continuous and
  # avoid sampling the clenched hand and tunic above the source thigh.
  if y>=807 and y<1320:
   var pivot:=980 if female else 1022
   var row:=y if y>=pivot else pivot+int((pivot-y)*0.46)
   var start:=int(seam([807,327,875,296,980,258,1090,226,1211,205,1300,229],y))
   var split:=int(seam([807,440,886,496,1022,514,1100,477,1210,427,1320,383],y))
   var sample_left:=int(seam([980,269,1022,254,1100,238,1200,212,1250,220],row))
   var sample_end:=int(seam([980,537,1022,519,1100,477,1210,427,1320,383],row))
   if female: sample_end-=16
   # Ease the folds into a rounded knee under the rim of the boot.
   var limit:=(1190 if female else 1214) if armor else (1222 if female else 1240)
   if row>limit:
    row=limit-int((row-limit)*0.73)
    sample_end=int(seam([1100,477,1210,427,1320,383],row))-(16 if female else 0)
    sample_left=int(seam([1100,238,1200,212,1250,220],row))
   if y>1230:
    var radius:=int(104*sqrt(maxf(0,1-pow((y-1230)/91.0,2))))
    start=maxi(start,310-radius)
    split=mini(split,310+radius)
   var tuck:=int(14*smoothstep(1140,1260,y))
   start+=tuck
   split-=tuck
   if split<=start: continue
   var strip:=src.get_region(Rect2i(sample_left,row,sample_end-sample_left,1))
   strip.resize(split-start,1,Image.INTERPOLATE_BILINEAR)
   tiles[3].blit_rect(strip,Rect2i(0,0,split-start,1),Vector2i(start,y))
  if y>=1212:
   var edge:=int(seam([1212,401,1284,409,1400,367,1580,350,1640,368,1700,419,1800,421],y))
   if female: edge=mini(edge,395)
   if y<1250: edge=mini(edge,392)
   var r:=Rect2i(0,y,edge,1)
   var index:=5 if y<1614 else 8
   tiles[index].blit_rect(src,r,r.position)
   if y>=1578 and y<1614: tiles[8].blit_rect(src,r,r.position)
 # Separate the cowl from the shoulder plate and the neckline. Layer 11
 # belongs to the chest, so swapping a hood never swaps the clothing.
 var neckline:=[0,278,330,279,365,282,394,291,425,307,453,331,472,355,486,349,490,323,530,332,582,336,587,317,710,317]
 var opening:=[0,610,38,592,61,545,99,510,166,463,219,424,243,421,258,435,280,484,307,505,338,529]
 var throat:=[0,853,257,853,263,545,293,530,306,538,320,558,338,572]
 if female:
  neckline=[0,299,320,300,352,304,382,317,413,343,435,377,455,371,458,346,510,354,515,340,710,340]
  opening=[0,545,51,530,75,483,125,428,204,367,244,346,264,355,285,378,314,430,350,472]
  throat=[0,853,255,853,262,472,300,461,318,467,346,507]
 for x:int in range(853):
  var cut_y:=int(seam(neckline,x))
  if not armor:
   cut_y=int(seam([0,283,394,283,424,290,451,306,474,325,530,339,710,301],x))
   if female: cut_y=int(seam([0,300,367,300,397,308,433,331,468,348,490,316,710,300],x))
  if cut_y<340:
   var trim:=Rect2i(x,cut_y,1,340-cut_y)
   tiles[11].blit_rect(src,trim,trim.position)
  for y:int in range(cut_y):
   var pixel:=src.get_pixel(x,y)
   if pixel.a==0: continue
   if not armor:
    tiles[0].set_pixel(x,y,pixel)
    continue
   var face_pixel:=y>=37 and x>=seam(opening,y) and x<seam(throat,y)
   if female and y<102 and x>seam([0,543,37,537,49,534,70,524,102,516],y): continue
   if not face_pixel and y>=255:
    if female:
     var outer:=seam([255,491,266,493,281,493,300,501,319,516,329,528,340,546,355,553],y)
     if x>outer+1: continue
     pixel.a*=1-smoothstep(outer-1,outer+1,x)
    elif x>seam(throat,y)+16+smoothstep(259,344,y)*62: continue
   # Remove the old auburn fringe baked into the inner lining.
   if not face_pixel and y<210 and x>seam(opening,y)-55 and pixel.r>pixel.b*1.65 and pixel.g<pixel.r*0.49:
    pixel=Color(0.06+pixel.r*0.13,0.039+pixel.g*0.10,0.072+pixel.b*0.18,pixel.a)
   tiles[0 if face_pixel else 1].set_pixel(x,y,pixel)
 if armor:
  shirt_cowl(src,tiles[12],female)
  # Use a neutral value map for dyed cloth, retaining highlights from
  # all channels instead of multiplying an already saturated red fabric.
  var fabric:=tiles[3]
  var neutral:=tiles[13]
  for y:int in range(807,1320):
   for x:int in range(190,530):
    var pixel:=fabric.get_pixel(x,y)
    if pixel.a==0: continue
    var value:=minf(1,pixel.r*0.91+pixel.g*0.53+pixel.b*0.16)
    neutral.set_pixel(x,y,Color(value,value,value,pixel.a))
 # Trace the actual garment edges, leaving overlapping material at joints.
 var hem:=[280,946,361,891,420,896,452,913,471,905,506,933,518,927,541,949,546,941,575,965,593,855,627,955,642,918,650,929,668,891]
 var cuff:=[250,555,282,524,305,544,323,529,356,561,380,541,391,555,400,545,430,569]
 var boot:=[170,1219,220,1232,268,1245,355,1221,405,1280]
 if not armor:
  hem=[279,933,354,888,417,907,443,888,457,911,482,893,494,923,500,914,509,947,562,813,602,931,614,893,627,910,634,883,666,911]
  cuff=[230,522,251,502,259,516,278,498,296,525,313,511,331,544,352,519,371,550,379,531,400,562]
  boot=[170,1231,220,1247,275,1270,319,1281,392,1280,415,1302]
 if female:
  hem=[268,887,349,813,383,832,401,822,419,839,437,830,460,855,470,850,492,873,500,865,525,890,550,759,575,882,593,853,610,870] if armor else [270,880,365,809,380,833,400,820,411,842,432,828,449,858,470,840,482,863,487,858,500,882,542,747,575,877,586,838,596,853,605,829,616,850]
  cuff=[245,529,293,505,309,522,326,510,345,528,361,514,383,539] if armor else [246,492,300,468,314,487,332,477,352,498,366,484,390,519]
  boot=[180,1203,226,1220,266,1227,358,1199,405,1250] if armor else [180,1218,230,1230,318,1254,371,1253,407,1280]
 for x:int in range(720):
  var cut:=clampi(int(seam(hem,x)),740,974)
  tiles[2].fill_rect(Rect2i(x,cut,1,980-cut),Color.TRANSPARENT)
  var sleeve:=clampi(int(seam(cuff,x)),460,568)
  tiles[7].fill_rect(Rect2i(x,sleeve,1,570-sleeve),Color.TRANSPARENT)
  tiles[6].fill_rect(Rect2i(x,460,1,sleeve-460),Color.TRANSPARENT)
  var rim:=clampi(int(seam(boot,x)),1212,1310)
  tiles[5].fill_rect(Rect2i(x,1212,1,rim-1212),Color.TRANSPARENT)
  var cap:=int(53*sqrt(maxf(0,1-pow((x-317)/64.0,2))))
  tiles[6].fill_rect(Rect2i(x,641+cap,1,54-cap),Color.TRANSPARENT)
  tiles[9].fill_rect(Rect2i(x,600,1,maxi(0,41-cap)),Color.TRANSPARENT)
  var wrist:=clampi(int(seam([248,768,311,721,366,736,399,755],x))-(30 if female else 0),680,779)
  tiles[9].fill_rect(Rect2i(x,wrist,1,790-wrist),Color.TRANSPARENT)
  if armor: tiles[4].fill_rect(Rect2i(x,680,1,wrist-680),Color.TRANSPARENT)
  else: tiles[10].fill_rect(Rect2i(x,600,1,maxi(0,41-cap)),Color.TRANSPARENT)
 for j:int in range(tiles.size()):
  var im:=tiles[j]
  if j==0: head_sources[Vector3i(int(female),int(armor),0)]=im
  var bounds:=im.get_used_rect()
  if not bounds.has_area(): continue
  var tile:=im.get_region(bounds)
  tile.fix_alpha_edges()
  tile.generate_mipmaps()
  skins[Vector3i(int(female),int(armor),j)]=[ImageTexture.create_from_image(tile),Rect2(bounds)]
 bound_sets[set_id]=true

func skin_piece(index:int,n:int,tint:Color,clip:Rect2=FULL_BODY,direction:int=1)->void:
 if index==3 and n>1:
  index=13
  tint*=Color("6399dc") if n==2 else Color("ad75d5")
 if index==12: tint*=METAL[n] if n!=3 else Color.WHITE
 var key:=Vector3i(int(game.female),int(n>0),index)
 if not bound_sets.has(Vector2i(key.x,key.y)): bind_skin(game.female,n>0)
 if index!=0 and not skins.has(key): return
 var layer:Array
 if index!=0: layer=skins[key]
 var traits:=appearance()
 var beta_skin:bool=world_actors and not creator_view and game.playing_beta()
 var beta_head:bool=index==0 and n==0 and beta_skin
 if beta_skin and index in [0,5,10,14,15]:
  traits=traits.duplicate()
  Game.set_skin(traits,"fee8cc")
 if beta_head:
  # Las acciones de combate usan el perfil articulado. Partir de la cabeza sin pelo.
  traits[4]=8
 if traits:
  if index==0: layer=preview_face if creator_view else face_layer(key,traits,direction)
  elif game.female:
   if index in [5,15]: tint*=(preview_face[2] if creator_view else Game.complexion(traits))/Color("f8d1bc")
   if index in [10,14]: tint*=(preview_face[2] if creator_view else Game.complexion(traits))/Color("ffe3cf")
   if index==3 and n==1: tint*=Color("8e4950")
  elif n==0 and index in [2,7,11]: tint*=Color("96ccdf")
  elif index in [6,9,10]: tint*=(preview_face[2] if creator_view else Game.complexion(traits))*Color(0.98,1.19,1.38)
 var area:Rect2=layer[1]
 var dst:=area if index==0 and clip==FULL_BODY else area.intersection(clip)
 if not dst.has_area(): return
 if n and index in [1,2,4,5,7,8,11] and not (game.female and index==5):
  var original:int=[0,3,2,1,3,2,0,2,2,0,0,2][index]
  if original!=n: tint*=METAL[n]
 if projecting_hero:
  var tex:Texture2D=layer[0]
  var scale_uv:Vector2=tex.get_size()/area.size
  if index==0 and traits: scale_uv=Vector2.ONE*layer[3]
  project_piece(tex,dst,Rect2((dst.position-area.position)*scale_uv,dst.size*scale_uv),piece_transform)
 if ((traits[1]!=0 or game.female) and index in [2,3,13,4,6,7,9,10]) or (index==2 and (traits[14]!=50 or traits[15]!=50 or traits[16]!=50)) or (index in [3,13] and (traits[16]!=50 or traits[18]!=50 or traits[19]!=50)) or (index in [4,6,7,9,10] and (traits[17]!=50 or traits[19]!=50)):
  body_bands(index,layer,dst,tint,traits)
  return
 var ratio:float=layer[3] if index==0 and traits else 1.0
 if game.female and index in [5,8,14,15]:
  var density:Vector2=layer[0].get_size()/area.size
  actor_region(layer[0],dst,Rect2((dst.position-area.position)*density,dst.size*density),tint)
 else:
  actor_region(layer[0],dst,Rect2((dst.position-area.position)*ratio,dst.size*ratio),tint)
 if beta_head:
  var style: int = int(game.profile.get("mfu_hair",0))
  if style>0:
   var origin: Vector3 = mfu_hair.HEAD[MfuPose.IDLE][0]
   var hair_mount:=mount(piece_transform,Vector2(origin.x,origin.y),Vector2(393,152),0.0,Vector2.ONE*2.85)
   canvas.draw_set_transform_matrix(hair_mount)
   var dye: Color = CreatorPortrait.hair_color(Game.HAIR,traits[5])
   mfu_hair.draw(canvas,style,Color(dye,tint.a),MfuPose.IDLE,0,true)
   canvas.draw_set_transform_matrix(piece_transform)

func mount(base:Transform2D,source:Vector2,target:Vector2,angle:float=0,scale_xy:Vector2=Vector2.ONE)->Transform2D:
 return base*Transform2D(angle,scale_xy,0,target)*Transform2D(0,-source)

const MagicItems=OriginWeapon.MagicItems
const ORIGIN_ARMS:=OriginWeapon.ART
const ARM_REGIONS:=OriginWeapon.REGIONS
const ARM_HEIGHT:=OriginWeapon.HEIGHTS

func axe_socket(anchor:Transform2D,n:int,tint:Color)->void:
 if creator_view: return
 # Positive destination sizes, rotation about the grip rather than the texture corner.
 var arm:int=display_arm()
 canvas.draw_set_transform_matrix(anchor)
 if arm==1 and n:
  icon(20,Rect2(493,(n-1)*156.75,105,155),Rect2(-332,-814,664,1055),tint)
  return
 var src:Rect2=ARM_REGIONS[arm]
 var extent:Vector2=src.size*(ARM_HEIGHT[arm]/src.size.y)
 var grip:Vector2=Vector2(.5,.5) if arm in [0,6,7,10,11] else Vector2(.5,.84)
 match arm:
  1: grip.y=.77
  2:
   canvas.draw_set_transform_matrix(anchor*Transform2D(PI,Vector2.ZERO))
   grip.y=.10
  5: grip.x=.38
  8: grip=Vector2(.21,.81)
  9: grip.x=.28
 var shade:Color=[Color.WHITE,Color("ffb0ac"),Color("b1dcff"),Color("e0bcff")][n]
 var dst:=Rect2(-extent*grip,extent)
 var item:=MagicItems.origin(arm)
 if item>=0: MagicItems.draw(canvas,item,dst,clock,tint*shade)
 elif dialogue_portrait: actor_region(ORIGIN_ARMS,dst,src,tint*shade)
 else: canvas.draw_texture_rect_region(ORIGIN_ARMS,dst,src,tint*shade)

func joint(row:Array)->Vector2:
 return Vector2(row[1],row[2])

# Weapon space: shaft origin (x,y) in the torso rig and angle in radians.
# The hands follow two separate sockets; never steer the axe from one fist.
const READY_AXE:=Vector3(714,574,1.08)
const DRAW_AXE:=Vector3(316,384,PI+0.255-TAU)
const GRIP_GAP:=108.0

func axe_grip(pose:Vector3,near:bool)->Vector2:
 return Vector2(pose.x,pose.y)+Vector2(0,GRIP_GAP if near else -GRIP_GAP).rotated(pose.z)

func swing_pose(t:float,hit:float,heavy:bool,combo:int,linked:bool)->Vector3:
 var rising:=combo==2 and not heavy
 var finisher:=combo==3 or heavy
 var load:=Vector3(570,114,-0.72)
 var end:=Vector3(776,608,2.14)
 if rising:
  load=Vector3(650,723,2.47)
  end=Vector3(678,201,0.07)
 elif finisher:
  load=Vector3(424,14,-1.23)
  end=Vector3(721,645,2.35)
 var thrust:bool=game.duel.cut in [Duel.Cut.LUNGE,Duel.Cut.REPLY]
 if game.duel.ranged:
  load=Vector3(516,446,.21)
  end=Vector3(842,416,.08 if game.duel.weapon==5 else 1.18)
 elif thrust:
  load=Vector3(500,530,1.94)
  end=Vector3(904,475,1.12)
 elif game.duel.cut==Duel.Cut.ECLIPSE:
  load=Vector3(461,716,2.62)
  end=Vector3(728,93,-.61)
 var start:=READY_AXE if linked else DRAW_AXE
 var prep:=smoothstep(0.0 if linked else 0.132,hit-(0.151 if heavy else 0.11),t)
 var swing:=smoothstep(hit-0.125,hit+0.11,t)
 var recover:=smoothstep(hit+(0.19 if heavy else 0.135),0.97 if heavy else 0.76,t)
 var pose:=start.lerp(load,prep).lerp(end,swing)
 # The hips drive first, the haft sweeps out and the edge follows.
 var arc:=sin(PI*swing)
 pose.x+=(155 if finisher else 110)*arc
 if thrust: pose.y+=47*arc
 else:
  pose.y-=70*arc
  pose.z+=(-1 if rising else 1)*(0.16*arc+0.12*sin(PI*smoothstep(hit,hit+0.22,t)))
 if heavy:
  # Recover the haft before the head. Settle the edge after its low stop.
  pose.x-=63*sin(PI*recover)
  pose.y+=42*sin(PI*recover)
  pose.z+=0.19*sin(PI*recover)-0.07*sin(2*PI*recover)
 return pose.lerp(READY_AXE,recover)

func cayn_arc(trunk:Transform2D,phase:float,hit:float,heavy:bool,combo:int,linked:bool,metal:int)->void:
 var age:=(phase-hit+0.11)/0.31
 if age<=0 or age>=1: return
 var color:Color=ENAMEL[metal] if metal else GOLD
 var power:=heavy or combo==3
 var previous:=Vector2.ZERO
 canvas.draw_set_transform_matrix(trunk)
 for i:int in range(19):
  var f:=i/18.0
  var t:=phase-(1-f)*(0.117 if power else 0.092)
  var angles:=swing_pose(t,hit,heavy,combo,linked)
  var wrist:=Vector2(angles.x,angles.y)
  var edge:=wrist+Vector2(0,-744).rotated(angles.z)
  if i and previous.distance_squared_to(edge)>0.25:
   var strength:=sin(PI*age)*f
   canvas.draw_line(previous,edge,Color(color,0.27*strength),(174 if power else 95)*f,true)
   canvas.draw_line(previous,edge,Color(color,0.86*strength),(65 if power else 42)*f,true)
   canvas.draw_line(previous,edge,Color(WHITE,strength),16*f,true)
  previous=edge

const FemaleMotion=preload("res://scripts/female_motion.gd")
const OriginWeapon=preload("res://scripts/origin_weapon.gd")
var motion:=FemaleMotion.new()
var mfu_combat:=preload("res://scripts/mfu_combat.gd").new()
var shot_origin:Vector2
var released_from:Vector2
var released_serial:int=-1

func preview_weapon()->bool:
 return game.page==7 and game.arm_ready() and not (game.typing or game.closeup or game.bare_preview or game.custom_view())

func female_pose(base:Transform2D,dir:int,breath:Vector2,tint:Color,traits:Array,equipment:Array[int])->void:
 var live:bool=game.hero==0 and world_actors and not previewing
 var garb:int=traits[Game.CLOTHING]
 var travel:Texture2D=TravelClothes.sheet(garb) if garb<4 else null
 var pants:bool=travel!=null and equipment[3]==0
 var jacket:bool=travel!=null and equipment[2]==0
 var boots:bool=pants and equipment[5]==0
 var figure:Vector4=CreatorPortrait.figure_shape(traits)
 var limbs:Vector3=CreatorPortrait.limbs_shape(traits)
 var seat:float=smoothstep(0.,1.,sit_weight) if live else 0.
 motion.solve(game,traits,live,-1.,pants,seat,breath,clock,TRAVEL_SOLE if boots else BOOT_PROFILE,creator_view and preview_weapon())
 base*=motion.roll
 var body:Transform2D=base*motion.torso
 if projecting_hero: soul_heart=body*Vector2(464,500)
 if projecting_hero and game.is_mfu() and not game.soul_flights.is_empty():
  soul_heart=body*motion.lower[1]*(FemaleMotion.FIST if motion.fists[1] else FemaleMotion.OPEN)
 if traits[26]==Lineage.DEMON:
  var fold:=maxf(motion.tuck,motion.sit)
  var size:=lerpf(1.,.34,motion.tuck)
  var sacrum:=motion.hip-Vector2(0,motion.inhale)
  pose_transform(base*Transform2D(0.,Vector2.ONE*size,0.,sacrum))
  var speed:=motion.drive*lerpf(.5,1.,motion.run)
  Lineage.tail(canvas,Game.complexion(traits),tint,clock,speed,motion.air,fold)
 var weapon:OriginWeapon=motion.weapon
 var steel:int=equipment[0]
 if not creator_view:
  if motion.tuck<.99: weapon.stowed(canvas,body,steel,Color(tint,tint.a*(1.-motion.tuck)))
  var ink:Color=ENAMEL[steel] if steel else GOLD
  if live:
   shot_origin=body*weapon.muzzle()
   # Once fired, the tracer stays at its world position as the archer falls.
   if weapon.aerial and weapon.shoot and game.duel.released:
    if released_serial!=game.serial:
     released_serial=game.serial
     released_from=(shot_origin-center)/u
    shot_origin=center+released_from*u
  if weapon.attack and not weapon.shoot:
   var limit:Vector2=pos(game.x+game.side*game.duel.reach,game.y)
   weapon.trail(canvas,body,AQUA if game.duel.countering() or game.duel.on_beat else ink,limit)
 var arm_width:float=.77*(1.+limbs.x*.8+limbs.z*.5)
 var far_tint:Color=tint*Color(.76,.74,.81)
 if live and game.playing_beta():
  mfu_combat.draw(self,base,body,tint,far_tint,traits)
 else:
  female_arm(body,0,travel if jacket else null,equipment,arm_width,far_tint)
  female_legs(base,travel if pants else null,equipment,figure,limbs,tint)
  if not jacket:
   pose_transform(body)
   skin_piece(2,equipment[2],tint)
  var neck:=Vector2(430,298)
  var head_mount:Transform2D=mount(body,Vector2(386,298),Vector2(425,343),motion.head,Vector2.ONE*1.065) if jacket else mount(body,neck,neck,motion.head)
  if world_actors and game.playing_beta():
   var anchor:=Vector2(386,298) if jacket else neck
   head_mount=mount(head_mount,anchor,anchor,0.0,Vector2.ONE*MfuProportions.HEAD_SCALE)
  pose_transform(head_mount)
  skin_piece(1,equipment[1],tint)
  skin_piece(0,equipment[1],tint,FULL_BODY,dir)
  pose_transform(body)
  if jacket:
   var chest:float=296.*(1.+figure.x+.45*figure.y+.35*figure.z+.2*figure.w)
   actor_region(travel,Rect2(443.-chest*.5,294,chest,686),TravelClothes.CHEST,tint)
  else:
   skin_piece(11,equipment[2],tint)
  if equipment[1] and not equipment[2]: skin_piece(12,equipment[1],tint)
  female_arm(body,1,travel if jacket else null,equipment,arm_width,tint)
 if weapon.weight>0.:
  var hands:Array[Vector2]=[]
  for i:int in range(2):
   hands.append(motion.lower[i]*(FemaleMotion.FIST if motion.fists[i] else FemaleMotion.OPEN))
  weapon.held(canvas,body,hands,steel,tint)
  # Only the knuckles pass in front of the haft. A shield covers its handle.
  for i:int in range(2):
   if not motion.fists[i] or (i==0 and weapon.id==OriginWeapon.SHIELD): continue
   var shade:Color=tint if i else far_tint
   var hand:Transform2D=body*motion.lower[i]
   if weapon.id==OriginWeapon.FISTS:
    weapon.draw_part(canvas,hand*Transform2D(PI-.13,FemaleMotion.FIST),OriginWeapon.FISTS,shade*OriginWeapon.DYE[steel])
   else:
    pose_transform(hand)
    skin_piece(4 if equipment[4] else 14,equipment[4],shade,Rect2(298,895,131,110))
 if motion.sip>0.:
  var phase:float=motion.sip
  var tilt:float=smoothstep(.19,.33,phase)*(1.-smoothstep(.59,.78,phase))
  var hand:Vector2=motion.lower[1]*FemaleMotion.FIST
  pose_transform(body*Transform2D(-.15-1.79*tilt-.065*sin(phase*41.)*tilt,hand))
  var fade:float=smoothstep(0.,.11,phase)*(1.-smoothstep(.88,1.,phase))
  draw_flask(Rect2(-69,-112,138,179),phase,Color(tint,tint.a*fade))
 canvas.draw_set_transform(Vector2.ZERO)

func female_legs(base:Transform2D,travel:Texture2D,equipment:Array[int],figure:Vector4,limbs:Vector3,tint:Color)->void:
 var thigh_width:float=199.*(1.+.5*figure.w+limbs.y+limbs.z*.85)
 var calf_width:float=164.*(1.+limbs.z*.66)
 for i:int in range(2):
  var shade:Color=tint if i else tint*Color(.74,.72,.78)
  var start:Vector2=motion.sockets[i]
  var knee:Vector2=motion.knees[i]
  var ankle:Vector2=motion.ankles[i]
  var up:Vector2=knee-start
  var down:Vector2=ankle-knee
  if travel:
   pose_transform(base*Transform2D(Vector2.DOWN.angle_to(up),Vector2(1,up.length()/375.),0,start))
   actor_region(travel,Rect2(-thigh_width*.5,-96,thigh_width,538),TravelClothes.THIGH,shade)
  else:
   pose_transform(base)
   canvas.draw_line(start,knee,shade*Color("291d25"),130,true)
   canvas.draw_line(start,knee,shade*Color("47303b"),114,true)
   canvas.draw_circle(knee,65.,shade*Color("47303b"))
  var shin:=mount(base,Vector2(310,1250),knee,Vector2.DOWN.angle_to(down),Vector2(1,down.length()/385.))
  var shoe:=mount(base,Vector2(219,1635),ankle,motion.foot_angles[i])
  if world_actors and game.playing_beta():
   shoe=mount(shoe,Vector2(219,1635),Vector2(219,1635),0.0,Vector2(MfuProportions.FOOT_SCALE,1.0))
  pose_transform(shin)
  if travel and not equipment[5]:
   actor_region(travel,Rect2(310.-calf_width*.5,1193,calf_width,489),TravelClothes.SHIN,shade)
   pose_transform(shoe)
   actor_region(travel,Rect2(136,1577,255,229),TravelClothes.FOOT,shade)
  else:
   skin_piece(5,equipment[5],shade)
   pose_transform(shoe)
   skin_piece(15,equipment[5],shade)
   skin_piece(8,equipment[5],shade)
 if not travel: female_skirt(base,equipment[3],figure,limbs,tint)

var skirt_shadow_uv:=PackedVector2Array()
var skirt_shadow_colors:=PackedColorArray()

func female_skirt(base:Transform2D,variant:int,figure:Vector4,limbs:Vector3,tint:Color)->void:
 # The belt rotates with the chest. Let the folds open independently
 # over the leading knee and trail the heel on the opposite side.
 var layer:Array=skins[Vector3i(1,0,3)]
 var belt:Vector2=motion.torso*Vector2(411,831)
 var lead:int=1 if motion.knees[1].x>motion.knees[0].x else 0
 var front:Vector2=motion.knees[lead]-belt
 var back:Vector2=motion.knees[1-lead]-belt
 var lifted:float=1.-smoothstep(102.,457.,front.y)
 var spread:float=motion.drive*(.65+.35*motion.run)
 var wind:float=spread*(85.+46.*sin(motion.cycle*TAU*2.-.43))
 var hem_left:=Vector2(minf(-272.-wind,back.x-169.),563.-84.*spread)
 var hem_right:=Vector2(maxf(263.,front.x+169.),566.-354.*lifted)
 hem_left=hem_left.lerp(Vector2(-168,407),motion.tuck)
 hem_left=hem_left.lerp(Vector2(82,159),motion.sit)
 hem_right=hem_right.lerp(Vector2(650,117),motion.sit)
 var vertices:=PackedVector2Array()
 var uv:=PackedVector2Array()
 var triangles:=PackedInt32Array()
 var width:float=267.*(1.+figure.w+limbs.y)
 const ROWS:=12
 for row:int in range(ROWS+1):
  var f:float=float(row)/ROWS
  for side:int in range(2):
   var root:=Vector2(width if side else -width,-46).rotated(motion.pitch*.48)
   var hem:Vector2=hem_right if side else hem_left
   var flow:Vector2=root.lerp(hem,f)
   flow.x+=sin(f*PI)*((front.x*.45+46.) if side else minf(-35.,back.x*.55))
   vertices.append(belt+flow)
   uv.append(Vector2(side,f))
  if row:
   var k:int=row*2
   triangles.append_array(PackedInt32Array([k-2,k-1,k,k,k-1,k+1]))
 var dye:Color=[Color.WHITE,Color("8e4950"),Color("6399dc"),Color("ad75d5")][variant]
 if projecting_hero:
  if skirt_shadow_uv.size()!=uv.size():
   skirt_shadow_uv=Transform2D(0.,Vector2(-2,0))*uv
   skirt_shadow_colors.resize(uv.size())
  for i:int in range(vertices.size()):
   var height:float=(shadow_floor-(base*vertices[i]).y)/shadow_height
   skirt_shadow_colors[i]=Color(clampf(.25+.5*height,0.,1.),uv[i].x,uv[i].y,shadow_opacity)
  draw_set_transform_matrix(floor_projection*base)
  RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),triangles,vertices,skirt_shadow_colors,skirt_shadow_uv,PackedInt32Array(),PackedFloat32Array(),layer[0].get_rid())
 pose_transform(base)
 submit_body(layer,triangles,vertices,PackedColorArray([tint*dye]),uv,tint)

func female_arm(body:Transform2D,i:int,travel:Texture2D,equipment:Array[int],width:float,tint:Color)->void:
 pose_transform(body*motion.upper[i])
 if travel:
  actor_region(travel,Rect2(340.-113.*width,302,226.*width,378),TravelClothes.SLEEVE,tint)
 else:
  skin_piece(6,equipment[2],tint)
  skin_piece(7,equipment[2],tint)
 pose_transform(body*motion.lower[i])
 if equipment[4]:
  skin_piece(4,equipment[4],tint)
 else:
  skin_piece(14 if motion.fists[i] else 10,0,tint)
  if travel:
   actor_region(travel,Rect2(337.5-104.5*width,585,209.*width,313),TravelClothes.GUARD,tint)
  else:
   skin_piece(9,equipment[2],tint)

func cayn_pose(at:Vector2,h:float,dir:int,breath:Vector2,tint:Color,frame:int=0)->void:
 var g:=game
 var scale_px:=h/1790
 var traits:=appearance()
 if traits: scale_px*=traits[13]/175.0
 var base:=Transform2D(0,Vector2(scale_px*dir,scale_px),0,at)
 var equipment:Array[int]=[]
 for s:int in range(6): equipment.append(worn(0,s))
 if g.female:
  female_pose(base,dir,breath,tint,traits,equipment)
  return
 var moving:bool=(frame==28 or (frame!=0 and (g.gait>0 or not g.grounded))) and g.remaining("dash")<=0.
 var pose:=locomotion(0) if moving else []
 var mix:float=pose[0][2] if moving else 0.0
 var flight:=not g.grounded and moving
 var attack:=frame!=0 and g.remaining("attack")>0
 # Timers use the gameplay clock, including hit stop and perfect counters.
 var live:=g.hero==0 and not previewing
 var seated:float=smoothstep(0.,1.,sit_weight) if live and world_actors and frame==0 else 0.
 var drinking:=live and g.remaining("heal")>0
 var sip:=1-g.remaining("heal")/0.94 if drinking else 0.0
 var lift:=sip_lift(sip)
 var recoil:=1-g.remaining("flinch")/0.32 if live else 1.0
 var pain:=smoothstep(0,0.18,recoil)*(1-smoothstep(0.23,1,recoil))
 var stagger:=sin(PI*recoil)*smoothstep(0.18,0.55,recoil)
 var dash:=live and world_actors and frame!=0 and g.remaining("dash")>0
 var evade:=g.roll_progress() if dash else 0.0
 var crouch:float=roll_tuck(evade)
 if dash: base=roll_mount(base,1790.,evade)
 var slide:=sin(TAU*evade)*crouch*(1.-crouch)
 var counter:=g.remaining("riposte")/0.245 if live else 0.0
 var snap:=smoothstep(0,0.27,1-counter)*smoothstep(0.08,0.67,counter)
 var raise_time:=1-g.remaining("guard_raise")/Game.PARRY_MOTION
 var block:=0.0
 if live and not (attack or dash or drinking) and pain==0:
  if counter>0: block=smoothstep(0,0.44,counter)
  else: block=smoothstep(0,0.24,raise_time)*(1-smoothstep(0.52,1,raise_time))
 var guard:=block>0
 var phase:=g.phase() if attack else 0.0
 var heavy:=attack and g.strong
 var rising:=attack and g.combo==2 and not heavy
 var thrust:bool=attack and g.duel.cut in [Duel.Cut.LUNGE,Duel.Cut.REPLY]
 var eclipse:bool=attack and g.duel.cut==Duel.Cut.ECLIPSE
 var hit:=Duel.impact(heavy)
 var windup:=smoothstep(0,hit-0.09,phase)
 var slash:=smoothstep(hit-0.107,hit+0.121,phase)
 var recover:=smoothstep(0.64 if heavy else 0.51,1,phase)
 var grip:=block if guard else smoothstep(0,0.17,phase)*(1-recover)
 var armed:=g.remaining("armed") if live else 0.0
 var manual:=live and (g.axe_out or g.remaining("draw")>0)
 var ready:=(manual or armed>0) and not attack and not dash
 var holster:=1-smoothstep(0.085,0.31,armed)
 var wield:=attack or ready or guard
 var blade:=swing_pose(phase,hit,heavy,g.combo,g.follow_attack) if attack else READY_AXE.lerp(Vector3(DRAW_AXE.x,DRAW_AXE.y,DRAW_AXE.z+TAU),holster)
 if attack and g.linked_phase>0. and phase<.22:
  blade=swing_pose(g.linked_phase,hit,false,g.combo-1,true).lerp(blade,smoothstep(0.,.22,phase))
 var arm_blend:=1.0
 var speed:=smoothstep(0,1,g.gait)
 var roll:=g.stride*TAU*2
 var carry_pose:=Vector3(701,647,1.31)
 carry_pose.y+=6*breath.x
 carry_pose.z+=0.012*breath.y
 carry_pose+=Vector3(19*cos(roll-0.6),-101+22*cos(roll-1.9),-0.36+0.065*sin(roll-2.2))*speed
 if flight:
  carry_pose=carry_pose.lerp(Vector3(723,450,0.76),smoothstep(0,0.22,g.air_time)*(1-smoothstep(0.47,0.77,g.air_time)))
 if attack and g.follow_attack and g.axe_out:
  blade=carry_pose.lerp(blade,smoothstep(0,0.17,phase))
 if attack and g.axe_out:
  blade=blade.lerp(carry_pose,smoothstep(0.77,1,phase))
 if attack and not g.follow_attack:
  arm_blend=smoothstep(0,0.132,phase)
 elif ready and manual:
  var progress:=g.remaining("draw")/Game.DRAW_TIME
  if g.axe_out: progress=1-progress
  var settle:=smoothstep(0.32,1,progress)
  blade=DRAW_AXE.lerp(carry_pose,settle)
  blade.y-=360*sin(PI*settle)
  arm_blend=smoothstep(0,0.32,progress)
 elif ready:
  arm_blend=smoothstep(0,0.085,armed)
  blade.y-=310*sin(PI*holster)
 if guard:
  var cut:=smoothstep(0.08,0.51,raise_time)
  var parry_pose:=Vector3(647+110*cut+27*snap,421-54*cut,0.11+0.81*cut+0.25*snap)
  blade=blade.lerp(parry_pose,block) if ready else DRAW_AXE.lerp(parry_pose,smoothstep(0.28,1,block))
  if not ready: arm_blend=smoothstep(0,0.28,block)
 # Rest the head on the ground before freeing the flask hand.
 var prop:=smoothstep(0,0.22,sip)*(1-smoothstep(0.76,1,sip)) if drinking and manual else 0.0
 blade=blade.lerp(Vector3(783,918,2.84),prop)
 var grasp:=Vector2(382,954)
 var drawn:=wield and arm_blend>=1.0
 var load:=windup*(1-slash)
 var follow_through:=slash*(1-recover)
 var action:=sin(PI*phase) if attack else 0.57*block
 var rest:=(1-mix)*(1-maxf(maxf(grip,crouch),maxf(pain,lift)))
 var inhale:=breath.y/2.35*rest
 var sway:=breath.x*rest
 var hip:=Vector2(0,-913)
 var bend:=0.0
 if moving:
  hip=hip.lerp(joint(pose[1])*(1790.0/247),mix)
  # Pitch the whole spine from the hips. Ease the extra lean out on
  # takeoff and back in on landing without snapping to a jump angle.
  var weight:=smoothstep(0,1,g.gait)
  var contact:=smoothstep(0,0.18,0.18-g.remaining("land")) if g.grounded else 1.0-smoothstep(0,0.135,g.air_time)
  var push:=g.launch_drive()*contact*lerpf(0.24,0.85,g.run_blend)
  var run_pitch:=lerpf(0.085,0.39,g.run_blend)+0.013*cos(2*g.stride*TAU-1.37)
  hip.x+=42*push
  hip.y+=12*push
  run_pitch+=0.148*push
  bend=mix*lerpf(0.175,maxf(weight,push)*run_pitch,contact)
 hip.x+=sway*7+slide*95-pain*106+snap*84+block*28
 hip.x+=follow_through*(139 if heavy else 82)-load*(114 if heavy else 55)
 if wield:
  hip.x-=arm_blend*24*(1-mix)*(1-action)
  hip.y+=arm_blend*22*(1-mix)
  bend+=0.036*arm_blend*(1-mix)
 if heavy:
  hip.y+=46*load+30*follow_through
  bend+=0.055*follow_through
 hip.y+=action*59+pain*42+stagger*60+lift*22
 hip.y+=follow_through*(88 if heavy else 30)+load*32
 bend+=0.016*sway+0.11*slide-0.34*pain+0.18*stagger-0.09*lift
 bend+=0.12*block+0.17*snap+follow_through*(0.43 if heavy else (0.13 if rising else 0.29))
 bend+=load*(0.21 if rising else (-0.22 if heavy else -0.115))
 if thrust:
  hip.x+=105.*follow_through
  hip.y+=71.*load
  bend+=.16*load-.09*follow_through
 elif eclipse:
  hip.y+=145.*load-124.*follow_through
  bend+=.49*load-.62*follow_through
 var rise:=smoothstep(0,0.15,g.air_time) if flight else 0.0
 var soar:=rise*(1-smoothstep(0.36,0.79,g.air_time))
 var absorb:=sin(PI*clampf(1-g.remaining("land")/0.18,0,1)) if moving and g.grounded else 0.0
 bend+=0.12*absorb+0.09*soar-0.055*rise
 hip.y+=42*absorb
 var run_weight:=0.0
 if moving and not (attack or guard or dash):
  var landing:=1.0-smoothstep(0,0.135,g.air_time) if flight else smoothstep(0,0.18,0.18-g.remaining("land"))
  run_weight=smoothstep(0,1,g.gait)*landing
 var beat:float=g.stride*TAU*2
 var twist:=0.0 if not moving or flight or attack or guard else smoothstep(0,1,g.gait)*cos(g.stride*TAU+0.61)
 var pelvis:=Vector2(448,882)
 hip.y=lerpf(hip.y,-175.,seated)
 bend+=.19*seated
 if dash:
  hip=hip.lerp(Vector2(-267,-520),crouch)
  bend=lerpf(bend,1.23,crouch)
 var trunk:=mount(base,pelvis,hip+Vector2(breath.x*3,-breath.y*4)*(1-mix),bend)
 if projecting_hero: soul_heart=trunk*Vector2(464,500)
 var carry:=PI+0.255+0.038*run_weight*sin(beat-1.6)+0.012*sway-0.11*slide+0.09*pain
 var back:=trunk*Transform2D(carry,Vector2(316,384))
 if not drawn and display_arm()!=0: axe_socket(back,equipment[0],tint)
 if attack and not g.duel.ranged: cayn_arc(trunk,phase,hit,heavy,g.combo,g.follow_attack,equipment[0])
 var support_arm:=Transform2D.IDENTITY
 for side:int in range(2):
  var near:=side==1
  # The trailing arm passes behind the hips unless both hands hold the axe.
  if near!=wield:
   # Reuse the two IK chains from the gait solver. Foot, greave and thigh
   # rotate at different joints and all equipment follows the same transform.
   for leg:int in range(2):
    var leg_tint:=tint*(Color(0.74,0.74,0.79) if leg==0 else Color.WHITE)
    var sign_x:=1 if leg==0 else -1
    var relaxed:=rest*.62
    var knee:=Vector2(sign_x*(146-31*relaxed)+action*75,-545)
    var ankle:=Vector2(sign_x*(192-37*relaxed+action*127),-155)
    var angle:=0.0
    if moving:
     var k:=3+leg*3
     knee=knee.lerp(joint(pose[k+1])*(1790.0/247),mix)
     ankle=ankle.lerp(joint(pose[k])*(1790.0/247),mix)
     angle=pose[k][5]*mix
    var start:=hip+Vector2(sign_x*(77-16*relaxed-47*mix-26*twist),0)
    if dash:
     ankle=ankle.lerp(hip+Vector2(110+sign_x*68,306),crouch)
     angle=lerpf(angle,.48,crouch)
    # Fold the knees into the dodge instead of shortening the shins.
    var brace:=maxf(crouch,maxf(action,maxf(stagger,pain))*(1-mix))
    if brace>0:
     var axis:=(ankle-start).normalized()
     var half:=minf(385,(ankle-start).length()*0.5)
     var flex:=sqrt(maxf(0,385*385-half*half))
     var folded:=(start+ankle)*0.5+Vector2(axis.y,-axis.x)*flex
     knee=knee.lerp(folded,brace)
    if seated>0.:
     var foot:Vector2=Vector2(495+sign_x*102,-155)
     ankle=ankle.lerp(foot,seated)
     var leg_axis:Vector2=ankle-start
     var knee_height:float=sqrt(maxf(0.,385.*385.-leg_axis.length_squared()*.25))
     knee=start.lerp(ankle,.5)+Vector2(leg_axis.y,-leg_axis.x).normalized()*knee_height
    var up:=knee-start
    var down:=ankle-knee
    pose_transform(mount(base,Vector2(385,895),start,Vector2(-74,366).angle_to(up),Vector2(1-0.09*relaxed,up.length()/370)))
    skin_piece(3,equipment[3],leg_tint)
    var axis_down:=Vector2(-93,386)
    var shin:=mount(base,Vector2(310,1250),knee,axis_down.angle_to(down),Vector2(1,down.length()/385))
    pose_transform(shin*Transform2D(0,Vector2(0,-7)))
    skin_piece(5,equipment[5],Color(0.04,0.02,0.03,0.48*tint.a),Rect2(190,1190,230,130))
    pose_transform(shin)
    skin_piece(5,equipment[5],leg_tint)
    pose_transform(mount(base,Vector2(219,1635),ankle,angle))
    skin_piece(8,equipment[5],leg_tint)
  if near:
   pose_transform(trunk*Transform2D(0,Vector2(0,10)))
   skin_piece(2,equipment[2],Color(0.08,0.04,0.03,0.44*tint.a),Rect2(250,779,440,220))
   pose_transform(trunk)
   skin_piece(2,equipment[2],tint)
   skin_piece(11,equipment[2],tint)
   # Counter the spine pitch at the base of the neck. The collar stays
   # attached to the chest, while the face and hood share a pivot.
   var neck:=Vector2(486,298)
   var stabilize:=run_weight*(lerpf(-0.04,-0.115,g.run_blend)-0.012*cos(beat-1.63))
   stabilize-=0.018*run_weight*g.launch_drive()
   stabilize-=0.012*sway
   stabilize+=0.36*crouch-0.13*pain+0.09*stagger-0.115*lift
   stabilize+=0.08*load-0.12*follow_through-0.06*snap
   pose_transform(mount(trunk,neck,neck,stabilize))
   skin_piece(1,equipment[1],tint)
   skin_piece(0,equipment[1],tint,FULL_BODY,dir)
   if equipment[1] and not equipment[2]:
    pose_transform(trunk*Transform2D(0,Vector2(0,6)))
    skin_piece(12,equipment[1],Color(0.05,0.03,0.04,0.55*tint.a))
    pose_transform(trunk)
    skin_piece(12,equipment[1],tint)
  var arm_color:=tint if near else tint*Color(0.68,0.68,0.72)
  var socket:=Vector2(353,408) if near else Vector2(503,372)
  var upper_angle:=0.0 if near else -0.14
  var lower_angle:=0.0 if near else -0.27
  if moving:
   var t:=g.stride*TAU
   if flight:
    var takeoff:=smoothstep(0,0.15,g.air_time)
    var spread:=smoothstep(0.32,0.75,g.air_time)
    var drive:=smoothstep(0,1,g.gait)
    var launch_arm:=drive*((0.225+0.61*cos(t+0.61)) if near else (0.31-0.49*cos(t+0.61)))
    var launch_fore:=drive*((-1.21+0.64*cos(t+0.32)) if near else (-0.93-0.53*cos(t+0.32)))
    upper_angle+=mix*lerpf(launch_arm,0.18+0.54*spread if near else -0.07-0.56*spread,takeoff)
    lower_angle+=mix*lerpf(launch_fore,-1.02+0.93*spread if near else -0.68-0.43*spread,takeoff)
   else:
    # Let the wrist trail the elbow on reversal. Rotate the shoulder
    # sockets opposite the pelvis without shifting the planted ankle.
    var drive:=smoothstep(0,1,g.gait)
    var swing:=cos(t+0.61)
    var follow:=cos(t+0.32)
    socket.y+=run_weight*(6.0*cos(beat-1.77)+(7 if near else -7)*sin(t+0.24))
    lower_angle+=run_weight*0.066*sin(beat+0.37)
    socket.x+=(-29 if near else 29)*twist
    upper_angle+=drive*lerpf(0.08+0.32*swing if near else 0.14-0.29*swing,0.225+0.61*swing if near else 0.31-0.49*swing,g.run_blend)
    lower_angle-=0.72*maxf(0,bend-0.162)
    lower_angle+=drive*lerpf(-0.31+0.15*follow if near else -0.12-0.14*follow,-1.21+0.64*follow if near else -0.93-0.53*follow,g.run_blend)
  if not wield:
   socket.y-=7*inhale
   if not near:
    socket.x-=rest*27
    upper_angle+=rest*0.13
    lower_angle+=rest*0.19
   else:
    socket.x+=rest*5
    upper_angle-=rest*0.028
    lower_angle+=rest*0.038
  upper_angle+=0.022*inhale+0.013*sway
  lower_angle-=0.037*sway+0.025*inhale
  if flight:
   upper_angle+=soar*(-0.55 if near else 0.46)
   lower_angle+=soar*(-0.57 if near else 0.55)
  upper_angle+=pain*(0.62 if near else -0.62)
  lower_angle-=0.8*pain+0.36*stagger
  if wield:
   var target:=axe_grip(blade,near)
   var to_grip:=target-socket
   var upper_bone:=Vector2(-36,233)
   var fore:=grasp-Vector2(317,641)
   var a:=upper_bone.length()
   var b:=fore.length()
   var d:=clampf(to_grip.length(),absf(a-b)+1,a+b-1)
   # Let the shoulder follow the last few pixels of a fully extended cut.
   socket+=(to_grip-to_grip.normalized()*d)*arm_blend
   var opening:=acos(clampf((d*d+a*a-b*b)/(2*d*a),-1,1))
   var raised:=to_grip.angle()+opening-upper_bone.angle()
   var distal:=(target-socket-upper_bone.rotated(raised)).angle()-fore.angle()
   upper_angle=lerp_angle(upper_angle,raised,arm_blend)
   lower_angle=lerp_angle(lower_angle,distal,arm_blend)
  if dash:
   upper_angle=lerp_angle(upper_angle,-.64 if near else -.9,crouch)
   lower_angle=lerp_angle(lower_angle,-1.98,crouch)
  if seated>0.:
   upper_angle=lerp_angle(upper_angle,-.38,seated)
   lower_angle=lerp_angle(lower_angle,-1.34,seated)
  if drinking and near:
   # Solve the two arm links towards the lips in local torso space.
   var mouth:=Vector2(649,282)
   var hand_path:=Vector2(369,943).lerp(mouth,lift)+Vector2(148,35)*sin(lift*PI)
   if manual:
    var sip_motion:=smoothstep(0.12,0.36,sip)*(1-smoothstep(0.62,0.9,sip))
    hand_path=axe_grip(blade,true).lerp(mouth,sip_motion)+Vector2(109,16)*sin(sip_motion*PI)
   var delta:=hand_path-socket
   var reach:=clampf(delta.length(),77,542)
   var opening:=acos(clampf((reach*reach+236*236-306*306)/(472*reach),-1,1))
   upper_angle=delta.angle()+opening-Vector2(-36,233).angle()
   lower_angle=(delta-Vector2(-36,233).rotated(upper_angle)).angle()-Vector2(52,302).angle()
  var shoulder:=Vector2(353,408)
  var elbow:=Vector2(317,641)
  var upper:=mount(trunk,shoulder,socket,upper_angle)
  var lower:=mount(upper,elbow,elbow,lower_angle-upper_angle)
  if drawn and not (drinking and near):
   assert((lower*grasp).distance_to(trunk*axe_grip(blade,near))<0.01*maxf(1,scale_px))
  pose_transform(upper)
  skin_piece(7,equipment[2],arm_color)
  skin_piece(6,equipment[2],arm_color)
  if not near: support_arm=lower
  if near and drawn:
   axe_socket(trunk*Transform2D(blade.z,Vector2(blade.x,blade.y)),equipment[0],tint)
   # The shaft passes behind the knuckles on both sides.
   pose_transform(support_arm)
   skin_piece(4 if equipment[4] else 10,equipment[4],tint*Color(0.77,0.77,0.82),Rect2(grasp-Vector2(69,60),Vector2(138,128)))
  pose_transform(lower)
  if equipment[4]: skin_piece(9,equipment[2],arm_color)
  skin_piece(4 if equipment[4] else 10,equipment[4],arm_color)
  if near and drinking:
   var tip:=smoothstep(0.19,0.33,sip)*(1-smoothstep(0.59,0.78,sip))
   var hand:=lower*Vector2(369,943)
   var bottle:=Transform2D((-.15-1.79*tip-.065*sin(sip*41.)*tip)*dir,Vector2(scale_px*dir,scale_px),0,hand)
   pose_transform(bottle)
   var fade:=smoothstep(0,0.08,sip)*(1-smoothstep(0.88,1,sip))
   if manual: fade=smoothstep(0.12,0.24,sip)*(1-smoothstep(0.78,0.9,sip))
   draw_flask(Rect2(-69,-112,138,179),sip,Color(tint,tint.a*fade))
 canvas.draw_set_transform(Vector2.ZERO)


const BAG_FOOT:=Vector2(825,795)
func bag_scale()->float:
 # Leave room for the name and level even at the maximum custom height.
 if game.shop_hero()!=0: return 1.07
 return 1.07/maxf(1.,appearance()[13]/175.)

var bag_portrait:ImageTexture
var bag_look:Array=[]

func fitting(id:int)->void:
 var factor:float=bag_scale()
 var anchor:Vector2=BAG_FOOT
 if id==0 and game.playing_beta():
  draw_mfu(anchor,626.0*factor*appearance()[13]/175.0,0,Color.WHITE,MfuPose.FRONT,0.0)
  return
 if id==0 and fitting_front.visible:
  if display_arm()!=0:
   var unit:float=626.*factor/1790.*appearance()[13]/175.
   var grip:=anchor+Vector2(-218,-1290)*unit
   var arm:int=display_arm()
   var mount_point:=Transform2D(PI+.48,Vector2.ONE*unit,0.,grip)
   motion.weapon.draw_part(canvas,mount_point,arm,OriginWeapon.DYE[worn(0,0)])
   canvas.draw_set_transform(Vector2.ZERO)
  return
 if id==1:
  eva_pose(anchor-Vector2(2,0)*factor,626*factor,0,Color.WHITE)
  return
 if id==0:
  cayn_pose(anchor+Vector2(18,0)*factor,626*factor,1,breathing(0,clock+0.75),Color.WHITE)
  return
 var scale_px:=1.32*factor
 var base:=Transform2D(0,Vector2.ONE*scale_px,0,anchor-Vector2(2,619)*factor-Vector2(150*scale_px,0))
 var weapon:=worn(id,0)
 var hood:=worn(id,1)
 var chest:=worn(id,2)
 var legs:=worn(id,3)
 var gloves:=worn(id,4)
 var boots:=worn(id,5)
 canvas.draw_set_transform_matrix(base)
 var body:=fitting_body(id,weapon>0)
 if legs and id>0:
  # Preserve the cut of long dresses. Fade the fabric dye at the waist and hem.
  var start:float=[0,178,171,190,189][id]
  var stop:float=[0,385,385,416,420][id]
  for k:int in range(96):
   var row:=472.0*k/96
   var weight:=smoothstep(start,start+40,row)*(1-smoothstep(stop-35,stop,row))
   var tint:=Color.WHITE.lerp(DYES[legs],0.56*weight)
   canvas.draw_texture_rect_region(body,Rect2(0,row,300,472.0/96+0.15),Rect2(0,k*1573.0/96,1000,1573.0/96),tint)
 else:
  canvas.draw_texture_rect_region(body,Rect2(0,0,300,472),Rect2(Vector2.ZERO,body.get_size()))
 if boots and id!=4: fitting_pair(id,5,boots,base)
 if chest: gear_icon(id,2,chest,PLATE_FIT[id])
 if hood: gear_icon(id,1,hood,COWL_FIT[id])
 if gloves: fitting_pair(id,4,gloves,base)
 if weapon and id==1:
  canvas.draw_set_transform_matrix(base*Transform2D(-0.025,Vector2(175,197)))
  gear_icon(id,0,weapon,Rect2(49,274,-98,-279))
 elif weapon and id>1:
  var left:float=[0,0,188,222,211][id]
  gear_icon(id,0,weapon,Rect2(left,97,77 if id==4 else 64,313))
 canvas.draw_set_transform(Vector2.ZERO)

func sample_icon(id:int,slot:int,n:int,p:Vector2,h:float)->void:
 if slot==0 and (id==0 or (id==1 and n==0)):
  var arm:int=n-Game.ARM_ENTRY if n>=Game.ARM_ENTRY else (display_arm() if id==0 else 2)
  if n>=Game.ARM_ENTRY: n=game.item(id,0)
  if arm!=1 or n==0:
   var source:Rect2=ARM_REGIONS[arm]
   var size:Vector2=source.size*h/maxf(source.size.x,source.size.y)
   var shade:Color=[Color.WHITE,Color("ffb0ac"),Color("b1dcff"),Color("e0bcff")][n]
   var item:=MagicItems.origin(arm)
   if item>=0: MagicItems.draw(canvas,item,Rect2(p-Vector2.ONE*h*.5,Vector2.ONE*h),clock,shade)
   else: canvas.draw_texture_rect_region(ORIGIN_ARMS,Rect2(p-size*.5,size),source,shade)
   return
 if id==0 and slot>0:
  if slot==1 and n==0 and game.playing_beta():
   canvas.draw_texture_rect(current_mfu_portrait(),Rect2(p-Vector2.ONE*h*.5,Vector2.ONE*h),false)
   return
  if slot==1 and n==0 and game.female and bag_portrait and bag_look==appearance():
   canvas.draw_texture_rect(bag_portrait,Rect2(p-Vector2.ONE*h*.5,Vector2.ONE*h),false)
   return
  if game.female and n==0 and slot in [2,3,4,5]:
   var style:int=appearance()[Game.CLOTHING]
   if style<4:
    var region:Rect2=TravelClothes.CHEST
    if slot==3: region=TravelClothes.THIGH
    if slot==4: region=TravelClothes.GUARD
    if slot==5: region=TravelClothes.FOOT
    var extent:Vector2=region.size*h/maxf(region.size.x,region.size.y)
    canvas.draw_texture_rect_region(TravelClothes.sheet(style),Rect2(p-extent*.5,extent),region)
    return
  var clip:Rect2=ICON_AREA[slot]
  var scale_px:=h/maxf(clip.size.x,clip.size.y)
  canvas.draw_set_transform(p-clip.get_center()*scale_px,0,Vector2.ONE*scale_px)
  skin_piece(10 if slot==4 and n==0 else slot,n,Color.WHITE,clip)
  if slot==2: skin_piece(7,n,Color.WHITE,clip)
  if slot==5: skin_piece(8,n,Color.WHITE,clip)
  if slot==1: skin_piece(0,n,Color.WHITE,clip)
  canvas.draw_set_transform(Vector2.ZERO)
  return
 if n==0:
  if slot==0:
   MagicItems.draw(canvas,id+1,Rect2(p-Vector2.ONE*h*.5,Vector2.ONE*h),clock)
  else:
   var original:Rect2=eva_bounds if id==1 and eva_bounds.has_area() else PORTRAITS[id]
   var extent:=original.size*h/original.size.y
   canvas.draw_texture_rect_region(EVA_ICON if id==1 else cast_art,Rect2(p-extent*.5,extent),original)
  return
 var ratio:float=[0.6,0.71,0.86,0.41,0.39,0.27][slot]
 if slot==0: ratio=[0.64,0.41,0.25,0.27,0.38][id]
 var size:=Vector2(h*ratio,h)
 if slot>=4:
  size.x*=2
  var rect:=Rect2(p-size/2,size)
  if slot==4: icon(20,Rect2(184,(n-1)*156.75,114,151),rect)
  else: icon(19,Rect2(448,(n-1)*209,112,205),rect)
 else: gear_icon(id,slot,n,Rect2(p-size/2,size))

const EQUIPMENT_TONES:=[Color("c5cad1"),Color("c87570"),Color("87b7d5"),Color("b29aca")]
const IRON:=Color("858589")

# Keep the world visible at the focal point and darken only the reading edges.
func menu_wash(axis:float,opacity:float,vignette:float=1.,clear_width:float=0.)->void:
 box(FULL,Color("030304",opacity))
 var glow_area:=Rect2(axis-500,-170,1000,1220)
 canvas.draw_texture_rect(glow,glow_area,false,Color("c4c6cf",.085))
 canvas.draw_texture_rect(atmosphere.noise,FULL,false,Color(WHITE,.022))
 var edge:Color=Color("050505",vignette*238./255.)
 wash(Rect2(0,0,axis,900),edge,Color("05050500"),false)
 var fade_start:float=axis+clear_width
 wash(Rect2(fade_start,0,1600-fade_start,900),Color("05050500"),edge,false)
 wash(Rect2(0,0,1600,181),Color(Color.BLACK,vignette*206./255.),Color("00000000"))
 wash(Rect2(0,655,1600,245),Color("00000000"),Color(Color.BLACK,vignette*236./255.))

func inventory_surface(rect:Rect2)->void:
 veil(rect,.64,54.)
 wash(rect,Color("10111335"),Color("00000088"))
 rule(Vector2(rect.get_center().x,rect.position.y),rect.size.x,STROKE)
 rule(Vector2(rect.get_center().x,rect.end.y),rect.size.x,STROKE)

func inventory_backdrop()->void:
 menu_wash(510,.14)
 wash(Rect2(685,0,450,900),Color("02020300"),Color("020203dc"),false)
 box(Rect2(1135,0,465,900),Color("020203dc"))
 menu_embers(true)
 # Recuperar la emisión del ojo tras el velo de descanso, antes de mover el texto.
 if game.seated and active_camp_rect.has_area():
  var relief:Rect2=active_camp_rect
  relief.position-=menu_layer.position
  draw_camp_eye(relief,camp_heat())
 if camp_slide!=0.: canvas.draw_set_transform(Vector2(24.*camp_slide*absf(camp_slide),0.))

func inscription(value:String,at:Vector2,width:float,size:int=24,ink:Color=IVORY)->void:
 heading(value,at,size,ink,width,HORIZONTAL_ALIGNMENT_CENTER)
 var seal:=at+Vector2(width*.5,19)
 rule(seal,width,Color(WHITE,.29))

func bag_vitals(at:Vector2)->void:
 var beat:float=(1.-smoothstep(.19,.34,vitals.hp))*pow(.5+.5*sin(vitals.time*8.4),4)
 var kick:float=pow(vitals.hit,3)
 var hp:=at+vital_shake(kick)
 vital_bars(hp,beat,kick)
 draw_stamina_ring(at+Vector2(305,11))

func bag_footer(equipment:bool)->void:
 rule(Vector2(800,822),1530,STROKE)
 if game.bag_page!=Game.BagPage.ATTRIBUTES:
  bag_vitals(Vector2(68,851))
 var x:float=1530.
 x-=key_hint(Vector2(x,865),hud_binding(&"equipment_cancel") if hud_device>=0 else "Esc",tr("Salir"),18)+42.
 if equipment:
  if game.focus>=Game.SLOTS.size():
   x-=key_hint(Vector2(x,865),hud_binding(&"equipment_confirm") if hud_device>=0 else "Intro",tr("Equipar"),18)+42.
  x-=key_hint(Vector2(x,865),"← ↑ ↓ →",tr("Seleccionar"),18)+42.
 elif game.bag_page==Game.BagPage.BLESSINGS:
  key_hint(Vector2(x,865),"← ↑ ↓ →",tr("Seleccionar"),18)
 elif game.bag_page==Game.BagPage.PASSIVES:
  key_hint(Vector2(x,865),"↑ ↓",tr("Seleccionar"),18)

func tab_key(rect:Rect2,action:StringName,mouse:Vector2,enabled:bool=true)->void:
 var push:float=ui.pulse(rect,action) if enabled else 0.
 var warmth:float=ui.weight(rect,rect.has_point(mouse)) if enabled else 0.
 var at:=rect.get_center()+Vector2.DOWN*2.*push
 var label:String=hud_binding(action)
 var size:=Vector2(32 if label.length()>1 else 22,22)
 if push+warmth>0.: shine(at,26.,Color(UI_ACCENT,.23*warmth+.37*push))
 if hud_device<0:
  var side:float=draw_key_label(at,label,true)
  if not enabled:
   box(Rect2(at-Vector2.ONE*side*.5,Vector2.ONE*side),Color(Color.BLACK,.5))
  return
 box(Rect2(at-size*.5,size).grow(warmth-push),Color("c7c2b8").lerp(UI_ACCENT,warmth).lerp(WHITE,push) if enabled else PATINA)
 canvas.draw_string(font,at+Vector2(-size.x*.5,5),label,HORIZONTAL_ALIGNMENT_CENTER,size.x,15,Color("101011"))

func currency(amount:String,end:Vector2,size:int,tint:Color,prefix:String="",pulse:bool=false)->float:
 var gaining:bool=pulse and game.panel=="inventory" and soul_gain>0
 # Reservar el ancho del saldo final mantiene la llama y el nivel fijos durante el recuento.
 var width:float=ceilf(soul_digits.get_string_size(amount,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x)
 if gaining: amount=str(soul_display)
 var flame_size:int=roundi(size*.75)
 var amount_at:=end-Vector2(width,0)
 var flare:float=sin(PI*soul_progress) if gaining else 0.
 draw_soul_flame(amount_at-Vector2(0,1),flame_size,flare)
 var left:float=amount_at.x-1.3*flame_size
 if gaining: draw_soul_gain(end-Vector2(0,27),size,flare,true)
 if not prefix.is_empty():
  txt(prefix,Vector2(left-412,end.y),size,tint,2,400,true)
 soul_text(amount_at,amount,size,tint)
 return left

func equipment_header(id:int)->void:
 var flame_left:float=currency(game.balance(),Vector2(1530,53),22,PEARL,"",true)
 var level_text:String=tr("Nivel %d")%game.level()
 var level_x:float=flame_left-24.-ceilf(font.get_string_size(level_text,0,-1,17).x)
 txt(game.hero_name(id),Vector2(908,53),22,PEARL,2,level_x-908.-46.,true)
 diamond(Vector2(level_x-23.,46),3.,IRON)
 txt(level_text,Vector2(level_x,52),17,SILVER)

func bag_header(mouse:Vector2)->void:
 var g:=game
 if g.panel=="camp_stats":
  inventory_backdrop()
  heading(g.title,Vector2(988,42),23,IVORY,350)
  currency(g.balance(),Vector2(1558,42),19,PEARL)
  return
 menu_wash(BAG_FOOT.x,.89)
 menu_embers(false,true)
 rule(Vector2(800,78),1560,STROKE)
 tab_key(Game.bag_key(-1),&"bag_prev",mouse)
 tab_key(Game.bag_key(1),&"bag_next",mouse)
 equipment_header(g.hero)
 bag_footer(g.bag_page==0)
 for i:int in range(Game.PAGES_BAG.size()):
  var tab:Rect2=Game.bag_tab(i)
  if g.bag_page!=i: ui_tile(tab,false,tab.has_point(mouse))
  tab_label(tr(Game.PAGES_BAG[i]),tab,19,IVORY if i==g.bag_page or tab.has_point(mouse) else SILVER)
 var active:=Game.bag_tab(g.bag_page)
 active.position.x=bag_marker_x-active.size.x*.5
 # This underline already follows the page transition.
 canvas.draw_texture_rect(glow,active,false,Color(UI_ACCENT,.13))
 rule(Vector2(bag_marker_x,active.end.y-2),active.size.x,Color(UI_ACCENT,.74))

const BOON_UNITS:=["","",""," / s",""," ms"]
const BOON_HINTS:=[
 "Aumenta el daño del arma a partir del acabado Escarcha.",
 "Recuperas energía al beber de un frasco.",
 "Recuperas energía adicional al desviar un ataque.",
 "Acelera la recuperación de energía por segundo.",
 "El tercer golpe de la cadena inflige daño adicional.",
 "Prolonga la inmunidad después de recibir un golpe."
]

var blessing_rim:PackedVector2Array=make_blessing_rim()

static func make_blessing_rim()->PackedVector2Array:
 var rim:=PackedVector2Array()
 const TOOTH:=[Vector2(-13,-55),Vector2(-9,-57),Vector2(-6,-66),Vector2(6,-66),Vector2(9,-57),Vector2(13,-55)]
 for i:int in range(12):
  for point:Vector2 in TOOTH:
   rim.append(point.rotated(i*TAU/12.))
 rim.append(rim[0])
 return rim

func blessing_seal(at:Vector2,radius:float,id:int)->void:
 if id==Game.Blessing.EXTRA_FLASKS:
  var flask_size:=Vector2(1.54,2.)*radius
  draw_flask(Rect2(at-flask_size*.5,flask_size),0.,WHITE)
  return
 if id==Game.Blessing.SOUL_CALL:
  var size:int=roundi(radius*1.5)
  draw_soul_flame(at+Vector2(.86,.43)*size,size,0.)
  return
 if id==Game.Blessing.DASH:
  eclipse(at,radius)
  return
 shine(at,radius*3.2,Color(UI_ACCENT,.21))
 canvas.draw_arc(at,radius,0.,TAU,56,SILVER,1.3,true)
 for rise:float in [-.46,.04]:
  var tip:Vector2=at+Vector2.UP*rise*radius
  for side:int in [-1,1]:
   canvas.draw_line(tip,tip+Vector2(side*.55,.36)*radius,IVORY,2.,true)
 diamond(at+Vector2.UP*radius*.58,radius*.14,UI_ACCENT)

func blessing_lock(at:Vector2,size:float,ink:Color)->void:
 canvas.draw_arc(at+Vector2.UP*size*.18,size*.46,PI,TAU,20,ink,size*.14,true)
 canvas.draw_rect(Rect2(at+Vector2(-.68,-.18)*size,Vector2(1.36,.98)*size),ink)
 diamond(at+Vector2.DOWN*size*.28,size*.21,OBSIDIAN)

func blessing_gear(at:Vector2,zoom:float,ink:Color,id:int)->void:
 canvas.draw_set_transform(at,0.,Vector2.ONE*zoom)
 shine(Vector2.ZERO,94.,Color(ink,.29))
 canvas.draw_colored_polygon(blessing_rim,Color(ink,.19))
 canvas.draw_polyline(blessing_rim,ink,1.35,true)
 canvas.draw_circle(Vector2.ZERO,51.,OBSIDIAN)
 canvas.draw_arc(Vector2.ZERO,51.,0.,TAU,96,ink,1.5,true)
 canvas.draw_arc(Vector2.ZERO,47.,0.,TAU,96,Color(ink,.45),.9,true)
 for i:int in 12:
  var spoke:Vector2=Vector2.UP.rotated(i*TAU/12.)
  canvas.draw_line(spoke*56.,spoke*62.,Color(ink,.66),1.6,true)
  diamond(spoke*47.,3.4 if i%3==0 else 1.5,ink)
 shine(Vector2.ZERO,46.,Color(ink,.23))
 if id>=0: blessing_seal(Vector2.ZERO,21.,id)
 canvas.draw_set_transform(Vector2.ZERO)

func blessing_caption(label:String,at:Vector2,ink:Color)->void:
 var size:int=16
 while size>10 and serif.get_string_size(label,0,-1,size).x>128.: size-=1
 draw_text_face(serif,label,at-Vector2(65,0),size,ink,HORIZONTAL_ALIGNMENT_CENTER,130.)

func blessing_slots(mouse:Vector2)->void:
 var slot:int=game.blessing_cursor
 var selected:int=game.selected_blessing
 var jump:bool=selected==Game.Blessing.DOUBLE_JUMP
 var equipped:int=game.equipped_blessings.find(selected)
 var soul_call:bool=selected==Game.Blessing.SOUL_CALL
 var extra_flasks:bool=selected==Game.Blessing.EXTRA_FLASKS
 var names:Array[String]=[tr("Paso de sombra"),tr("Doble salto"),tr("Llamada de almas"),tr("Reserva del alba")]
 var unavailable:String=tr("No disponible")
 equipment_figure(game.hero)
 bag_section(tr("Engranajes"),146,"%d / %d"%[Game.BLESSING_SLOTS.size()-game.equipped_blessings.count(-1),Game.BLESSING_SLOTS.size()])
 for i:int in Game.BLESSING_SLOTS.size():
  var cell:Rect2=Game.blessing_slot(i)
  var lift:float=selection_cell(cell,i==slot,cell.has_point(mouse))
  var ink:Color=IRON.lerp(UI_ACCENT,lift)
  var worn:int=game.equipped_blessings[i]
  var hub:Vector2=cell.get_center()+Vector2.UP*12.
  blessing_gear(hub,.77+.04*lift,ink,worn)
  middle(Game.BLESSING_SLOTS[i],cell.position+Vector2(17,21) if worn>=0 else hub+Vector2.DOWN*8.,14 if worn>=0 else 24,ink,true)
  var caption:String=tr("Vacío") if worn<0 else names[worn]
  blessing_caption(caption,cell.position+Vector2(69,138),SILVER if worn<0 else UI_ACCENT)
 focus_frame(Game.blessing_slot(slot),&"blessing_frame")
 bag_section(tr("Bendiciones"),365,"%d / %d"%[Game.UNLOCKED_BLESSINGS.size(),Game.BLESSING_COUNT])
 for id:int in Game.BLESSING_COUNT:
  var card:Rect2=Game.blessing_card(id)
  selection_cell(card,id==selected,card.has_point(mouse))
  var center:Vector2=card.get_center()+Vector2.UP*10.
  var unlocked:bool=id in Game.UNLOCKED_BLESSINGS
  var label:String=unavailable
  if unlocked:
   label=names[id]
   canvas.draw_arc(center,19.,0.,TAU,48,Color(UI_ACCENT,.5 if id==selected else .22),1.,true)
   blessing_seal(center,12.,id)
   var gear:int=game.equipped_blessings.find(id)
   if gear>=0: middle(Game.BLESSING_SLOTS[gear],card.position+Vector2(119,22),14,UI_ACCENT,true)
  else:
   blessing_lock(card.get_center(),13.,SILVER if id==selected else Color(IRON,.58))
  if unlocked: blessing_caption(label,card.position+Vector2(69,65),UI_ACCENT if id==selected else PEARL)
 focus_frame(Game.blessing_card(selected),&"blessing_card")
 var detail:=Rect2(1072,118,480,692)
 wash(detail,Color("151518db"),Color("050507de"))
 canvas.draw_rect(detail,Color(UI_ACCENT,.26),false,1.)
 for corner:Vector2 in [detail.position,detail.end,Vector2(1072,810),Vector2(1552,118)]:
  diamond(corner,4.,UI_ACCENT)
 if selected not in Game.UNLOCKED_BLESSINGS:
  heading(tr("Bloqueada"),Vector2(1089,151),15,SILVER,446.,HORIZONTAL_ALIGNMENT_CENTER)
  inscription(unavailable,Vector2(1089,199),446,25)
  blessing_gear(Vector2(1312,326),1.38,IRON,-1)
  blessing_lock(Vector2(1312,326),36.,SILVER)
  middle(tr("Esta bendición aún no está disponible."),Vector2(1312,518),18,SILVER,true)
  return
 var state:String=tr("Desbloqueada")
 var action:String=tr("Equipar")
 if equipped>=0:
  state=tr("Equipada en el engranaje %s")%Game.BLESSING_SLOTS[equipped]
  action=tr("Retirar") if equipped==slot else tr("Mover aquí")
 if game.equipped_blessings[slot]>=0 and equipped!=slot:
  action=tr("Intercambiar") if equipped>=0 else tr("Sustituir")
 heading(state,Vector2(1089,151),15,UI_ACCENT,446.,HORIZONTAL_ALIGNMENT_CENTER)
 tab_key(Game.blessing_key(-1),&"filter_prev",mouse)
 tab_key(Game.blessing_key(1),&"filter_next",mouse)
 inscription(names[selected],Vector2(1134,199),356,25)
 blessing_gear(Vector2(1312,326),1.38,UI_ACCENT,selected)
 var occupant:int=game.equipped_blessings[slot]
 var target:String=tr("Engranaje %s")%Game.BLESSING_SLOTS[slot]
 inscription(target+" · "+(names[occupant] if occupant>=0 else tr("Vacío")),Vector2(1134,466),356,18)
 var description:String=tr("Cruza al enemigo con un impulso fugaz. El filo de su ataque seguirá de frente. Los golpes de área aún pueden alcanzarte.")
 if extra_flasks:
  description=tr("Aumenta de 3 a 5 el límite de pociones. Descansa para llenarlas. Al retirar la bendición, perderás las que superen el límite de 3.")
 elif soul_call:
  description=tr("Las almas de los enemigos caídos vuelan hacia ti desde cualquier punto de la zona. Las de las estatuas permanecen en su lugar.")
 elif jump:
  description=tr("El aire sostiene tus pasos un instante. Vuelve a saltar durante el ascenso para ganar altura. Solo podrás repetirlo al tocar tierra.")
 canvas.draw_multiline_string(serif,Vector2(1100,518),description,HORIZONTAL_ALIGNMENT_CENTER,424,18,4,PEARL)
 rule(Vector2(1312,608),445,STROKE)
 var binding:String=hud_binding(&"jump" if jump else Game.TOGGLE_GAIT)
 if jump and binding.is_empty() and hud_device>=0: binding=tr("LS ↑")
 if soul_call or extra_flasks:
  middle(tr("Efecto pasivo"),Vector2(1312,648),18,SILVER,true)
 else:
  key_hint(Vector2(1312,648),binding,tr("Pulsar dos veces"),18,true)
 var cost:String=tr("Resistencia · %d en tierra")%roundi(Game.EVA_DASH_COST)
 if jump or soul_call or extra_flasks:
  cost=tr("Sin coste de resistencia")
 elif game.playing_beta():
  middle(tr("Al trote, junto a un rival o en el aire"),Vector2(1312,710),15,SILVER,true)
  cost=tr("Resistencia · %d en tierra · %d en el aire")%[roundi(Game.EVA_DASH_COST),roundi(Game.MFU_AIR_DASH_COST)]
 middle(cost,Vector2(1312,684),17,SILVER,true)
 ui_tile(Game.BLESSING_ACTION,true,Game.BLESSING_ACTION.has_point(mouse),&"blessing_action")
 key_hint(Game.BLESSING_ACTION.get_center()+Vector2.DOWN*6.,hud_binding(&"equipment_confirm"),action,19,true)
 if game.save_failed: middle(tr("No se pudo guardar el cambio."),Vector2(1312,815),16,PEARL,true)

func passive_slots()->void:
 var g:=game
 equipment_figure(g.hero)
 var active:int=0
 for i:int in range(Game.SLOTS.size()):
  var row:=Game.passive_row(i)
  var at:=row.position
  var variant:int=g.item(g.hero,i)
  var amount:int=boon_amount(i,variant)
  if amount>0: active+=1
  var lift:float=selection_cell(row,i==g.passive_cursor,false)
  sample_icon(g.hero,i,variant,at+Vector2(42,43),64.+6.*lift)
  txt(tr(Game.SLOTS[i]),at+Vector2(87,35),19,WHITE,0,225,true)
  txt(tr(Game.BOONS[i]),at+Vector2(87,62),16,SILVER,0,335)
  txt("+%d"%amount+BOON_UNITS[i] if amount else "—",at+Vector2(303,35),17,UI_ACCENT if amount else IRON,2,109)
 bag_section(tr("Pasivas"),146,"%d / %d"%[active,Game.SLOTS.size()])
 var slot:int=g.passive_cursor
 focus_frame(Game.passive_row(slot),&"boon_frame")
 var worn_id:int=g.item(g.hero,slot)
 var axis:=Vector2(1312,347)
 middle(tr("ACTIVA") if boon_amount(slot,worn_id)>0 else tr("INACTIVA"),Vector2(1312,151),15,UI_ACCENT,true)
 inscription(tr(Game.BOONS[slot]),Vector2(1089,199),446,25)
 shine(axis,147,Color(EQUIPMENT_TONES[worn_id],.17))
 canvas.draw_arc(axis,103,0,TAU,100,STROKE,1.,true)
 for i:int in range(4): diamond(axis+Vector2.UP.rotated(i*PI*.5)*103,4.,SILVER)
 sample_icon(g.hero,slot,worn_id,axis,122.+24.*ui.reveal(&"boon",slot))
 canvas.draw_multiline_string(serif,Vector2(1100,494),tr(BOON_HINTS[slot]),HORIZONTAL_ALIGNMENT_CENTER,424,18,3,PEARL)
 rule(Vector2(1312,553),445,STROKE)
 for n:int in range(4):
  var y:float=593+n*43
  var tint:Color=UI_ACCENT if worn_id==n else SILVER
  if worn_id==n: diamond(Vector2(1111,y-6),4.,tint)
  txt(tr(FINISHES[n]),Vector2(1130,y),18,tint,0,200,true)
  if worn_id==n: txt(tr("Equipado"),Vector2(1300,y),15,tint)
  txt("+%d"%boon_amount(slot,n)+BOON_UNITS[slot],Vector2(1400,y),18,tint,2,119)
 middle(tr("Cambia el acabado en la armería de Osario."),Vector2(1312,781),16,SILVER,true)

func update_bag_portrait(traits:Array)->void:
 if bag_look!=traits:
  var bust:Image=initial_portrait(traits,3,true)
  bust.fix_alpha_edges()
  bust.generate_mipmaps()
  bag_portrait=ImageTexture.create_from_image(bust)
  bag_look=traits.duplicate()

const STAT_SUMMARY:=["Vida máxima","Golpe fuerte","Energía / s","Curación por frasco","Energía máxima"]

func inventory_stats()->void:
 var g:=game
 equipment_figure(g.hero)
 bag_section(tr("Estado"),145,tr("Nivel %d")%g.level())
 bag_vitals(Vector2(68,210))
 bag_section(tr("Combate"),315)
 var labels:Array=[tr("Ataque ligero"),tr("Ataque fuerte"),tr("Desvío")]
 for i:int in range(3):
  var y:float=397+72*i
  txt(labels[i],Vector2(68,y),18,PEARL)
  var cost:int=Game.PARRY_COST if i==2 else g.attack_cost(i==1)
  txt(tr("%d de energía")%cost,Vector2(287,y),17,SILVER,2,215)
 bag_section(tr("Siguiente nivel"),628)
 var price:int=g.level_price()
 var capped:bool=g.level()-1>=Game.STAT_CAP*Game.ATTRIBUTES.size()
 if capped:
  txt(tr("Nivel máximo"),Vector2(68,696),19,PEARL)
 else:
  txt(tr("Almas necesarias"),Vector2(68,692),18,SILVER)
  currency(str(price),Vector2(502,692),19,PEARL)
  box(Rect2(68,716,434,4),STROKE)
  box(Rect2(68,716,434*minf(1.,float(g.souls)/price),4),PEARL)
  var missing:int=maxi(0,price-g.souls)
  txt(tr("Faltan %d almas")%missing if missing else tr("Sube de nivel en la hoguera"),Vector2(68,762),17,SILVER if missing else UI_ACCENT)
 inscription(tr("Atributos"),Vector2(1090,145),444,25,UI_ACCENT)
 txt(tr("Atributo y efecto"),Vector2(1100,207),15,SILVER)
 txt(tr("Actual / próximo"),Vector2(1360,207),15,SILVER,2,163)
 for i:int in range(Game.ATTRIBUTES.size()):
  var y:float=253+i*72
  txt(tr(Game.ATTRIBUTES[i]),Vector2(1100,y),19,WHITE,0,290,true)
  txt(tr("Rango %d")%g.ranks[i],Vector2(1360,y),17,WHITE,2,163)
  txt(tr(STAT_SUMMARY[i]),Vector2(1100,y+25),16,SILVER,0,269)
  var prefix:String="+" if i==1 else ""
  var has_next:bool=g.ranks[i]<Game.STAT_CAP
  var current:int=g.effect(i)
  txt(prefix+str(current),Vector2(1370,y+25),17,PEARL,2,95 if has_next else 153)
  if has_next:
   var projected:int=g.effect(i,1)
   var tint:Color=UI_ACCENT if projected>current else PEARL
   direction_arrow(Vector2(1478,y+19),Vector2.RIGHT,tint)
   txt(prefix+str(projected),Vector2(1491,y+25),17,tint,2,32)
  rule(Vector2(1312,y+41),440,STROKE)
 txt(tr("Ruptura de guardia"),Vector2(1100,625),17,SILVER)
 txt("+%d%%"%g.guard_bonus(),Vector2(1385,625),17,PEARL,2,138)
 load_summary(g.hero,0.)

func stat_gain_age(key:Variant,value:int)->float:
 if not ui.values.has(key) or value<ui.values[key]:
  ui.values[key]=value
  ui.starts[key]=ui.time-2.
  return 2.
 return 2. if ui.instant else ui.age(key,value)

func stat_glimmer(center:Vector2,t:float,width:float,rise:float)->float:
 if t>=1.: return 0.
 var light:float=smoothstep(0.,.1,t)*(1.-smoothstep(.15,1.,t))
 var spread:float=1.-pow(1.-t,3.)
 shine(center,width*.82,Color(UI_ACCENT,.36*light))
 rule(center+Vector2(0,16),width*2.*spread,Color(UI_ACCENT,.85*light))
 for j:int in range(10):
  var side:float=-1. if j%2==0 else 1.
  var pos:Vector2=center+Vector2(side*width*(.22+.077*j)*spread,14.-rise*t*(.55+.45*sin(j*4.+1.)))
  var spark:float=light*(.65+.35*cos(j*3.+t*12.))
  shine(pos,9.,Color(UI_ACCENT,.65*spark))
  diamond(pos,2.4*spark,Color(UI_ACCENT,spark))
 return light

func bag_details(mouse:Vector2)->void:
 var g:=game
 if g.bag_page==Game.BagPage.BLESSINGS:
  blessing_slots(mouse)
  return
 if g.bag_page==Game.BagPage.PASSIVES:
  passive_slots()
  return
 if g.panel!="camp_stats" or not g.seated:
  inventory_stats()
  return
 var index:int=g.stat_cursor
 var steps:int=g.preview_steps
 var price:int=g.preview_cost if steps else (g.level_price() if g.seated else 0)
 var capped:bool=steps==0 and g.ranks[index]>=Game.STAT_CAP
 var affordable:bool=not g.seated or g.preview_cost+g.level_price(steps)<=g.souls
 txt(g.hero_name(g.hero),Vector2(988,111),26,PEARL,0,330,true)
 var level_label:String=tr("Nivel %d")%g.level()
 if steps: level_label+="   >   "+str(g.level()+steps)
 var level_age:float=stat_gain_age(&"confirmed_level",g.level())
 var level_light:float=stat_glimmer(Vector2(1526,103),level_age/1.15,61.,52.)
 txt(level_label,Vector2(1320,111),21,PEARL.lerp(UI_ACCENT,level_light),2,246,true)
 rule(Vector2(1277,133),578,Color(IRON,.4))
 for i:int in range(Game.ATTRIBUTES.size()):
  var row:Rect2=Game.stat_row(i)
  var selected:bool=i==index
  var extra:int=g.pending_ranks[i]
  var at:Vector2=row.position
  ui_tile(row,selected,row.has_point(mouse),&"rank")
  txt(tr(Game.ATTRIBUTES[i]),at+Vector2(12,26),19,PEARL,0,260,true)
  txt(tr(Game.EFFECTS[i]),at+Vector2(12,50),15,SILVER,0,330)
  for sign_value:int in [-1,1]:
   var button:Rect2=Game.stat_step(i,sign_value)
   var enabled:bool=extra>0 if sign_value<0 else g.ranks[i]+extra<Game.STAT_CAP and affordable
   var hover:float=ui.weight(button,enabled and button.has_point(mouse))
   if hover>0.: shine(button.get_center(),30,Color(UI_ACCENT,.35*hover+.25*ui.pulse(button)))
   middle("+" if sign_value>0 else "−",button.get_center()+Vector2(0,7),23,PEARL if enabled else IRON)
  var rank_label:String=str(g.ranks[i])
  if extra: rank_label+="  >  "+str(g.ranks[i]+extra)
  var point_age:float=stat_gain_age(Vector2i(i,0),extra)
  var rank_age:float=stat_gain_age(Vector2i(i,1),g.ranks[i])
  var phase:float=minf(point_age/.55,rank_age/.85)
  var glint:float=stat_glimmer(at+Vector2(475,36),phase,57.,32.)
  var lift:float=4.*sin(PI*minf(phase*1.65,1.))
  middle(rank_label,at+Vector2(475,42-lift),18,UI_ACCENT if extra else PEARL.lerp(UI_ACCENT,glint),true)
 rule(Vector2(1277,557),578,Color(IRON,.35))
 var delta:int=g.pending_ranks[index] if steps else int(not capped)
 txt(tr("Subir de nivel"),Vector2(988,594),22,PEARL,0,290,true)
 if capped: txt(tr("Límite alcanzado"),Vector2(1280,594),18,SILVER,2,286)
 else: currency(str(price),Vector2(1566,594),18,SILVER if g.souls>=price else Color("ee9d8b"))
 txt(tr(Game.EFFECTS[index]),Vector2(988,632),17,SILVER)
 txt("%d   >   %d"%[g.effect(index),g.effect(index,delta)],Vector2(1350,632),18,UI_ACCENT,2,216)
 if index==1:
  txt(tr("Ruptura de guardia"),Vector2(988,663),16,SILVER)
  txt("+%d%%   >   +%d%%"%[g.guard_bonus(),g.guard_bonus(delta)],Vector2(1350,663),17,UI_ACCENT,2,216)
 elif not capped:
  txt(tr("Nivel previsto"),Vector2(988,663),16,SILVER)
  txt(str(g.level()+maxi(steps,delta)),Vector2(1350,663),17,PEARL,2,216)
 if not capped:
  var note:String=tr("Saldo previsto") if g.souls>=price else tr("Te faltan")
  var amount:int=absi(g.souls-price)
  if not steps and not delta:
   note=tr("Siguiente nivel")
   amount=g.level_price()
  txt(note,Vector2(988,705),17,SILVER)
  currency(str(amount),Vector2(1566,705),17,SILVER)
 var label:String=tr("Subir de nivel")
 if g.save_failed: label=tr("No se pudo guardar. Saldo restablecido.")
 elif capped or g.souls<price: label=tr("Mejora no disponible")
 var ready_to_level:bool=steps>0 and g.souls>=price
 ui_tile(Game.LEVEL_BUTTON,ready_to_level,ready_to_level and Game.LEVEL_BUTTON.has_point(mouse))
 middle(label,Vector2(1277,779),19,PEARL if ready_to_level or g.save_failed else SILVER,true)
 rule(Vector2(1280,831),600,Color(IRON,.26))
 var back:String=hud_binding(&"equipment_cancel") if hud_device>=0 else tr("Esc")
 var help_text:String=tr("↑ ↓   Atributo     ·     ← →   Puntos     ·     %s   Subir de nivel     ·     %s   Volver")%[hud_binding(&"equipment_confirm"),back]
 direction_hint(help_text,Vector2(1280,866),15,SILVER)

func boon_amount(slot:int,variant:int)->int:
 return maxi(0,variant-1) if slot==0 else variant*int([0,8,1,2,1,45][slot])

func equipment_comparison(current:String,projected:String,at:Vector2,width:float,ink:Color)->void:
 var right_width:float=ceilf(font.get_string_size(projected,0,-1,18).x)
 var arrow:Vector2=at+Vector2(width-right_width-13.,-6.)
 txt(current,at,18,ink,2,width-right_width-26.)
 direction_arrow(arrow,Vector2.RIGHT,ink)
 txt(projected,at+Vector2(width-right_width,0),18,ink,2,right_width)

func load_summary(id:int,difference:float)->void:
 var mass:float=game.equipped_weight(id)
 var capacity:float=game.load_capacity()
 var ratio:float=mass/capacity
 var future:float=(mass+difference)/capacity
 var changed:bool=not is_zero_approx(difference)
 var tint:Color=AQUA if difference<0. else Color("f0a797")
 var amount:String="%.1f / %.1f kg"%[mass+difference,capacity]
 txt(tr("Carga"),Vector2(1100,683),18,SILVER)
 if changed: equipment_comparison("%.1f"%mass,amount,Vector2(1190,683),333.,tint)
 else: txt(amount,Vector2(1190,683),18,WHITE,2,333)
 var bar:=Rect2(1100,702,423,4)
 box(bar,Color("ffffff26"))
 var lengths:=ui.slide(&"load",Rect2(clampf(ratio,0.,1.),clampf(future,0.,1.),0.,0.)).position
 box(Rect2(bar.position,Vector2(bar.size.x*minf(lengths.x,lengths.y),4)),PEARL)
 if not is_equal_approx(lengths.x,lengths.y):
  var left:float=minf(lengths.x,lengths.y)
  var right:float=maxf(lengths.x,lengths.y)
  box(Rect2(1100+423*left,702,423*(right-left),4),AQUA if lengths.y<lengths.x else Color("f0a797"))
 for threshold:float in [.3,.7]:
  box(Rect2(1100+423*threshold,700,2,8),INK)
 var speed:String="%d %%"%roundi(100.*Game.mobility(future))
 var speed_label:String=tr("Velocidad")+"   "
 txt(tr(Game.LOAD_NAMES[Game.load_band(future)]),Vector2(1100,744),18,PEARL)
 if changed: equipment_comparison(speed_label+"%d %%"%roundi(100.*Game.mobility(ratio)),speed,Vector2(1214,744),309.,tint)
 else: txt(speed_label+speed,Vector2(1214,744),18,PEARL,2,309)

func bag_section(label:String,y:float,count:String="")->void:
 heading(label,Vector2(68,y),19,PEARL,258)
 txt(count,Vector2(327,y),16,SILVER,2,175)
 canvas.draw_line(Vector2(68,y+15),Vector2(502,y+15),STROKE,1.)
 canvas.draw_line(Vector2(68,y+15),Vector2(98,y+15),Color(WHITE,.54),1.)

func selection_cell(cell:Rect2,selected:bool,hot:bool)->float:
 var focus:float=ui.weight(cell.position,selected)
 var hover:float=ui.weight(cell,hot)
 var tap:float=ui.pulse(cell,&"confirm" if selected else &"")
 wash(cell,Color("151518ac"),Color("050507aa"))
 if focus+hover+tap>0.:
  var ink:=SILVER.lerp(UI_ACCENT,focus)
  wash(cell,Color(ink,.16*focus+.055*hover+.16*tap),Color(ink,0.),false)
  canvas.draw_rect(cell,Color(ink,.23*focus+.12*hover),false,1.)
 return focus+.25*hover-.75*tap

# Paint after the whole grid so later cells cannot cover the travelling corners.
func focus_frame(target:Rect2,group:StringName)->void:
 var frame:Rect2=ui.slide(group,target,.16)
 var age:float=ui.age(group,target)
 var arrival:float=sin(PI*clampf(age/.21,0.,1.))
 var tap:float=ui.pulse(target,&"confirm")
 frame=frame.grow(2.*arrival-2.*tap)
 var center:=frame.get_center()
 var ink:=UI_ACCENT.lerp(WHITE,.36*arrival+.45*tap)
 canvas.draw_rect(frame,Color(ink,.28),false,1.)
 for corner:Vector2 in [Vector2.ONE,Vector2(-1,1),Vector2(1,-1),-Vector2.ONE]:
  var tip:=center+corner*frame.size*.5
  if arrival+tap>0.: shine(tip,14.,Color(ink,.32*arrival+.28*tap))
  var reach:float=12.+5.*arrival+1.1*sin(clock*2.7)
  canvas.draw_polyline(PackedVector2Array([tip-Vector2(corner.x*reach,0),tip,tip-Vector2(0,corner.y*reach)]),ink,1.5,true)

func bag_cell(cell:Rect2,i:int,mouse:Vector2,enter:float)->void:
 var g:=game
 g.boxes[i]=cell
 var equipped:bool=i<Game.SLOTS.size()
 var selected:bool=i==g.focus
 var category:int=g.inventory_slots[i]
 var variant:int=g.equipment_ids[i]
 var lift:float=selection_cell(cell,selected,cell.has_point(mouse))
 var at:=cell.get_center()+Vector2.DOWN*(12.*(1.-enter)-2.*lift)
 sample_icon(g.hero,category,variant,at,(cell.size.y-16.)*(.73+.27*enter+.09*lift))
 if equipped:
  var mark:=cell.position+Vector2(6,6)
  box(Rect2(mark,Vector2(16,18)),Color("070708dc"))
  middle("E",mark+Vector2(8,14),13,UI_ACCENT if selected else SILVER,true)

func equipment_figure(id:int)->void:
 # The figure has its own strip between the two reading areas.
 var axis:=Vector2(BAG_FOOT.x,390)
 shine(axis,398,Color("a7b3cd2c"))
 for side:int in [-1,1]:
  var angle:float=PI if side<0 else 0.
  canvas.draw_arc(axis,242,angle-1.42,angle+1.42,88,Color("ffffff16"),1.,true)
  canvas.draw_arc(axis,250,angle-.44,angle+.44,36,Color("ffffff25"),1.,true)
  diamond(axis+Vector2(side*250,0),3.,Color("ffffff60"))
 canvas.draw_texture_rect(glow,Rect2(BAG_FOOT-Vector2(241,45),Vector2(482,83)),false,Color.BLACK)
 previewing=true
 fitting(id)
 previewing=false

func inventory_grid(mouse:Vector2)->void:
 var g:=game
 equipment_figure(g.hero)
 g.boxes.resize(g.equipment_ids.size())
 var count:int=g.bag_indices.size()
 bag_section(tr("Mochila"),111,str(count))
 tab_key(Game.bag_key(-1,true),&"filter_prev",mouse)
 tab_key(Game.bag_key(1,true),&"filter_next",mouse)
 for i:int in range(Game.BAG_FILTERS.size()):
  var tab:=Game.filter_tab(i)
  ui_tile(tab,g.bag_filter==i,tab.has_point(mouse),&"filters")
  tab_label(tr(Game.BAG_FILTERS[i]),tab,15,IVORY if g.bag_filter==i else SILVER)
 var first:int=g.bag_scroll*Game.BAG_COLUMNS
 var elapsed:float=ui.age(&"grid",Vector2i(g.bag_filter,first))
 for index:int in range(Game.BAG_CAPACITY):
  var cell:=Rect2(87+106*(index%Game.BAG_COLUMNS),192+98*(index/Game.BAG_COLUMNS),90,90)
  if first+index<count:
   var delay:float=.012*(index%Game.BAG_COLUMNS+index/Game.BAG_COLUMNS)
   bag_cell(cell,g.bag_indices[first+index],mouse,smoothstep(delay,delay+.17,elapsed))
  else:
   box(cell,Color("02020344"),Color("ffffff0e"))
   for side:int in [-1,1]:
    var d:=Vector2(6,6*side)
    canvas.draw_line(cell.get_center()-d,cell.get_center()+d,Color("ffffff21"),1.,true)
 focus_frame(g.boxes[g.focus],&"bag_frame")
 var rows:int=Game.BAG_ROWS+g.last_bag_scroll()
 box(Rect2(68,192,2,580),STROKE)
 box(ui.slide(&"scroll",Rect2(68,192+580.*g.bag_scroll/rows,2,580.*Game.BAG_ROWS/rows)),Color(PEARL,.42))
 middle(tr("E  ·  Equipado"),Vector2(292,804),15,SILVER,true)

const FINISHES:=["Original","Carmesí","Escarcha","Amatista"]

func item_preview(id:int,slot:int,entry:int,arm:int,n:int,category:String)->void:
 var g:=game
 var equipped:int=g.item(id,slot)
 var active:bool=g.focus<Game.SLOTS.size() if g.panel=="inventory" else store_equipped(entry)
 var tone:Color=EQUIPMENT_TONES[n]
 var weapon:int=arm if arm>=0 else display_arm() if id==0 and slot==0 else -1
 var subtitle:String=tr(FINISHES[n])
 if weapon>=0: subtitle=tr(ARM_GUIDE[weapon][0])+"   ·   "+subtitle
 var reveal:float=ui.reveal(&"item",Vector3i(id,slot,entry))
 var axis:=Vector2(1312,338+13.*(1.-reveal))
 var scale_icon:float=.9+.1*reveal
 veil(Rect2(1096,137,436,629),.50,56.)
 middle(tr("EQUIPADO") if active else tr("VISTA PREVIA"),Vector2(1312,153),15,UI_ACCENT,true)
 inscription(tr(category),Vector2(1089,199),446,30)
 shine(axis,152,Color(tone,.15+.17*(1.-reveal)))
 # Large weapons read more clearly on a diagonal than in a narrow vertical slot.
 if weapon in [1,2,3,4,5,9]:
  canvas.draw_set_transform(axis,.69-.09*(1.-reveal))
  sample_icon(id,slot,entry,Vector2.ZERO,224.*scale_icon)
  canvas.draw_set_transform(Vector2.ZERO)
 else:
  sample_icon(id,slot,entry,axis,166.*scale_icon)
 middle(subtitle,Vector2(1312,461),17,PEARL,true)
 rule(Vector2(1312,480),457,STROKE)
 var stat:int=boon_amount(slot,n)
 var old:int=boon_amount(slot,equipped)
 var suffix:String=BOON_UNITS[slot]
 var bonus:String="+%d%s"%[stat,suffix]
 txt(tr(Game.BOONS[slot]),Vector2(1100,517),18,SILVER,0,276)
 if stat!=old: equipment_comparison("+%d"%old,bonus,Vector2(1377,517),146.,AQUA if stat>old else Color("ee9d8b"))
 else: txt(bonus,Vector2(1377,517),18,PEARL,2,146)
 var kg:float=g.piece_weight(slot,n,arm,id)
 var difference:float=kg-g.piece_weight(slot,equipped,-1,id)
 txt(tr("Peso"),Vector2(1100,557),18,SILVER)
 txt("%.1f kg"%kg if active else "%.1f kg (%+.1f)"%[kg,difference],Vector2(1240,557),18,PEARL,2,283)
 if weapon>=0:
  var current:Vector4i=g.arm_points() if id==g.hero else Game.ARM_POINTS[g.current_arm_entry()-Game.ARM_ENTRY]
  var points:Vector4i=Game.ARM_POINTS[arm] if arm>=0 else current
  for k:int in range(4):
   var x:float=1149+108*k
   middle(tr(Game.ARM_ATTRIBUTES[k]),Vector2(x,595),15,SILVER,true)
   if points[k]!=current[k]:
    var tint:Color=AQUA if points[k]>current[k] else Color("ee9d8b")
    txt("+%d"%current[k],Vector2(x-48,622),18,tint,2,36,true)
    direction_arrow(Vector2(x,616),Vector2.RIGHT,tint)
    txt("+%d"%points[k],Vector2(x+12,622),18,tint,0,36,true)
   else:
    middle("+%d"%points[k],Vector2(x,622),21,WHITE if points[k] else IRON,true)
   if k<3: canvas.draw_line(Vector2(x+54,582),Vector2(x+54,621),STROKE,1.)
 rule(Vector2(1312,645),457,STROKE)
 load_summary(id,difference)

func shop_panel()->void:
 var g:=game
 g.boxes.clear()
 if g.panel in ["weather","wheel"]:
  Game.WeatherWheel.draw(self)
  return
 var id:int=g.shop_hero()
 var inventory:=g.panel=="inventory"
 if inventory:
  var cursor:Vector2=get_viewport().get_mouse_position()
  if g.bag_page!=0:
   bag_details(cursor)
   return
 var slot:int=g.inventory_slots[g.focus] if inventory else g.slot
 var entry:int=g.equipment_ids[g.focus]
 var arm:int=entry-Game.ARM_ENTRY
 var n:int=g.item(id,0) if arm>=0 else entry
 var category:String=Game.WEAPONS[id] if slot==0 else Game.SLOTS[slot]
 if slot==0 and id==0: category=Game.ARMS[arm if arm>=0 else display_arm()]
 var mouse:=get_viewport().get_mouse_position()
 if inventory:
  inventory_grid(mouse)
 else:
  store_catalog(id,mouse)
 item_preview(id,slot,entry,arm,n,category)

func store_equipped(entry:int)->bool:
 if entry>=Game.ARM_ENTRY: return entry==game.current_arm_entry()
 return entry==game.item(game.hero,game.slot)

func store_catalog(id:int,mouse:Vector2)->void:
 var g:=game
 menu_wash(BAG_FOOT.x,.89)
 menu_embers(false,true)
 equipment_figure(id)
 rule(Vector2(800,78),1560,STROKE)
 tab_key(Game.bag_key(-1),&"store_prev",mouse)
 tab_key(Game.bag_key(1),&"store_next",mouse)
 for j:int in range(Game.SLOTS.size()):
  var tab:Rect2=Game.store_tab(j)
  var active:bool=j==g.slot
  var hot:bool=tab.has_point(mouse)
  ui_tile(tab,active,hot,&"store_tabs")
  tab_label(tr(Game.SLOTS[j]),tab,17,IVORY if active or hot else SILVER)
 equipment_header(id)
 heading(g.realm.merchant_title if g.tile else tr("Armería de Osario"),Vector2(68,147),28,WHITE,434)
 var count:int=g.equipment_ids.size()
 var first:int=g.focus-g.focus%Game.SHOP_ROWS
 var pages:int=ceili(float(count)/Game.SHOP_ROWS)
 bag_section(tr("Armas") if first>0 else tr("Acabados"),204)
 if pages>1:
  middle("%d  /  %d"%[first/Game.SHOP_ROWS+1,pages],Vector2(417,204),17,SILVER,true)
  for direction:int in [-1,1]:
   var button:=Game.store_pager(direction)
   var hover:float=ui.weight(button,button.has_point(mouse))
   var point:=button.get_center()+Vector2(direction*(3.*hover-2.*ui.pulse(button)),0)
   var wing:=Vector2(-direction*5,0)
   canvas.draw_polyline(PackedVector2Array([point+wing+Vector2.UP*6,point-wing*.5,point+wing+Vector2.DOWN*6]),UI_ACCENT if button.has_point(mouse) else SILVER,1.4,true)
 g.boxes.resize(count)
 for row:int in range(mini(Game.SHOP_ROWS,count-first)):
  var index:int=first+row
  var entry:int=g.equipment_ids[index]
  var selected:bool=index==g.focus
  var tile:=Rect2(68,239+94*row,434,85)
  g.boxes[index]=tile
  var lift:float=selection_cell(tile,selected,tile.has_point(mouse))
  var label:String=tr(Game.ARMS[entry-Game.ARM_ENTRY]) if entry>=Game.ARM_ENTRY else tr(FINISHES[entry])
  var price:int=g.cost(entry)
  var worn_now:bool=store_equipped(entry)
  var status:String=tr("Equipado") if worn_now else tr("Disponible")
  if not worn_now and entry!=0 and not g.owned.has(g.stock(entry)):
   status=tr("Gratis") if price==0 else tr("En venta")
  var at:=tile.position
  var reveal:float=ui.reveal(row,Vector2i(g.slot,first),.16+.034*row)
  at.x+=10.*(1.-reveal)+3.*lift
  sample_icon(id,g.slot,entry,at+Vector2(43,42),68.+6.*lift)
  var size:int=20
  while size>14 and serif.get_string_size(label,0,-1,size).x>252.: size-=1
  txt(label,at+Vector2(92,36),size,WHITE if selected else PEARL,0,256,true)
  txt(status,at+Vector2(92,62),16,UI_ACCENT if worn_now else SILVER)
  if price>0 and not worn_now:
   currency(str(price),at+Vector2(415,50),19,PEARL if price<=g.souls else Color("ee9d8b"))
  elif worn_now:
   diamond(at+Vector2(402,42),4.,UI_ACCENT)
 focus_frame(g.boxes[g.focus],&"store_frame")
 store_actions(g.equipment_ids[g.focus])

func store_actions(entry:int)->void:
 var g:=game
 var price:int=g.cost(entry)
 var active:bool=store_equipped(entry)
 var affordable:bool=price<=g.souls
 var action:String=tr("Comprar y equipar") if price>0 else tr("Equipar")
 rule(Vector2(285,642),465,STROKE)
 if active:
  if entry>=Game.ARM_ENTRY:
   canvas.draw_multiline_string(serif,Vector2(68,681),tr(ARM_GUIDE[entry-Game.ARM_ENTRY][1]),0,434,18,4,SILVER)
  else:
   txt(tr("Acabado actual"),Vector2(68,683),18,SILVER)
   txt(tr(FINISHES[entry]),Vector2(275,683),18,PEARL,2,227,true)
 elif price>0:
  txt(tr("Precio"),Vector2(68,683),18,SILVER)
  currency(str(price),Vector2(502,683),21,PEARL)
  txt(tr("Saldo tras la compra") if affordable else tr("Te faltan"),Vector2(68,726),18,SILVER)
  currency(str(absi(g.souls-price)),Vector2(502,726),20,PEARL if affordable else Color("ee9d8b"))
 else:
  txt(tr("Sin coste"),Vector2(68,691),20,PEARL)
 rule(Vector2(800,822),1530,STROKE)
 var right:float=1530.
 right-=key_hint(Vector2(right,863),hud_binding(&"equipment_cancel") if hud_device>=0 else "Esc",tr("Salir"),17)+46.
 if affordable and not active:
  right-=key_hint(Vector2(right,863),hud_binding(&"equipment_confirm"),action,17)+46.
 right-=key_hint(Vector2(right,863),"↑ ↓",tr("Objeto"),17)+46.
 key_hint(Vector2(right,863),"← →" if hud_device>=0 else hud_binding(&"store_prev")+" / "+hud_binding(&"store_next"),tr("Categoría"),17)
 if g.hero==0 and g.profile.is_empty() and hud_device<0:
  key_hint(Vector2(220,863),"B",tr("Cambiar cuerpo"),17)

func sip_lift(t:float)->float:
 return smoothstep(0,0.42,t)*(1-smoothstep(0.7,1,t))

func sip_path(t:float)->Vector2:
 var f:=sip_lift(t)
 return Vector2(game.side*(0.29+0.29*sin(PI*f)),-1.03-1.08*f)

func drink_fx(p:Vector2)->void:
 var t:=1-game.remaining("heal")/0.94
 var f:=sip_lift(t)
 var h:=p+sip_path(t)*u
 var side:=game.side
 shine(h,46,Color(GOLD,.42*f))
 draw_set_transform(h,-side*1.98*smoothstep(0.31,0.59,t)*(1-smoothstep(0.7,0.9,t)))
 draw_flask(Rect2(-12,-19,24,31),t,WHITE)
 draw_set_transform(Vector2.ZERO)

var creator_view:=false
var head_sources:Dictionary={}
var face_cache:Dictionary={}

func appearance()->Array:
 if creator_view: return Game.upgrade(game.draft.look)
 if game.profile: return game.profile.look
 return game.night_look if game.female and not game.night_look.is_empty() else game.default_look

var origins:Image
# Atlas-space mattes. Red is skin, green is eyebrow and blue is facial hair.
# Each profile has its own temple, ear and hairline. Undyed highlights stay
# inside the same material as the shadows around them.
var materials:Image
const FACE_PATHS:=[
 "M123 315 L123 281 L159 264 Q133 260 139 231 Q148 247 164 237 Q137 234 141 210 Q116 174 148 157 L168 169 L143 177 L184 176 L159 190 L183 189 Q191 215 220 219 Q202 208 209 189 Q232 164 242 132 Q239 179 211 193 Q250 173 258 98 Q281 98 291 108 L305 154 L298 171 L325 208 L313 319Z",
 "M464 315 L464 265 Q498 220 488 207 Q472 153 505 157 Q537 162 546 207 Q550 186 553 164 Q554 143 578 128 L573 118 Q575 95 608 98 Q635 96 655 110 L701 200 L690 321Z",
 "M839 312 L839 280 Q872 230 865 199 Q852 151 891 164 L911 183 L918 217 L928 221 L925 191 L955 146 Q949 201 928 214 Q962 194 966 132 Q960 216 942 234 Q971 222 973 148 L985 99 Q1000 96 1019 107 L1037 151 L1029 173 L1054 207 L1055 312Z",
 "M1221 315 L1221 277 Q1243 269 1225 248 L1249 245 Q1222 243 1227 207 Q1202 171 1231 157 L1265 202 Q1267 220 1252 225 L1270 221 Q1278 241 1258 254 Q1282 243 1285 214 L1281 190 Q1302 221 1278 245 Q1302 235 1301 205 Q1308 232 1329 240 Q1306 222 1325 171 L1331 201 L1330 162 L1363 101 Q1379 117 1389 155 L1383 169 L1406 204 L1393 222 L1388 248 L1403 316Z",
 "M135 682 L135 646 L167 639 Q145 628 150 602 Q159 622 179 603 L161 609 L156 588 Q183 580 207 564 L196 594 L173 606 Q218 598 237 537 Q235 565 211 589 Q249 551 254 455 Q282 443 301 478 L308 512 L301 530 L329 570 L316 673Z M150 568 Q130 524 162 521 L183 543Z M158 576 L176 555 L209 548 Q184 568 158 576Z",
 "M482 677 L482 635 L510 573 Q480 532 511 519 Q536 517 559 575 Q551 528 579 504 L576 495 L606 469 L588 468 Q619 441 654 461 L696 550 L688 676Z",
 "M850 678 L850 647 L881 561 Q854 516 888 519 Q901 519 914 544 L941 530 L951 506 L968 502 L987 453 Q1025 448 1033 484 L1039 512 L1032 531 L1058 565 L1048 684Z",
 "M1230 682 L1230 648 L1247 625 Q1227 606 1235 564 Q1206 533 1244 521 L1264 544 L1236 565 Q1277 563 1321 517 L1301 558 L1261 571 L1272 609 L1277 586 Q1269 633 1296 645 Q1273 609 1304 561 L1296 612 Q1313 600 1315 557 Q1325 590 1302 615 Q1330 600 1316 553 L1320 528 L1366 453 L1384 507 L1381 532 L1410 572 L1397 675Z"]
const BROW_PATHS:=[
 "M248 141 Q260 137 297 155 L293 162 Q268 148 247 147Z",
 "M579 146 Q603 131 652 155 L648 162 Q605 144 579 146Z",
 "M975 141 Q981 137 1026 155 L1024 162 L975 147Z",
 "M1337 140 Q1352 139 1378 154 L1377 161 L1333 147Z",
 "M247 499 Q269 494 297 508 L294 513 Q268 501 249 503Z",
 "M582 505 Q611 487 653 507 L651 513 Q609 497 582 505Z",
 "M971 500 Q998 493 1026 507 L1024 512 Q996 501 971 505Z",
 "M1337 498 Q1354 496 1377 507 L1376 512 L1334 502Z"]
const BEARD_PATHS:=[
 "M245 998 L260 984 Q272 996 284 991 L290 981 L302 992 L301 1023 L248 1019Z",
 "M602 949 Q610 956 627 944 L655 938 Q673 936 672 957 L665 960 L657 956 Q618 972 602 949Z",
 "M906 938 L913 903 L923 904 Q919 952 961 965 L979 976 L991 954 Q1008 943 1034 939 L1046 954 L1037 962 L1025 959 Q993 958 992 980 L1010 988 L1019 983 L1026 969 L1034 1008 L1021 1026 L917 987Z",
 "M1257 986 L1267 932 L1271 915 L1288 895 L1300 921 Q1307 961 1336 960 Q1351 941 1390 939 L1406 955 L1400 971 L1384 962 Q1358 962 1357 977 L1373 971 L1385 972 L1413 1017 L1406 1081 L1302 1068Z"]

func prepare_mattes()->void:
 origins=source_pixels(ART.find("origins"))
 var svg:='<svg xmlns="http://www.w3.org/2000/svg" width="1448" height="1086">'
 for path:String in FACE_PATHS: svg+='<path fill="red" d="'+path+'"/>'
 # Loose locks cross the ears in the longer cuts.
 svg+='<path fill="#000001" d="M150 582 Q166 554 195 550 L227 535 Q199 586 150 582Z M891 562 Q932 543 960 500 L976 492 Q963 523 965 545 Q965 561 941 593 Q920 625 947 654 Q916 635 925 607 L934 568 L928 585 L928 556 Q907 566 891 562Z M1236 565 Q1279 558 1322 517 L1307 552 Q1275 573 1236 565Z M148 178 Q175 180 190 166 Q184 189 166 192 L166 182Z"/>'
 for path:String in BROW_PATHS: svg+='<path fill="#00ff00" d="'+path+'"/>'
 for path:String in BEARD_PATHS: svg+='<path fill="blue" d="'+path+'"/>'
 materials=Image.new()
 var error:=materials.load_svg_from_string(svg+"</svg>")
 assert(error==OK)
 # Precompute a soft boundary field registered to the original matte.
 var field:=materials.duplicate() as Image
 field.resize(181,136,Image.INTERPOLATE_LANCZOS)
 field.resize(1448,1086,Image.INTERPOLATE_BILINEAR)
 # Store it separately to preserve transparent values in the SVG.
 root_field=field

var root_field:Image
const EYES:=[Vector2(269,167),Vector2(623,167),Vector2(998,167),Vector2(1354,167),Vector2(272,531),Vector2(627,530),Vector2(1002,530),Vector2(1354,530)]
const JAWS:=[Vector2(269,885),Vector2(623,885),Vector2(998,886),Vector2(1354,886)]

static func painted_face(root_field:Image,origins:Image,materials:Image,style:int,d:Vector2,a:Array,skin:Color,hair:Color,brow:Color,iris:Color)->Color:
 var uv:Vector2=EYES[style]+d
 if uv.x<362*(style%4)-7 or uv.x>=362*(style%4+1) or uv.y<362*(style/4) or uv.y>=362*(style/4+1): return Color.TRANSPARENT
 # Fade shape displacement to zero on all sides before the temples and eyelids.
 var weight:float=(1-smoothstep(9,24,absf(d.x)))*(1-smoothstep(3,10,absf(d.y)))
 uv.y+=d.y*float([0,0.27,-0.16][a[6]])*weight
 var axis:=d.y+float(22 if style<4 else 27)-d.x*0.26
 var falloff:float=(1-smoothstep(9,26,absf(d.x)))*(1-smoothstep(4,12,absf(axis)))
 if a[8]==1: uv.y+=d.x*0.18*falloff
 if a[8]==2: uv.y-=d.x*0.14*falloff
 if a[8]==3: uv.y-=axis*0.24*falloff
 var p:=Vector2i(uv.round())
 if p.x<0 or p.x>=1448: return Color.TRANSPARENT
 var c:=origins.get_pixelv(p)
 if c.a==0: return c
 var m:=materials.get_pixelv(p)
 # Sample subpixel eyebrow and eyelid offsets without quantizing curves.
 if falloff>0 or weight>0:
  var next:=p+Vector2i(0,1 if uv.y>p.y else -1)
  var frac:=absf(uv.y-p.y)
  c=c.lerp(origins.get_pixelv(next),frac)
  m=m.lerp(materials.get_pixelv(next),frac)
 var face:=c*skin
 if absf(d.x)<14 and absf(d.y)<10:
  if c.g>c.r and c.b>c.r: face=Color(iris*clampf(c.g*1.25,0.23,1.0),c.a)
  else:
   # The sclera follows the painted eyelids, including the eye shape warp.
   # Warm highlights on the cheek must inherit the selected skin tone.
   var local:Vector2=uv-EYES[style]
   var lid:=local.y-local.x*0.25
   var aperture:=1.0-smoothstep(0.73,1.08,Vector2((local.x+3.0)/13.5,lid/(7.3 if style>=4 else 5.3)).length())
   var white:=smoothstep(0.48,0.72,c.g)*(1.0-smoothstep(0.16,0.34,c.r-c.b))
   face=face.lerp(c,white*aperture)
 var coverage:=minf(m.r+m.g,1.0)*m.a
 var edge:=root_field.get_pixelv(p)
 var soft:=edge.r*edge.a
 # Let the painted strands define the edge, including individual flyaways.
 # Avoid tinting bright skin as hair or lifting the shadow at the roots.
 var border:=smoothstep(0.005,0.20,soft)*(1-smoothstep(0.75,0.995,soft))
 if absf(d.x)<31 and d.y> -38 and d.y<10: border=0
 var warmth:=smoothstep(0.40,0.69,c.g)*smoothstep(0.53,0.76,c.r)
 if style==6 and d.y>0 and d.y<66 and d.x> -74 and d.x< -24:
  warmth=maxf(warmth,smoothstep(0.38,0.61,c.g))
 if coverage<1:
  coverage=lerpf(coverage,1.0,warmth*smoothstep(0.012,0.20,soft))
 if m.g>0:
  var strength:float=(1-smoothstep(0.28,0.60,c.g))*m.g*m.a
  var taper:=smoothstep(-36,-12,d.x)*(1-smoothstep(17,29,d.x))
  var fibre:=smoothstep(0.04,0.42,c.r)
  var pigment:=Color(brow*lerpf(0.19,0.86,fibre),c.a)
  pigment=Color(pigment.lerp(c,0.19),c.a)
  face=face.lerp(pigment,strength*(0.51+0.49*taper))
 if a[25]>0:
  var highlight:float=a[25]*.01*smoothstep(.34,.87,c.r)
  if a[34]==1:
   var root_mix:float=1.-smoothstep(18.,74.,(d-Vector2(-28,-92)).length())
   hair=hair.lerp(CreatorPortrait.hair_color(Game.HAIR,a[33]),root_mix*a[25]*.01)
  else:
   hair=hair.lightened(highlight*.6) if a[33]==Game.AUTO_STREAK else hair.lerp(CreatorPortrait.hair_color(Game.HAIR,a[33]),highlight)
 var dyed:=strand_color(c,hair)
 dyed=dyed.darkened(0.25*border)
 return dyed.lerp(face,coverage)

static func strand_color(p:Color,dye:Color)->Color:
 # Preserve the inked occlusion shadows even for platinum dye.
 var v:=p.r*0.59+p.g*0.33+p.b*0.08
 var tone:=smoothstep(0.015,0.66,v)
 var mid:=dye*lerpf(0.085,0.98,pow(tone,0.72))
 var sheen:=smoothstep(0.52,1.0,v)
 return Color(mid.lerp(dye.lightened(0.68),sheen),p.a)

var portrait_job:=Thread.new()
var pending_face:=""
var pending_head:Vector3i
var last_face:Dictionary={}
var preview_face:Array=[]

func _exit_tree()->void:
 if Input.joy_connection_changed.is_connected(refresh_hud_keys):
  Input.joy_connection_changed.disconnect(refresh_hud_keys)
 if portrait_job.is_started(): portrait_job.wait_to_finish()

func publish_face(signature:String,data:Array)->void:
 if face_cache.size()>=36: face_cache.erase(face_cache.keys()[0])
 face_cache[signature]=[ImageTexture.create_from_image(data[0]),data[1],data[2],data[3]]

func face_layer(key:Vector3i,a:Array,direction:int=1)->Array:
 # The left cheek on the frontal preview is visible when facing right.
 var hidden:bool=a[9]!=0 and (direction<0)!=(a[35]==1)
 var features:Array=a.slice(3,13)
 if hidden: features[6]=0
 var signature:=str(key,features,a.slice(20,32),a[33],a[34])
 if portrait_job.is_started() and not portrait_job.is_alive():
  publish_face(pending_face,portrait_job.wait_to_finish())
  if creator_view: last_face[pending_head]=face_cache[pending_face]
  pending_face=""
 if not key.x and not origins: prepare_mattes()
 if not face_cache.has(signature):
  if hidden:
   a=a.duplicate()
   a[9]=0
  var source:Image=anime_atlas if key.x else head_sources.get(key)
  if creator_view and last_face.has(key):
   if portrait_job.is_started(): return last_face[key]
   if portrait_job.start(compose_face.bind(key,a.duplicate(),source,origins,materials,root_field,true))==OK:
    pending_head=key
    pending_face=signature
    return last_face[key]
  # First appearance and gameplay always get the correct profile immediately.
  if pending_face==signature:
   publish_face(signature,portrait_job.wait_to_finish())
   pending_face=""
  else:
   publish_face(signature,compose_face(key,a,source,origins,materials,root_field,true))
 last_face[key]=face_cache[signature]
 return last_face[key]

# Only private image data crosses the worker boundary. Textures stay on the main thread.
# The same head-space landmarks follow the neck through the entire animation.
# Pull the painted helix outward. The lobe and the concha stay fixed.
static func shape_ear(dst:Image,eye:Vector2i,density:float,body:int,kind:int)->void:
 var origin:=(Vector2(eye)+Vector2(-95 if body==0 else -84,14))*density
 var params:Vector3=[Vector3.ZERO,Vector3(32,.70,.50),Vector3(29,.32,.94),Vector3(29,1.02,.46),Vector3(51,.61,.41),Vector3(14,.56,1.04)][kind]
 var radius:=20.0 if body==0 else 17.5
 var extent:=ceili((radius+params.x+6)*density)
 var rect:=Rect2i(Vector2i(origin)-Vector2i(extent,extent),Vector2i.ONE*extent*2)
 var src:=dst.get_region(rect)
 for y:int in range(rect.position.y,rect.end.y):
  for x:int in range(rect.position.x,rect.end.x):
   var d:=(Vector2(x,y)-origin)/density
   var r:=d.length()
   if r<6 or r>radius+params.x+5: continue
   var angle:=wrapf(atan2(-d.y,-d.x)-params.y,-PI,PI)
   var t:=absf(angle)/params.z
   if t>1.8: continue
   var bulge:=exp(-pow(t,1.24)*1.7)
   if kind==2 or kind==5: bulge=exp(-pow(t,1.22)*1.6)
   if kind==3: bulge*=1-.37*smoothstep(.12,.34,-angle)
   var lift:=params.x*bulge
   var rim:=radius+lift
   var strength:=1-smoothstep(rim+1,rim+5,r)
   if strength<.001 or lift<.02: continue
   var v:=clampf((r-6)/(rim-6),0,1)
   var pull:=lift*v*(1.0+minf(.42,9.0/maxf(lift,1))*(1-v))
   var uv:=origin-Vector2(rect.position)+d*density*((r-pull)/r)
   var k:=Vector2i(uv.floor())
   var f:=uv-Vector2(k)
   var top:=src.get_pixelv(k).lerp(src.get_pixelv(k+Vector2i.RIGHT),f.x)
   var low:=src.get_pixelv(k+Vector2i.DOWN).lerp(src.get_pixelv(k+Vector2i.ONE),f.x)
   var painted:=top.lerp(low,f.y)
   var cavity:=smoothstep(4,21,lift)*sin(PI*v)*smoothstep(.15,.55,v)
   painted=painted.darkened(.24*cavity)
   dst.set_pixel(x,y,dst.get_pixel(x,y).lerp(painted,strength))

static func draw_traits(dst:Image,eye:Vector2i,a:Array,density:float,hood:bool)->void:
 var ears:int=a[30]
 var horns:int=a[31]
 if not ears and not horns: return
 if ears: shape_ear(dst,eye,density,a[0],ears)
 if not horns: return
 var svg:='<svg xmlns="http://www.w3.org/2000/svg" width="360" height="300" viewBox="-270 -220 360 300">'
 # Longitudinal bands share a continuous silhouette from root to tip.
 var root:=Vector2(-85 if hood else -68,-54 if hood else -60)
 var start:=Vector2(-39,-30)
 var mid:Vector2=[Vector2.ZERO,Vector2(-58,-74),Vector2(-15,-96),Vector2(-24,-104)][horns]
 var tip_offset:Vector2=[Vector2.ZERO,Vector2(9,-123),Vector2(-86,-119),Vector2(34,-120)][horns]
 var bone:Color=[Color.WHITE,Color("766064"),Color("934a34"),Color("ddc39c")][horns]
 var bands:=[0.0,.07,.19,.32,.49,.62,.68,.76,.9,1.0]
 var shades:=[.12,.28,.44,.67,.91,1.14,1.35,.96,.53,.18]
 var keys:=bands
 var levels:=shades
 bands=[]
 shades=[]
 for j:int in range(9):
  for step:int in range(5):
   bands.append(lerpf(keys[j],keys[j+1],step*.2))
   shades.append(lerpf(levels[j],levels[j+1],step*.2))
 bands.append(1.0)
 shades.append(.16)
 var strips:Array=[]
 for u:float in bands:
  var strip:=PackedVector2Array()
  for i:int in range(41):
   var t:=i/40.0
   var center:=Vector2.ZERO.bezier_interpolate(start,mid,tip_offset,t)
   var axis:=Vector2.ZERO.bezier_derivative(start,mid,tip_offset,t).normalized()
   var radius:=24*pow(1-t,1.13)*(1+.045*cos(t*TAU*7)*(1-t))
   strip.append(root+center+axis.orthogonal()*radius*(2*u-1)-axis*5.0*sin(PI*u)*(1-t))
  strips.append(strip)
 for j:int in range(1,bands.size()):
  var path:=""
  for i:int in range(82):
   var p:Vector2=strips[j-1][i] if i<=40 else strips[j][81-i]
   path+="%.2f,%.2f "%[p.x,p.y]
  var shade:Color=bone*float(shades[j])*(.97+.045*sin(j*4.5))
  svg+='<polygon points="%s" fill="#%s" stroke="#%s" stroke-width="1.1" stroke-linejoin="round"/>'%[path,shade.to_html(false),shade.to_html(false)]
 for i:int in range(0,32,3 if horns==2 else 6):
  var path:=""
  for j:int in range(bands.size()):
   var p:Vector2=strips[j][i]
   path+="%.2f,%.2f "%[p.x,p.y]
  svg+='<polyline points="%s" fill="none" stroke="#170e13" stroke-width="%s" opacity=".65"/>'%[path,3.8 if i==0 else 1.6-i*.035]
  svg+='<polyline points="%s" transform="translate(0 -1.5)" fill="none" stroke="#ffe8c8" stroke-width=".8" opacity=".28"/>'%path
 var overlay:=Image.new()
 if overlay.load_svg_from_string(svg+"</svg>",density)==OK:
  # Recess the horn beneath the fringe, using the existing hair as foreground.
  var covered:bool=not hood and a[4] not in [8,9]
  var center:=Vector2(270,220)+root
  var offset:=Vector2i(Vector2(eye-Vector2i(270,220))*density)
  for y:int in range(int((center.y-46)*density),int((center.y+23)*density)):
   for x:int in range(int((center.x-49)*density),int((center.x+32)*density)):
    var p:=Vector2(x,y)/density-center
    var u:=p.dot(Vector2(.61,-.79))
    var v:=p.dot(Vector2(-.79,-.61))
    var at:=Vector2i(x,y)+offset
    var base:=dst.get_pixelv(at)
    var strand:=sin(u*.19)+.32*sin(u*.41+.7)
    var edge:=v-(14.0+3.0*strand+.13*u+.012*u*u if covered else 5.0+.016*u*u)+.009*u*u
    var shade:float=(1-smoothstep(16,30,absf(u)))*(1-smoothstep(0,12,absf(edge)))
    dst.set_pixelv(at,base.darkened(shade*.46))
    var pigment:=overlay.get_pixel(x,y)
    pigment= pigment.darkened(.5*(1-smoothstep(0,22,edge)))
    var coverage:=0.0
    for sample:Vector2 in [Vector2(-.25,-.25),Vector2(.25,-.25),Vector2(-.25,.25),Vector2(.25,.25)]:
     var du:=sample.x/density
     var slope:=.13+.006*u+ .57*cos(u*.19)+.394*cos(u*.41+.7) if covered else .014*u
     coverage+=smoothstep(-2.8,2.8,edge+sample.y/density-slope*du)
    pigment.a*=coverage*.25
    overlay.set_pixel(x,y,pigment)
  dst.blend_rect(overlay,overlay.get_used_rect(),Vector2i(Vector2(eye-Vector2i(270,220))*density)+overlay.get_used_rect().position)

# Head-space outline. Separate the brow, crown and occipital slope from the neck.
# A broken silhouette of tapered locks, behind the painted forelock.
static func crest_locks(dst:Image,eye:Vector2i,density:float,unit:float,dye:Color)->void:
 var svg:='<svg xmlns="http://www.w3.org/2000/svg" width="160" height="120" viewBox="-128 -110 160 120">'
 var ink:=dye.darkened(.78).to_html(false)
 var light:=dye.lightened(.39).to_html(false)
 var mid:=dye.darkened(.19).to_html(false)
 var shadow:=dye.darkened(.58).to_html(false)
 svg+='<defs><linearGradient id="lock" x2="0.4" y2="1"><stop stop-color="#%s"/><stop offset=".42" stop-color="#%s"/><stop offset=".58" stop-color="#%s"/><stop offset="1" stop-color="#%s"/></linearGradient></defs>'%[ink,mid,shadow,ink]
 for l:Vector4 in [Vector4(-78,-37,-66,.52),Vector4(-72,-44,-47,.56),Vector4(-65,-47,-58,.68),Vector4(-59,-51,-32,.56),Vector4(-53,-52,-38,.81),Vector4(-43,-55,-46,.78),Vector4(-38,-54,-21,.89),Vector4(-30,-56,-29,.94),Vector4(-22,-55,-12,.85),Vector4(-10,-52,-14,.81)]:
  svg+='<g transform="translate(%s %s) rotate(%s) scale(%s)">'%[l.x,l.y,l.z,l.w]
  svg+='<path d="M-12 0 Q-16 -14 -9 -24 L-12 -17 Q-10 -31 -14 -39 C-4 -28 10 -30 12 0Z" fill="url(#lock)" stroke="#%s" stroke-width="1"/>'%ink
  svg+='<path d="M-12 -36 Q4 -25 6 -8 Q-1 -27 -12 -36 M-9 -29 Q-4 -23 -4 -16Z" fill="#%s" opacity=".8"/>'%shadow
  svg+='<path d="M-8 -31 Q0 -24 2 -17 Q-2 -24 -8 -31 M-8 -27 Q-4 -22 -3 -18Z" fill="#%s" opacity=".32"/></g>'%light
 var locks:=Image.new()
 var scale_px:=density*unit
 if locks.load_svg_from_string(svg+"</svg>",scale_px)==OK:
  var bounds:=locks.get_used_rect()
  dst.blend_rect(locks,bounds,Vector2i(Vector2(eye)*density-Vector2(128,110)*scale_px)+bounds.position)

static func cropped_head(d:Vector2,c:Color,skin:Color,hair:Color,cut:int,body:int)->Color:
 var x:=d.x
 var y:=d.y
 var q:=(d-Vector2(-39,-12))/Vector2(56,53)
 var rear:=smoothstep(4,31,y)*smoothstep(53,83,-x)
 var brow:=smoothstep(-34,-15,y)*smoothstep(-2,16,x)
 var dist:=(1-pow(pow(absf(q.x),2.08)+pow(absf(q.y),2.08),1/2.08))*54
 dist-=rear*5.5+1.9*smoothstep(35,62,-y)*smoothstep(26,55,-x)
 dist+=1.25*exp(-pow((y-1)/7,2))*smoothstep(60,82,-x)
 dist+=brow*(4.2 if body else 3.4)+2.5*smoothstep(-53,-16,y)*smoothstep(1,14,x)
 dist+=1.1*smoothstep(-39,-10,x)*smoothstep(40,63,-y)
 var neck_edge:=(74 if body else 85)+.32*(y-30)
 var neck:=minf(neck_edge+x,y-7)
 if x< -49:
  var h:=maxf(0,5-absf(dist-neck))/5
  dist=maxf(dist,neck)+h*h*1.25
 # Follow the tilted rim independently of the scalp shading.
 var ear:=Vector2((x+59.5-.29*(y-12))/14.3,(y-12)/19.5)
 var blend:=maxf(1-smoothstep(-31,-16,y),smoothstep(8,24,-x)*(1-smoothstep(18,30,y)))
 blend=maxf(blend,smoothstep(48,65,-x))*smoothstep(.98,1.065,ear.length())
 if blend<=0: return c
 var noise:=fposmod(sin(d.dot(Vector2(23.1,81.7)))*465.2,1.0)-.5
 # Trace the temporal line from the brow and break the light at the skull ridge.
 var ridge_x:=x+24+.42*y+.009*y*y
 var light_edge:=ridge_x+18*smoothstep(27,56,-y)+.009*pow(maxf(0,-x-48),2)
 var side:=1-smoothstep(-2.2,1.7,light_edge)
 var occiput:=1-smoothstep(-1.4,1.2,x+73-.30*y+.01*y*y)
 var recess:=smoothstep(-36,-21,y)*(1-smoothstep(-8,1,y))
 var brush:=noise*.039+.012*sin(.67*x+.41*y)*sin(.43*y-.2*x)
 var light:=.97+.08*q.x-.035*q.y+brush-.09*smoothstep(.78,1.0,q.length())
 var head:=Color(1,.80,.62)*skin*light
 head=head.lerp(skin*Color(.76,.49,.35)*(.99+brush+.1*q.x),side*(.18+.23*recess))
 head=head.lerp(skin*Color(.48,.28,.21),.18*occiput)
 var edge_light:=smoothstep(.2,1.6,dist)*(1-smoothstep(2.0,4.2,dist))
 var highlight:=Vector2((x+44+.44*y)/15,(y+53+.17*x)/2.3).length()
 head=head.lightened(.085*(1-smoothstep(.55,1.18,highlight))+.17*edge_light*smoothstep(45,76,-x))
 var ear_shadow:=(1-smoothstep(1.03,1.26,ear.length()))*smoothstep(41,66,-x)
 head=head.darkened(.14*ear_shadow+.09*recess*(1-smoothstep(.1,1.1,absf(ridge_x))))
 if cut==10:
  var line:=y+39+minf(x,0)*.43+2*sin(x*.09)
  var fade:=(1-smoothstep(-5,5,line+noise*1.6))*(1-smoothstep(-8,12,y))
  head=head.lerp(hair*(.44+.32*light),fade*(.38+.065*noise))
 var muscle:=x+68+.33*(y-24)+.011*pow(y-37,2)
 var tendon:=smoothstep(20,29,y)*(1-smoothstep(43,54,y))
 var neck_tone:=.78-.18*(1-smoothstep(-5,-2,muscle))+.7*brush
 var under:=smoothstep(19,23,y+.28*(x+65))*smoothstep(40,56,-x)
 head=head.lerp(skin*Color(1,.71,.54)*neck_tone,under)
 head=head.darkened(.16*tendon*(1-smoothstep(.3,1.5,absf(muscle-3))))
 head=head.darkened(.83*(1-smoothstep(.95,1.8,dist)))
 head.a=smoothstep(-.46,.44,dist)
 if y>28:
  if x< -64 and y>37: head.a*=1-smoothstep(39,51,y)
  else: blend*=1-smoothstep(37,54,y)
 if x>0 and y> -37:
  blend*=1-smoothstep(-29,-16,y)*smoothstep(4,16,x)
  if cut==8 and x>12: blend=lerpf(blend,1-smoothstep(-23,-14,y),smoothstep(12,17,x))
 if cut==10:
  var ridge:=-38-10*smoothstep(8,51,-x)+9*smoothstep(57,95,-x)
  # Vary the length and taper of the short locks along the hairline.
  var along:=x+.42*y
  var strand:=.88*sin(along*.33)+.45*sin(along*.81)+.28*sin(along*1.47)
  var border:=y-ridge-strand
  head=head.darkened(.29*(1-smoothstep(0,2.1,border))*smoothstep(10,32,-x))
  blend*=smoothstep(-1.05,1.05,border)*smoothstep(4,20,-x)
 return c.lerp(head,blend)

static func scalp(d:Vector2,c:Color,skin:Color,hair:Color,cut:int,body:int)->Color:
 var q:=(d-Vector2(-42,-15))/Vector2(60,55)
 var r:=q.length()
 var ear:=Vector2((d.x+60)/13.5,(d.y-13)/19.0)
 var temple:=smoothstep(9,24,-d.x)
 var blend:=maxf(1-smoothstep(-31,-17,d.y),temple*(1-smoothstep(12,30,d.y)))
 blend=maxf(blend,smoothstep(50,66,-d.x))
 blend*=smoothstep(.78,.97,ear.length())
 if cut==10 and d.y< -23:
  var ridge:=21+smoothstep(30,77,-d.y)*65+sin(d.y*.47)*4
  blend*=lerpf(1,smoothstep(ridge-2,ridge+3,-d.x),smoothstep(23,39,-d.y))
 if blend<=0: return c
 var light:=.92-.28*r+.20*q.x-.17*q.y+.13*exp(-6*(q-Vector2(.33,-.55)).length_squared())
 var head:=Color(1,.82,.67)*skin*light
 if cut!=8:
  var noise:=fposmod(sin(d.dot(Vector2(23.1,81.7)))*465.2,1.0)
  var hairline:=d.y+39-maxf(0,-d.x-8)*.58-3*sin(d.x*.084)
  var fade:=(1-smoothstep(-5,17,hairline))*smoothstep(-52,-16,-d.x)
  var length:=clampf(.60+.19*noise-.26*q.y,0,.96)*fade
  head=head.lerp(hair*(.63+.28*light),length)
 var neck_edge:=(74 if body else 85)+.32*(d.y-30)
 var neck:=minf(neck_edge+d.x,d.y-9)
 var dist:=maxf((1-r)*60,neck if d.x< -48 else -100)
 head=head.lerp(skin*Color(.69,.50,.40),smoothstep(14,43,d.y))
 head=head.darkened(.68*(1-smoothstep(0,3,dist)))
 head.a=smoothstep(-.8,.8,dist)
 if d.y>28:
  if d.x< -64 and d.y>37:
   head.a*=1-smoothstep(39,51,d.y)
  else: blend*=1-smoothstep(37,54,d.y)
 if d.x>0 and d.y> -38:
  if d.x>16 and d.y< -15: return head.lerp(c,smoothstep(-24,-15,d.y))
  head.a=maxf(head.a,c.a*smoothstep(-38,-31,d.y))
  head=head.darkened(.34*smoothstep(14,19,d.x))
 return c.lerp(head,blend)

@onready var anime_atlas:Image=preload("res://art/PerfilesAnime.png").get_image()
const AnimeProfile:=preload("res://scripts/anime_profile.gd")

static func female_head(atlas:Image,a:Array,hood:bool,hair:Color,brow:Color,iris:Color,beard:Color)->Array:
 var skin:=Game.complexion(a)
 var eye:=Vector2i(464,174)
 var density:=2.0
 var extra:=68 if a[31] else 0
 var image:=AnimeProfile.portrait(atlas,a,skin,hair,brow,iris,beard,hood,density)
 var offset:=eye-Vector2i(270,170)
 if a[9]:
  var dye:=CreatorPortrait.hair_color(Game.VALUES[23],a[23])
  for y:int in range(273,455):
   for x:int in range(442,574):
    var d:=(Vector2(x,y)*0.5-Vector2(270,170))/1.4
    var opacity:=0.0
    if a[9]<4:
     var sy:=d.y+22 if a[9]==1 else d.y-9
     var sx:=d.x+sy*0.49
     if a[9]==3: sx=minf(absf(sx),absf(sx+6))
     if sy>0 and sy<21: opacity=maxf(0,1-absf(sx))*sin(sy*PI/21)
    elif d.y>6: opacity=mark_strength(a[9],d)*smoothstep(6,11,d.y)*(1-smoothstep(31,40,d.y))
    if opacity>0:
     var source:Vector2i=AnimeProfile.EYES[a[4]]+Vector2i((d*1.4/.76).round())
     var original:=atlas.get_pixelv(source)
     opacity*=original.a*smoothstep(.48,.75,original.r)*smoothstep(.035,.12,original.r-original.b)
     if a[9]==6:
      opacity*=.55*(1.-smoothstep(10.,19.,(d-Vector2(-9,18)).length()))
     var pixel:=image.get_pixel(x,y)
     image.set_pixel(x,y,Color(pixel.lerp(dye,opacity*a[24]*.01),pixel.a))
 if hood:
  var opening:=[0,537,51,503,75,452,125,389,204,338,244,326,264,335,285,362,314,430]
  for y:int in range(606):
   var edge:=seam(opening,y/2)
   image.fill_rect(Rect2i(0,y,roundi((edge-offset.x)*2),1),Color.TRANSPARENT)
 var dst:=Image.create(720,840+extra*2,false,Image.FORMAT_RGBA8)
 dst.blit_rect(image,Rect2i(Vector2i.ZERO,image.get_size()),Vector2i(0,extra*2))
 var anchor:=Vector2i(270,170+extra)
 Lineage.paint(dst,Vector2(anchor)*density,a,true,.76*density,hood)
 var bounds:=dst.get_used_rect()
 var tile:=dst.get_region(bounds)
 tile.fix_alpha_edges()
 tile.generate_mipmaps()
 return [tile,Rect2(Vector2(bounds.position)/density+Vector2(offset)-Vector2(0,extra),Vector2(bounds.size)/density),skin,density]

static func compose_face(key:Vector3i,a:Array,source:Image,origins:Image,materials:Image,root_field:Image,native:bool=false)->Array:
 var skin:=Game.complexion(a)*Color(1.0,1.22,1.49)
 var hair:=CreatorPortrait.hair_color(Game.HAIR,a[5])
 var beard:=Color(Game.HAIR[a[11]])
 var brow:=CreatorPortrait.hair_color(Game.HAIR,a[12] if a.size()>12 else a[5])
 var iris:=CreatorPortrait.hair_color(Game.VALUES[7],a[7])
 if key.x: return female_head(source,a,key.y!=0,hair,brow,iris,beard)
 var eye:=Vector2i(508,170) if key.x else Vector2i(561,162)
 # Composite at native atlas density before generating the display mipmaps.
 var density:=1.81/(1.40 if key.x else 1.49)
 var dst:=Image.create(853,450,false,Image.FORMAT_RGBA8)
 var style:int=int([0,1,2,3,2,2,0,1,1,1,1][a[4]])+4*key.x
 var scale_factor:=1.40 if key.x else 1.49

 var rim:=[0,610,38,592,61,545,99,510,166,463,219,424,243,421,258,435,280,484,307,505,338,529]
 if key.x: rim=[0,545,51,530,75,483,125,428,204,367,244,346,264,355,285,378,314,430,350,472]
 var region:=source.get_used_rect()
 for y:int in range(eye.y+40,region.end.y):
  for x:int in range(region.position.x,region.end.x):
   if x>eye.x-23 and y<eye.y+100: continue
   var neck:=source.get_pixel(x,y)
   var original_neck:=neck
   if a[4] in [8,9,10] and x<eye.x-88 and y<eye.y+112 and not key.y:
    var border:=(104 if key.x else 127)+.32*(y-eye.y-42)
    var inside:=border+x-eye.x
    if inside<0: continue
    var sample:=source.get_pixel(eye.x-90,maxi(eye.y+76,y))
    neck=neck.lerp(sample,1-smoothstep(12,30,inside))
    neck=neck.darkened(.62*(1-smoothstep(0,4,inside)))
    neck.a=smoothstep(0,1.5,inside)
    neck=neck.lerp(original_neck,smoothstep(84,112,y-eye.y))
   elif y>=eye.y+65 and y<eye.y+112 and x<eye.x-100:
    var extent:=int(125+(y-eye.y-65)*0.43) if not key.x else int(106+(y-eye.y-65)*0.41)
    if x>=eye.x-extent and (neck.a<0.7 or neck.g<neck.r*0.56):
     neck=source.get_pixel(eye.x-93,y).darkened(0.17)
   if x<eye.x-70 and y<eye.y+105 and (key.y or a[4]<8):
    var back_limit:=eye.x-(120 if key.x else 129)-int((y-eye.y-40)*0.30)
    if x<back_limit or neck.g<neck.r*0.55 or (y<eye.y+65 and x<eye.x-97-int(clampf(y-eye.y-50,0,56)*0.84)): continue
   # Neutralise the cooler neck highlights before applying the face dye.
   var value:=clampf(neck.r*0.49+neck.g*0.41+neck.b*0.10,0,1)
   var shade:=Color(minf(1.0,value*1.10),value*0.82,value*0.61,neck.a)
   if key.y and x<seam(rim, y): continue
   if key.x and key.y and y>=255 and x>=seam([255,476,266,472,300,461,318,467,346,507],y): continue
   dst.set_pixel(x,y,shade*skin)
 dst.resize(roundi(853*density),roundi(450*density),Image.INTERPOLATE_BILINEAR)
 if a[4]==10 and not key.y: crest_locks(dst,eye,density,scale_factor,hair)
 for y:int in range(6,roundi((eye.y+160)*density)):
  var py:=roundi(y/density)
  var edge:=seam(rim,py) if key.y else 0.0
  var peak:=46 if key.x else 36
  var brim:=536 if key.x else 592
  if key.y and py>=peak and py<313:
   var through:=int(lerpf(brim,469 if key.x else 530,smoothstep(peak,266,py)))
   if key.x:
    if py<100: through=mini(through,roundi(seam([46,531,56,530,71,522,90,516,100,515],py)))
    if py>=228: through=roundi(seam([228,479,244,495,257,491,267,487,300,462,313,466],py))
   var start:=int((edge-1)*density)
   if start<through*density:
    for px:int in range(start,int(through*density)):
     if dst.get_pixel(px,y).a<0.2:
      var depth:=px/density-edge
      var fold:=sin(depth*0.21+py*0.065)*0.024+exp(-depth*0.08)*0.09
      dst.set_pixel(px,y,Color(0.10+fold,0.062+fold*0.42,0.098+fold*0.7))

  for x:int in range(roundi((eye.x-235)*density),roundi((eye.x+73)*density)):
   var d:=(Vector2(x,y)/density-Vector2(eye))/scale_factor
   var ear_edge:=edge
   if key.y and a[30] and py<eye.y+18:
    var room:=1-smoothstep(14,32,absf(py-eye.y-12))
    ear_edge-=room*(1-smoothstep(4,18,py-eye.y))*(10 if key.x else 17)
   if key.y:
    if x/density<ear_edge or py<peak+maxf(0,x/density-brim)*0.43: continue
   if a[4]==4: d.y+=smoothstep(87,110,-d.x)*(0.6*d.y+16)
   var shape:=d
   if a[4]==5: shape.y-=smoothstep(88,118,-d.x)*(0.27*d.y+9)
   if a[4]==6: shape.y-=smoothstep(68,96,-d.x)*smoothstep(0,66,d.y)*18
   if a[4]==10:
    var lift:=smoothstep(28,61,-d.y)
    shape.x+=lift*(d.x*.50-2)
    shape.y-=lift*(1+smoothstep(40,84,-d.x)*4)
   if a[4]==7: shape.y*=1-smoothstep(28,78,-d.y)*0.16
   shape.x-=(a[20]-50)*0.10*smoothstep(28,60,d.y)*smoothstep(-39,-6,d.x)
   shape.x-=(a[21]-50)*0.10*(1-smoothstep(0,16,absf(d.y-23)))*smoothstep(7,24,d.x)
   var lens:=1-smoothstep(2,13,d.length())
   shape*=1-(a[22]-50)*0.004*lens
   var base_dye:=hair
   if a[4]==8 or (a[4]==10 and d.y> -31):
    base_dye=skin*Color(.76,.55,.42)
   var c:=painted_face(root_field,origins,materials,style,shape*1.81,a,skin,base_dye,brow,iris)
   if a[4] in [8,10]: c=cropped_head(d,c,skin,hair,a[4],key.x)
   elif a[4]==9:
    c=scalp(d,c,skin,hair,a[4],key.x)
   if key.y:
    var inset:=minf(x/density-ear_edge+ (12 if ear_edge<edge else 0),py-peak-maxf(0,x/density-brim)*0.43)
    c=c.darkened(0.52*(1-smoothstep(0,27,inset)))
   var facial:=false
   if a[10] and d.y>4 and d.x> -60 and d.x<32:
    var jaw:=shape*Vector2(1.81,1.98 if key.x else 1.81)
    var cut:int=a[10]
    var beard_mix:=1.0
    if cut>=8:
     if cut==8: beard_mix=.39
     if cut==9: beard_mix=smoothstep(-29,-18,d.x)
     if cut==10: beard_mix=1-smoothstep(-46,-33,d.x)
     if cut==11:
      jaw.x+=smoothstep(56,102,d.y)*(d.x+8)*.72
      jaw.y-=smoothstep(40,95,d.y)*32
     cut=4 if cut==11 else 3
    if cut==5: cut=2 if jaw.y<84 else 1
    if cut>=6:
     jaw.y+=smoothstep(52,143,jaw.y)*(40 if cut==6 else 15)
     cut=4
    var at:=Vector2i((JAWS[cut-1]+jaw).round())
    var mask:=materials.get_pixelv(at) if materials.get_size().x>at.x+3 and at.y<materials.get_height() else Color.TRANSPARENT
    if mask.b>0 and mask.a>0:
     var patch:=origins.get_pixelv(at)
     # Preserve fine tips where stubble meets the cheek.
     var nearby:=0.0
     for delta:Vector2i in [Vector2i(-3,-3),Vector2i(3,-3),Vector2i(0,-5),Vector2i(-2,0),Vector2i(2,0)]:
      nearby+=materials.get_pixelv(at+delta).a*0.2
     var fibre:=1.0-smoothstep(0.32,0.70,patch.g)
     var density_at_edge:=lerpf(fibre,1.0,smoothstep(0.48,1.0,nearby))
     patch.a*=mask.a*density_at_edge*beard_mix
     if cut>=3 and jaw.x< -42: patch.a*=smoothstep(14,49,jaw.y)
     facial=patch.a>0.0
     var strand:=strand_color(patch,beard)
     strand=strand.darkened(0.22*(1-nearby))
     c=c.blend(strand)
   if c.a<0.015: continue
   if a[9]>=4 and not facial and d.y>5 and d.x> -35 and d.x<12:
    var opacity:=mark_strength(a[9],d)*float(a[24])/100.0
    opacity*=smoothstep(5,9,d.y)*(1-smoothstep(31,40,d.y))
    c=Color(c.lerp(CreatorPortrait.hair_color(Game.VALUES[23],a[23]),opacity),c.a)
   elif a[9]>0 and a[9]<4:
    var sy:=d.y+22 if a[9]==1 else d.y-9
    var sx:=d.x+sy*0.49
    if a[9]==3: sx=minf(absf(sx),absf(sx+6))
    if sy>0 and sy<21: c=Color(c.lerp(CreatorPortrait.hair_color(Game.VALUES[23],a[23]),a[24]*0.01*maxf(0,1-absf(sx))*sin(sy*PI/21)),c.a)
   var base:=dst.get_pixel(x,y)
   if d.y>32 and base.a>0.5 and not facial:
    var neck_mix:=smoothstep(32,54,d.y)*(1-smoothstep(-47,-22,d.x))*smoothstep(-83,-55,d.x)
    # Match the jaw to the neck independently of the selected skin luminance.
    if a[4] in [8,10]:
     var jaw_fade:=smoothstep(36,52,d.y)*(1-smoothstep(-43,-20,d.x))
     c.a*=1-jaw_fade
    else:
     c.a*=1-neck_mix*smoothstep(0.13,0.54,c.g)
   dst.set_pixel(x,y,base.blend(c))
 var extra:=68 if a[31] else 0
 if extra:
  var raised:=Image.create(dst.get_width(),roundi((450+extra)*density),false,Image.FORMAT_RGBA8)
  raised.blit_rect(dst,Rect2i(Vector2i.ZERO,dst.get_size()),Vector2i(0,roundi(extra*density)))
  dst=raised
 draw_traits(dst,eye+Vector2i(0,extra),a,density,key.y!=0)
 # Preserve authored texels for the close-up. The rig always uses logical units.
 var ratio:=density if native and a[4] in [8,10] else 1.0
 if ratio==1.0: dst.resize(853,450+extra,Image.INTERPOLATE_LANCZOS)
 var bounds:=dst.get_used_rect()
 var tile:=dst.get_region(bounds)
 tile.fix_alpha_edges()
 tile.generate_mipmaps()
 var logical:=Rect2(Vector2(bounds.position)/ratio,Vector2(bounds.size)/ratio)
 logical.position.y-=extra
 return [tile,logical,Game.complexion(a),ratio]

# Piece coordinates stay in the rig's original units. The deformation tapers
# to zero at the joints so wrist sockets and foot contacts remain unchanged.
var body_cache:Dictionary={}
func body_bands(index:int,layer:Array,dst:Rect2,tint:Color,a:Array)->void:
 var area:Rect2=layer[1]
 var cache_key:=str(index,area,dst,a[0],a[1],a.slice(14,20),a[26],tint)
 if body_cache.has(cache_key):
  var cached:Array=body_cache[cache_key]
  submit_body(layer,cached[0],cached[1],cached[2],cached[3],tint)
  return
 var build:Vector4=[Vector4.ZERO,Vector4(-17,-14,-12,-12),Vector4(-10,6,-6,-3),Vector4(21,23,14,15)][a[1]]
 if game.female:
  build+=Vector4(140.,68.,75.,0.)*Lineage.BUILD[a[26]]
  build.w+=82.*Lineage.MUSCLE[a[26]]
 var points:=PackedVector2Array()
 var uv:=PackedVector2Array()
 var colors:=PackedColorArray()
 var triangles:=PackedInt32Array()
 var steps:=ceili(dst.size.y/14.0)
 for j:int in range(steps+1):
  var mid:=lerpf(dst.position.y,dst.end.y,float(j)/steps)
  var left:=0.0
  var right:=0.0
  var shade:=1.0
  if index==2:
   var chest:=1-smoothstep(0,164,absf(mid-485))
   var waist:=1-smoothstep(0,151,absf(mid-697))
   var hip:=1-smoothstep(0,150,absf(mid-885))
   var rib:=smoothstep(322,438,mid)*(1-smoothstep(516,744,mid))
   if game.female:
    chest*=0.48
    right-=rib*19+chest*44
    left+=rib*7
   var belt:=build.y*waist+build.z*hip*0.68
   right+=chest*(a[14]-50)*(1.04 if game.female else 0.65)+waist*(a[15]-50)*0.46+rib*build.x+belt
   left-=waist*(a[15]-50)*0.48-hip*(a[16]-50)*0.61-rib*build.x*0.76-belt
  elif index in [3,13]:
   var thigh:=1-smoothstep(0,190,absf(mid-1065))
   var hip:=1-smoothstep(0,140,absf(mid-913))
   var volume:=thigh*clampf((a[18]-50)*0.36+build.z-(8 if game.female else 0),-26,25)
   var definition:float=(a[19]-50)/50.0
   volume+=definition*9.*thigh
   shade+=definition*(.09*thigh-.11*(1.-smoothstep(0.,75.,absf(mid-1190.))))
   left=-volume-hip*((a[16]-50)*0.62+build.z*0.72)
   right=volume*0.91+hip*build.z*0.51
  else:
   var bicep:=1-smoothstep(0,197,absf(mid-513))
   var forearm:=1-smoothstep(0,142,absf(mid-732))
   var definition:float=(a[19]-50)/50.0
   var muscle:=clampf((a[17]-50)*0.34+definition*10+build.w,-21,28)
   var joint:=smoothstep(0,68,absf(mid-641))*smoothstep(0,85,absf(mid-766))
   right=muscle*(bicep+forearm*0.63)*joint
   if index==7: right+=build.x*0.56*(1-smoothstep(0,116,absf(mid-390)))
   left=-right
   shade+=definition*(0.14*bicep+0.08*forearm-0.18*(1-smoothstep(0,77,absf(mid-641))))
  for sx:float in [dst.position.x,dst.end.x]:
   var coord:=(Vector2(sx,mid)-area.position)/area.size
   points.append(Vector2(sx+lerpf(left,right,coord.x),mid))
   uv.append(coord)
   colors.append(Color(tint*shade,tint.a))
  if j>0:
   var n:=j*2
   triangles.append_array(PackedInt32Array([n-2,n-1,n,n,n-1,n+1]))
 if body_cache.size()>=128: body_cache.erase(body_cache.keys()[0])
 body_cache[cache_key]=[triangles,points,colors,uv]
 submit_body(layer,triangles,points,colors,uv,tint)

func submit_body(layer:Array,triangles:PackedInt32Array,points:PackedVector2Array,colors:PackedColorArray,uv:PackedVector2Array,tint:Color)->void:
 if world_actors:
  uv=Transform2D(0.0,Vector2(2,0))*uv
 RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),triangles,points,colors,uv,PackedInt32Array(),PackedFloat32Array(),layer[0].get_rid())

static func mark_strength(id:int,d:Vector2)->float:
 var q:=d-Vector2(-9,18)
 match id:
  4: return (1-smoothstep(5,6.5,absf(q.x+q.y*0.41)))*smoothstep(4,11,d.y)
  5: return (1-smoothstep(4,6,absf(d.y-14+d.x*0.15)))*smoothstep(-36,-20,d.x)
  6:
   var cell:=(q/4).floor()
   var seed_val:=sin(cell.dot(Vector2(17,91)))*391.31
   var off:=Vector2(sin(seed_val),cos(seed_val))*1.28
   return (1-smoothstep(0.35,1.14,(q.posmod(4)-Vector2(2,2)-off).length()))*(1-smoothstep(7,22,q.length()))
  7: return 1-smoothstep(1.0,1.6,(q-Vector2(7,-4)).length())
  8: return (1-smoothstep(0.5,1.6,minf(absf(q.x),absf(q.y))))*(1-smoothstep(5,9,q.length()))
  9: return (1-smoothstep(0.5,1.55,absf(q.x+4)))*(1-smoothstep(4,13,absf(q.y)))
  11: return (1-smoothstep(6,7,q.length()))*smoothstep(5,6,(q-Vector2(3,-2)).length())
  12: return 1-smoothstep(.5,1.4,absf(absf(q.x)+absf(q.y)*.65-5))
  13: return (1-smoothstep(.3,1.25,absf(fposmod(q.x+q.y*.43+2.5,5)-2.5)))*(1-smoothstep(6,10,q.length()))
  14: return 1-smoothstep(.4,1.1,minf(absf(q.length()-6),absf(q.x)+maxf(0,absf(q.y)-10)))
  15: return 1-smoothstep(1,2,minf(q.length(),minf((q-Vector2(5,-3)).length(),(q+Vector2(5,3)).length())))
  16: return (1-smoothstep(.5,1.6,absf(q.x+q.y*.55-(2 if q.y>0 else -2))))*(1-smoothstep(8,11,absf(q.y)))
  10:
   var star:=maxf(absf(q.x),absf(q.y))*0.21+minf(absf(q.x),absf(q.y))
   return 1-smoothstep(1,1.55,minf(star,minf((q-Vector2(7,4)).length(),(q+Vector2(8,3)).length())))
 return 0
var style_views:Array[SubViewport]=[]
var style_outfit:int=-1

func prepare_style_views()->void:
 style_outfit=-1
 if not style_views.is_empty() or not stage_ink.shader: return
 for index:int in Game.MFU_STYLES.size():
  var view:=SubViewport.new()
  view.name="StyleView%d"%index
  view.size=Vector2i(384,384)
  view.transparent_bg=true
  view.disable_3d=true
  view.render_target_update_mode=SubViewport.UPDATE_DISABLED
  add_child(view)
  style_views.append(view)
  var bust:=Node2D.new()
  bust.name="Portrait"
  bust.material=stage_ink.duplicate()
  bust.scale=Vector2.ONE*1.92
  bust.position=Vector2(-115.,24.)
  bust.draw.connect(draw_style_portrait.bind(bust,index))
  view.add_child(bust)

func draw_style_portrait(bust:Node2D,index:int)->void:
 if style_outfit<0: return
 var look:Array=Game.design_look(index,Game.ICON_LOOK)
 if index==0: look[9]=0
 if index==2: Game.set_skin(look,Game.MFU_SKIN)
 var ink:=bust.material as ShaderMaterial
 mfu_colors(look,false,ink)
 ink.set_shader_parameter(&"mfu_preview_shape",MfuProportions.shape(look))
 ink.set_shader_parameter(&"mfu_dressed",style_outfit<4)
 if style_outfit<4:
  ink.set_shader_parameter(&"mfu_tailoring",TravelClothes.FRONT[style_outfit])
  ink.set_shader_parameter(&"mfu_garb",TravelClothes.FITTED[style_outfit])
  ink.set_shader_parameter(&"mfu_rim",TravelClothes.RIMS[style_outfit])
 var cell:Vector2=MFU_SHEETS[MfuPose.FRONT].get_size()/Vector2(8,3)
 var quad:=PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN])
 bust.draw_colored_polygon(Transform2D(0.,cell,0.,Vector2.ZERO)*quad,Color.WHITE,Transform2D(0.,Vector2(40,74))*quad,MFU_FULL_BODY)
 var hair:=bust.get_meta(&"portrait_hair") as RefCounted if bust.has_meta(&"portrait_hair") else preload("res://scripts/mfu_hair.gd").new()
 bust.set_meta(&"portrait_hair",hair)
 hair.draw(bust,Game.MFU_STYLES[index],CreatorPortrait.hair_color(Game.HAIR,look[5]),MfuPose.FRONT,13,false)
 if look[26] or look[9]:
  var anchor:Vector3=mfu_hair.HEAD[MfuPose.FRONT][13]
  var origin:=Vector2(anchor.x,anchor.y+20.)-Lineage.ORIGIN*.43
  if not bust.has_meta(&"portrait_traits"):
   bust.set_meta(&"portrait_traits",ImageTexture.create_from_image(mfu_detail(look,false)))
  var traits:=bust.get_meta(&"portrait_traits") as Texture2D
  bust.draw_texture_rect(traits,Rect2(origin,traits.get_size()*.43),false)

func style_portrait(index:int,outfit:int,target:Rect2)->void:
 if style_views.is_empty(): return
 if style_outfit!=outfit:
  style_outfit=outfit
  for view:SubViewport in style_views:
   (view.get_child(0) as Node2D).queue_redraw()
   view.render_target_update_mode=SubViewport.UPDATE_ONCE
 var texture:=style_views[index].get_texture()
 var top:=Rect2(target.position,target.size*Vector2(1.,.84))
 canvas.draw_texture_rect_region(texture,top,Rect2(0,0,384,322.56))
 var fade:=PackedVector2Array([Vector2(0,.84),Vector2(1,.84),Vector2.ONE,Vector2.DOWN])
 var clear:=Color(WHITE,0.)
 canvas.draw_polygon(Transform2D(0.,target.size,0.,target.position)*fade,PackedColorArray([Color.WHITE,Color.WHITE,clear,clear]),fade,texture)

var anime_icons:Dictionary={}

static func initial_portrait(look:Array,density:int=1,head_only:bool=false,sharp:bool=false)->Image:
 var cut:int=look[4]
 var cell:Vector4=CreatorPortrait.CELLS[cut]
 var crop:=Rect2i(int(cell.x),int(cell.y),int(cell.z-cell.x),int(cell.w-cell.y))
 var pic:Image=CreatorPortrait.ATLAS.get_image().get_region(crop)
 var origin:Vector2=CreatorPortrait.EYES[cut]-Vector2(crop.position)
 var factor:float=.31*density
 var size:=Vector2i((Vector2(crop.size)*factor).round())
 pic.resize(size.x,size.y,Image.INTERPOLATE_LANCZOS if sharp or density>1 else Image.INTERPOLATE_BILINEAR)
 var dye:=CreatorPortrait.hair_color(Game.HAIR,look[5])
 var root_color:=CreatorPortrait.hair_color(Game.HAIR,look[33]) if look[34]==1 else dye
 var iris:=CreatorPortrait.hair_color(Game.VALUES[7],look[7])
 var skin:=Game.complexion(look)
 var tint:=skin/Color("ffd1ab")
 var face_tint:=skin/Color8(250,227,208)
 for y:int in range(size.y):
  for x:int in range(size.x):
   var pixel:=pic.get_pixel(x,y)
   if pixel.a<.01: continue
   var local:=Vector2(x,y)/factor
   # Exclude the neighbouring locks, as in creator_front.gdshader.
   var q:=local+Vector2(cell.x,cell.y)
   if ((cut==5 and q.y>=760 and q.x<970) or
    (cut==6 and q.y>=1108 and q.x>125 and q.x<255) or
    (cut==8 and q.y<798 and q.x>=970) or
    (cut==9 and q.y<1130 and absf(local.x-origin.x)>70)):
    pic.set_pixel(x,y,Color.TRANSPARENT)
    continue
   var d:=local-origin
   var eye:bool=absf(absf(d.x)-41.)<32. and absf(d.y)<16.
   var tone:=pixel
   if eye and pixel.g>pixel.r+.025 and pixel.b>pixel.r:
    tone=iris*minf(1.35,pixel.g*1.35)
   elif pixel.r-pixel.b>.09:
    tone=pixel*face_tint
   elif not eye and pixel.g<.52:
    var strand:Color=dye
    if look[34]==1:
     var radius:float=((d+Vector2(0,151))*Vector2(.82,1)).length()
     strand=dye.lerp(root_color,(1.-smoothstep(32.,134.,radius))*look[25]*.01)
    tone=strand.darkened(.87).lerp(strand,smoothstep(.02,.185,pixel.g)).lerp(strand.lightened(.45),smoothstep(.17,.5,pixel.g))
   pic.set_pixel(x,y,Color(tone,pixel.a))
 var result:=Image.create(160*density,160*density,false,Image.FORMAT_RGBA8)
 if head_only:
  var bounds:Rect2i=pic.get_used_rect()
  var dest:=(result.get_size()-bounds.size)/2
  result.blit_rect(pic,bounds,dest)
  Lineage.paint(result,Vector2(dest-bounds.position)+origin*factor,look,false,factor)
  return result
 # Match the eye and collar anchors in creator_front.gdshader.
 var eyes:=Vector2(80,73)*density
 var style:int=look[Game.CLOTHING]
 var bust:Image
 var cloth:Image
 if style<4:
  # Same frontal collar mapping as creator_front.gdshader.
  var region:=Rect2i(235,36,252,140)
  bust=preload("res://art/BaseSaten.png").get_image().get_region(region)
  var anchor:Vector3=TravelClothes.FRONT[style]
  cloth=TravelClothes.FITTED[style].get_image().get_region(Rect2i(int(anchor.x)-155,int(anchor.y)-38,310,171))
  cloth.resize(160*density,88*density,Image.INTERPOLATE_BILINEAR)
 else:
  bust=preload("res://art/TunicaFrontal.png").get_image().get_region(Rect2i(328,55,368,202))
 bust.resize(160*density,88*density,Image.INTERPOLATE_BILINEAR if cloth else Image.INTERPOLATE_LANCZOS)
 for y:int in range(88*density):
  for x:int in range(160*density):
   var lateral:=absf((x+.5)/density-80.)/.435
   var depth:=55.+float(y)/density/.435
   var pixel:Color
   if cloth:
    var source_y:int=maxi(y,25*density) if lateral<39. else y
    pixel=bust.get_pixel(x,source_y)
    pixel.a*=smoothstep(62.,74.,depth)*(1.-smoothstep(110.,140.,36.+140.*y/bust.get_height()))
    pixel=Color(pixel*tint,pixel.a).darkened(.32*(1.-smoothstep(102.,132.,depth)))
    pixel=pixel.blend(cloth.get_pixel(x,y))
   else:
    if depth<110. and lateral<31.:
     bust.set_pixel(x,y,bust.get_pixel(x,24*density))
    pixel=bust.get_pixel(x,y)
    var neck:=lateral<lerpf(31.,3.,smoothstep(122.,184.,depth))
    var chest:=depth>184.+.44*lateral
    if (neck or chest) and pixel.r-pixel.b>.14:
     pixel=Color(pixel*tint,pixel.a)
     pixel=pixel.darkened(.32*(1.-smoothstep(102.,132.,depth)))
   pixel.a*=1.-smoothstep(66.,87.,float(y)/density)
   bust.set_pixel(x,y,pixel)
 result.blit_rect(bust,bust.get_used_rect(),Vector2i(0,72*density)+bust.get_used_rect().position)
 result.blend_rect(pic,Rect2i(Vector2i.ZERO,size),Vector2i((eyes-origin*factor).round()))
 Lineage.paint(result,eyes,look,false,factor)
 return result

func anime_icon(page:int,index:int)->Texture2D:
 var key:=Vector2i(page,index)
 if anime_icons.has(key): return anime_icons[key]
 var look:Array=Game.design_look(index,Game.ICON_LOOK) if page==0 else Game.ICON_LOOK.duplicate()
 if page==2: look[4]=index
 if page==4: look[10]=index
 var icon:Image
 if page==0:
  icon=initial_portrait(look)
 else:
  var pic:=AnimeProfile.portrait(anime_atlas,look,Game.complexion(look),CreatorPortrait.hair_color(Game.HAIR,look[5]),CreatorPortrait.hair_color(Game.HAIR,look[12]),CreatorPortrait.hair_color(Game.VALUES[7],look[7]),Color(Game.HAIR[look[11]]),false,.5)
  icon=pic.get_region(Rect2i(16,0,160,160))
 icon.fix_alpha_edges()
 icon.generate_mipmaps()
 anime_icons[key]=ImageTexture.create_from_image(icon)
 return anime_icons[key]

func ui_backdrop()->void:
 wash(Rect2(432,0,341,900),Color("02020300"),Color("020203ce"),false)
 wash(Rect2(773,0,827,900),Color("020203ce"),Color("010102eb"),false)
 rule(Vector2(1103,802),777,STROKE)

func ui_tile(rect:Rect2,selected:bool,hovered:bool,group:StringName=&"")->void:
 var hover:float=ui.weight(rect,hovered)
 var tap:float=ui.pulse(rect,&"confirm" if selected else &"")
 var strength:float=ui.weight(rect.position,selected) if group==&"" else float(selected)
 if hover+strength+tap<=.001: return
 if selected and group!=&"": rect=ui.slide(group,rect)
 var center:=rect.get_center()
 var tint:Color=SILVER.lerp(UI_ACCENT,strength)
 var power:float=maxf(strength,hover*.55)
 canvas.draw_texture_rect(glow,rect.grow(3.*hover-2.*tap),false,Color(tint,.13*power+.19*tap))
 var edge:=Vector2(center.x,rect.end.y-2)
 rule(edge,rect.size.x*(.52+.48*maxf(power,hover)),Color(tint,.74*power+.24*tap))
 if selected and rect.size.x>350. and game.panel!="camp_stats":
  diamond(Vector2(rect.position.x+9,center.y),3.7+tap*2.,UI_ACCENT)

const ARM_GUIDE:=[
 ["Cuerpo a cuerpo · Presión","Acorta la distancia y encadena golpes breves. Sal de su alcance antes de la respuesta."],
 ["Cuerpo a cuerpo · Impacto","Espera a que termine el ataque rival. Aprovecha la abertura para descargar el filo a dos manos."],
 ["Alcance medio · Barridos","Deja espacio para el arco de la hoja. Anticipa el avance enemigo y corta su trayectoria."],
 ["Distancia corta · Precisión","Busca el flanco tras esquivar. Entra, asesta una estocada y retírate."],
 ["Cuerpo a cuerpo · Equilibrio","Alterna tajos y pasos laterales. Mantén al rival justo al alcance de la punta."],
 ["A distancia · Puntería","Busca una línea de tiro despejada. Dispara y cambia de posición antes de que te rodeen."],
 ["A distancia · Hechicería","Lee los movimientos del enemigo y reserva espacio para conjurar desde una posición segura."],
 ["Cuerpo a cuerpo · Defensa","Recibe la ofensiva tras el escudo. Responde con la espada cuando el rival baje la guardia."],
 ["Distancia mixta · Alternancia","Abre el duelo con el revólver. Recurre a la daga cuando el enemigo cierre la distancia."],
 ["Cuerpo a cuerpo · Ritmo","Espera el instante en que el rival se expone. Entra con un corte preciso y recupera la distancia."],
 ["A distancia · Magia oscura","Hostiga desde el límite del combate. Guía al rival hacia espacios abiertos para lanzar tus conjuros."],
 ["Distancia media · Sangre","Mantente cerca del peligro para conjurar. Elige bien cuándo avanzar y cuándo romper el contacto."]
]

const GUIDE_KATANA:Texture2D=preload("res://art/MFU/KatanaV13/Katana-Envainada.res")

func draw_arm_guide(index:int)->void:
 var sheet:Texture2D=GUIDE_KATANA if index==OriginWeapon.KATANA else ORIGIN_ARMS
 var source:Rect2=Rect2(Vector2.ZERO,sheet.get_size()) if index==OriginWeapon.KATANA else ARM_REGIONS[index]
 var extent:=source.size*minf(254./source.size.x,320./source.size.y)
 var at:=Vector2(864,478)
 shine(at,176,Color("ffffff19"))
 var item:=MagicItems.origin(index)
 if item>=0: MagicItems.draw(canvas,item,Rect2(at-extent*.5,extent),clock)
 else: canvas.draw_texture_rect_region(sheet,Rect2(at-extent*.5,extent),source)
 txt("%02d   /   %02d"%[Game.ARM_ORDER.find(index)+1,Game.ARMS.size()],Vector2(1042,367),16,SILVER)
 txt(tr(ARM_GUIDE[index][0]),Vector2(1042,416),23,WHITE,0,448,true)
 rule(Vector2(1245,439),410,STROKE)
 canvas.draw_multiline_string(font,Vector2(1042,481),tr(ARM_GUIDE[index][1]),HORIZONTAL_ALIGNMENT_LEFT,430,19,-1,SILVER)
 var points:Vector4i=Game.ARM_POINTS[index]
 var bonuses:PackedStringArray=[]
 for i:int in range(4):
  if points[i]>0: bonuses.append("+%d %s"%[points[i],tr(Game.ARM_ATTRIBUTES[i])])
 txt("   ·   ".join(bonuses),Vector2(1042,570),22,SILVER,0,440,true)
 rule(Vector2(1245,593),410,STROKE)
 canvas.draw_multiline_string(font,Vector2(1042,623),tr("Puedes cambiar tu arma principal al editar tu personaje en el Refugio. Los puntos cambian con el arma."),HORIZONTAL_ALIGNMENT_LEFT,446,17,-1,SILVER)

func creator_button(rect:Rect2,caption:String,mouse:Vector2,active:bool=false,enabled:bool=true,action:StringName=&"")->void:
 var hover:float=ui.weight(rect,enabled and rect.has_point(mouse))
 var press:float=ui.pulse(rect,action) if enabled else 0.
 var lift:float=2.*(press-hover)
 var center:=rect.get_center()+Vector2.DOWN*lift
 var tint:Color=UI_ACCENT if active and enabled else SILVER
 var power:float=maxf(hover,float(active and enabled))
 if power+press>0.:
  canvas.draw_texture_rect(glow,rect,false,Color(tint,.13*power+.16*press))
  rule(Vector2(center.x,rect.end.y-4),rect.size.x*(.52+.36*power),Color(tint,.8*power))
 var width:float=rect.size.x-16.
 if action!=&"":
  var direction:float=1. if action==&"creator_next" else -1.
  tab_key(Rect2(center+Vector2(direction*(rect.size.x*.5-24.),0)-Vector2(21,19),Vector2(42,38)),action,mouse,enabled)
  center.x-=direction*24.
  width-=54.
 var size:int=18
 while size>13 and font.get_string_size(caption,0,-1,size).x>width: size-=1
 middle(caption,center+Vector2(0,6),size,WHITE.lerp(UI_ACCENT,hover) if enabled else Color(SILVER,.48))

func draw_creator()->void:
 var g:=game
 menu_wash(350,.59)
 menu_embers(true)
 var prior:=g.female
 creator_view=true
 previewing=true
 g.female=g.draft.look[0]==1
 var head_key:=Vector3i(int(g.female),int(worn(0,1)>0),0)
 if not front.visible and not Game.beta_model(g.draft):
  if not bound_sets.has(Vector2i(head_key.x,head_key.y)): bind_skin(g.female,head_key.y>0)
  preview_face=face_layer(head_key,appearance(),preview_side)
 var zoom:=g.closeup
 var h:float=2250 if zoom else Game.PREVIEW_HEIGHT
 var height_factor:float=Game.upgrade(g.draft.look)[13]/175.0
 if zoom: h/=height_factor
 var foot:=Vector2(350,738)
 if g.custom_view():
  h=Game.PREVIEW_HEIGHT*g.preview_scale
  foot.y=g.preview_foot
  foot.x+=((318. if g.female else 249.)-350.)*smoothstep(1.,2250./(Game.PREVIEW_HEIGHT*height_factor),g.preview_scale)
 elif zoom: foot=Vector2(318 if g.female else 249,(129 if g.draft.look[31] else 100)+h*height_factor)
 else:
  canvas.draw_set_transform(foot,0,Vector2(1,0.14))
  shine(Vector2.ZERO,224,Color("030303ec"))
  canvas.draw_set_transform(Vector2.ZERO)
 if preview_side<0: foot.x=700-foot.x
 if Game.beta_model(g.draft):
  var pose: MfuPose = MfuPose.FRONT if preview_side==0 else MfuPose.IDLE
  draw_mfu(foot,h*height_factor,preview_side,Color.WHITE,pose,0.)
 elif not front.visible: cayn_pose(foot,h,preview_side,Vector2.ZERO,Color.WHITE)
 g.female=prior
 creator_view=false
 previewing=false
 wash(Rect2(0,597,1600,303),Color("00000000"),Color("000000bd"))
 var ice:=PEARL
 var grey:=SILVER
 var line:=STROKE
 var m:=get_viewport().get_mouse_position()
 if g.ruler_visible():
  for cm:int in range(0,Game.MAX_HEIGHT_CM+1,5):
   var y:=738-cm*Game.PREVIEW_HEIGHT/175
   var major:=cm%25==0 or cm==Game.MIN_HEIGHT_CM
   canvas.draw_line(Vector2(82 if major else 91,y),Vector2(103,y),Color(ice,0.46 if major else 0.21),1)
   if major: txt(str(cm),Vector2(28,y+5),14,grey,2,43)
  var level_y:=738-Game.PREVIEW_HEIGHT*height_factor
  var ruler_hot:=Game.RULER.has_point(m) or (g.ruler_drag and g.dragging==13)
  canvas.draw_line(Vector2(103,738-Game.MAX_HEIGHT_CM*Game.PREVIEW_HEIGHT/175),Vector2(103,738-Game.MIN_HEIGHT_CM*Game.PREVIEW_HEIGHT/175),Color(ice,0.62 if ruler_hot else 0.3),2)
  canvas.draw_line(Vector2(91,level_y),Vector2(194,level_y),ice,1)
  diamond(Vector2(103,level_y),8 if ruler_hot else 6,ice)
  if ruler_hot: txt("Arrastra para ajustar",Vector2(49,765),14,WHITE)
  txt(str(g.draft.look[13])+" cm",Vector2(114,level_y-8),17,ice)
 creator_button(Game.VIEW_BUTTON,tr("Rostro") if zoom else tr("Cuerpo"),m,zoom,true,&"creator_view")
 creator_button(Game.OUTFIT_BUTTON,tr("Ropa base") if g.bare_preview else tr("Con equipo"),m,g.bare_preview,true,&"creator_outfit")
 creator_button(Game.ROTATE_BUTTON,tr("Girar personaje"),m,false,true,&"rotate_creator")
 if skin_dialog:
  var bounds:=skin_dialog.get_rect()
  for edge:float in [bounds.position.y,bounds.end.y]:
   var at:=Vector2(bounds.get_center().x,edge)
   rule(at,bounds.size.x+64,PEARL)
   shine(at,22,Color(Color.WHITE,.3))
   diamond(at,6,PEARL)
  return
 ui_backdrop()
 var steps:Array=g.creator_tabs()
 var current:int=steps.size() if g.typing else steps.find(g.page)
 var heading:String=tr("Editar personaje") if g.profile else tr("Personalización")
 txt("%s    /    %02d   ·   %02d"%[heading.to_upper(),current+1,steps.size()+1],Vector2(714,58),13,ice)
 var first_x:float=Game.step_rect(0,steps.size()).get_center().x
 var last_x:float=Game.step_rect(steps.size(),steps.size()).get_center().x
 var axis_x:float=clampf(tab_x,first_x,last_x)
 var stroke:float=maxf(1.,1./get_screen_transform().get_scale().x)
 var pulse:float=.5+.5*sin(clock*2.35)
 # El corte de color sigue al indicador durante el cambio de sección.
 if axis_x-first_x>10.:
  wash(Rect2(first_x,160.5-stroke*.5,axis_x-first_x-10.,stroke),Color(charts.PALE,.19),Color(charts.PALE,.56),false)
 var gold_start:=Color("ffdc69")
 var gold_end:Color=charts.GOLD.lerp(charts.PALE,.78)
 if last_x-axis_x>10.:
  var start_x:float=axis_x+10.
  var fade_x:float=minf(start_x+86.,last_x)
  var dim:=Color(charts.GOLD,.23)
  wash(Rect2(start_x,160.5-stroke*.5,fade_x-start_x,stroke),gold_start,dim,false)
  if fade_x<last_x:
   wash(Rect2(fade_x,160.5-stroke*.5,last_x-fade_x,stroke),dim,Color(gold_end,.09),false)
 for i:int in range(steps.size()+1):
  var cell:Rect2=Game.step_rect(i,steps.size())
  var point:=Vector2(cell.get_center().x,160)
  var active:bool=i==current
  var hovered:bool=cell.has_point(m)
  var caption:String=tr("Nombre") if i==steps.size() else tr(Game.STEP_LABELS[steps[i]])
  var size:int=19 if active else 17
  while size>12 and font.get_string_size(caption,0,-1,size).x>cell.size.x-6: size-=1
  if i==steps.size() and not g.arm_ready():
   canvas.draw_arc(point+Vector2.UP,4.,PI,TAU,16,grey,1.5,true)
   canvas.draw_rect(Rect2(point-Vector2(6,1),Vector2(12,9)),grey)
   diamond(point+Vector2(0,3),2,INK)
   middle(caption,point+Vector2(0,34),size,Color(grey,.65))
   if hovered: txt(tr("Primero elige tu arma principal"),Vector2(938,850),14,grey,1,196)
   continue
  var hover:float=ui.weight(cell,hovered)
  var press:float=ui.pulse(cell)
  if hover+press>0.: shine(point,25,Color(SILVER,.32*hover+.32*press))
  var weight:=1.-smoothstep(0.,cell.size.x,absf(point.x-tab_x))
  var future:float=smoothstep(-10.,10.,point.x-axis_x)
  var progress:float=1.-exp(-maxf(0.,point.x-axis_x)/82.)
  var tone:=Color(charts.PALE,.64).lerp(gold_start.lerp(Color(gold_end,.25),progress),future)
  diamond(point,3.4+1.6*hover,tone.lerp(WHITE,hover))
  middle(caption,point+Vector2(0,34.-3.*hover+2.*press),size,SILVER.lerp(WHITE,hover).lerp(UI_ACCENT,weight))
 var marker:=Vector2(axis_x,160)
 shine(marker,22,Color(INK,.72))
 shine(marker,26.+4.*pulse,Color(gold_start,.48+.16*pulse))
 diamond(marker,7.,gold_start)
 diamond(marker,4.,INK)
 diamond(marker,1.8,WHITE)
 rule(Vector2(axis_x,207),Game.step_rect(current,steps.size()).size.x*.88,Color(charts.GOLD,.72))
 var offset_x:=signf(tab_target-tab_origin)*14.*pow(1.-tab_progress,3.)
 if g.typing:
  middle(tr("Nombre del personaje"),Vector2(1103+offset_x,260),36,WHITE,true)
  var label:String=g.draft.label
  var field:=Rect2(820,308,566,70)
  if g.select_name: canvas.draw_texture_rect(glow,field,false,Color("ffffff40"))
  var value:String=tr("Escribe un nombre") if label.is_empty() else label
  middle(value,Vector2(1103,353),28,grey if label.is_empty() else WHITE,true)
  if not g.select_name and sin(clock*6)>0:
   var cursor:float=1103+serif.get_string_size(value,0,-1,28).x*.5+4
   canvas.draw_line(Vector2(cursor,329),Vector2(cursor,357),ice,1.5)
  rule(Vector2(1103,378),566,ice)
  if g.missing_name: middle(tr("Elige un nombre para continuar"),Vector2(1103,411),17,Color("fcb9a6"))
  if g.name_index>=0:
   var letter:String=Game.NAME_CHARS[g.name_index]
   middle(tr("Espacio") if letter==" " else letter,Vector2(1103,443),22,ice)
   middle(tr("Arriba y abajo para elegir · Derecha para añadir · Izquierda para borrar"),Vector2(1103,476),16,grey)
  creator_button(Game.NAME_BACK,tr("Volver"),m)
  creator_button(Game.NAME_SAVE,tr("Guardar") if g.profile else tr("Crear personaje"),m,true,g.can_save_profile())
  reveal_tab()
  return
 heading(tr(Game.PAGES[g.page]),Vector2(711+offset_x,110),29,Color(IVORY,.35+.65*smoothstep(0.,1.,tab_progress)),355)
 creator_button(Game.RESET_BUTTON,tr("Restablecer"),m)
 creator_button(Game.RANDOM_BUTTON,tr("Al azar"),m)
 creator_button(Game.UNDO_BUTTON,tr("Deshacer"),m,false,not g.previous_looks.is_empty())
 var hair_page:bool=g.page==8
 var design:int=g.selected_design() if g.page==0 else -1
 for i:int in range(g.creator_fields().size()):
  var k:int=g.creator_fields()[i]
  var v:int=g.draft.look[k]
  var r:=g.creator_rect(i)
  if k==4: continue
  var enter:float=1.-smoothstep(.035*i,.72+.035*i,tab_progress)
  var y:=r.get_center().y+6.*enter
  var focused:bool=i==g.row and not g.typing
  if g.page==0:
   ui_tile(r,focused,r.has_point(m),&"creator_rows")
   var x:float=r.get_center().x+102.
   txt(tr(Game.LABELS[k]),Vector2(734,y+7),19,ice if focused else SILVER)
   var change:float=ui.reveal(Vector2i(k,3),v,.18)
   middle(tr(Game.VALUES[k][v]),Vector2(x,y+7+5.*(1.-change)),23,WHITE,true)
   for direction:int in [-1,1]:
    var arrow:=Game.style_arrow(r,direction)
    var point:=arrow.get_center()
    var motion:float=ui.weight(arrow,arrow.has_point(m))-ui.pulse(arrow)
    middle("‹" if direction<0 else "›",point+Vector2(direction*4.*motion,8),29,ice,true)
   continue
  if not focused: rule(Vector2(1103,r.end.y-1),766,Color(SILVER,.15))
  ui_tile(Rect2(698,r.position.y,800,r.size.y),focused,r.has_point(m),&"creator_rows")
  var caption:String=tr("Color de raíces") if k==33 and g.draft.look[34] else tr(Game.LABELS[k])
  if hair_page and k==5: caption=tr("Color base")
  if hair_page and k==34: caption=tr("Efecto")
  txt(caption,Vector2(724,y+7),19,ice if focused else SILVER)
  if k in Game.PALETTES:
   var can_mix:bool=k in Game.CUSTOM_DYES
   if can_mix:
    var button:Rect2=Game.dye_button(y)
    var tone:=CreatorPortrait.hair_color(Game.VALUES[k],v)
    var chip:=button.get_center()-Vector2(23,0)
    ui_tile(button,v<0,button.has_point(m))
    canvas.draw_circle(chip,12,tone,true,-1,true)
    canvas.draw_arc(chip,13,0,TAU,32,Color.WHITE if v<0 else SILVER,1.5,true)
    middle("+",button.get_center()+Vector2(13,6),21,WHITE)
   for j:int in range(g.choice_count(k)):
    var p:=Vector2(Game.DYE_START+j*Game.DYE_STEP,y) if can_mix else Vector2(965+j*48,y)
    if k==33 and j==Game.AUTO_STREAK:
     middle(tr("Auto"),p+Vector2(0,5),15,ice if v==j else grey)
     if v==j: diamond(p+Vector2(0,15),3,ice)
     continue
    var hover:float=ui.weight(p,p.distance_to(m)<20)
    canvas.draw_circle(p,(13. if can_mix else 15.)+1.6*hover,Color(Game.SKIN_SWATCHES[j] if k==3 else Game.VALUES[k][j]),true,-1,true)
    canvas.draw_arc(p,13 if can_mix else 15,0,TAU,48,Color("ffffff30"),1,true)
    if v==j and (k!=3 or Game.complexion(g.draft.look).to_html(false)==Game.SKIN_SWATCHES[j]):
     var ring:Rect2=ui.slide(Vector2i(k,1),Rect2(p,Vector2.ZERO),.14)
     canvas.draw_arc(ring.position,17 if can_mix else 19,0,TAU,48,Color.WHITE if can_mix else ice,2.5,true)
    elif p.distance_to(m)<20: canvas.draw_arc(p,18,0,TAU,48,grey,1,true)
  elif Game.LIMITS.has(k):
   var limits:Array=Game.LIMITS[k]
   var amount:=inverse_lerp(limits[0],limits[1],v)
   var at:=Vector2(959+414*amount,y)
   if g.dragging==k: ui.slides.erase(Vector2i(k,2))
   else: at=ui.slide(Vector2i(k,2),Rect2(at,Vector2.ZERO),.12).position
   canvas.draw_line(Vector2(959,y),Vector2(1373,y),line,3)
   canvas.draw_line(Vector2(959,y),at,ice,3)
   shine(at,20,Color("ffffff21"))
   diamond(at,10,ice)
   diamond(at,5,Color.BLACK)
   txt(str(v)+(" cm" if k==13 else ("%" if k==43 else "")),Vector2(1384,y+6),17,WHITE,2,93)
  else:
   middle("‹",Vector2(Game.ARROW_LEFT_X,y+8),28,ice,true)
   var value_label:String=tr("Sin seleccionar") if k==Game.INITIAL_WEAPON_INDEX and not g.arm_ready() else tr(Game.VALUES[k][v])
   var reveal:float=ui.reveal(Vector2i(k,3),v,.15)
   middle(value_label,Vector2(1210,y+7+4.*(1.-reveal)),22,Color(WHITE,.55+.45*reveal),true)
   middle("›",Vector2(Game.ARROW_RIGHT_X,y+8),28,ice,true)

 if g.page==5:
  var sample:=Game.complexion(g.draft.look)
  var chip:=Vector2(1325,Game.skin_chip(g.page).get_center().y)
  if Game.skin_chip(g.page).has_point(m): canvas.draw_texture_rect(glow,Game.skin_chip(g.page),false,Color("ffffff20"))
  box(Rect2(chip-Vector2(12,12),Vector2(24,24)),sample,ice)
  txt("#"+sample.to_html(false).to_upper()+"  ›",chip+Vector2(24,6),17,WHITE)
 if g.page==6:
  var lore:Array=["Rasgos humanos y orejas redondeadas.","Orejas finas con una punta elevada.","Orejas anchas con pliegues profundos.","Cuernos curvos y orejas afiladas.","Orejas largas y delicadas de perfil alto.","Orejas robustas de punta corta."]
  if g.draft.look[0]==1:
   lore=["Rasgos humanos y orejas redondeadas.","Pómulos altos y mirada almendrada.","Nariz afilada, pupilas verticales y colmillos.","Escamas de brasa, ojos oscuros y colmillos.","Mirada luminosa y lunas en los pómulos.","Mandíbula ancha y defensas de marfil."]
  txt(lore[g.draft.look[26]],Vector2(735,504),20,WHITE,0,-1,true)
  txt("Combina las orejas y los cuernos de cualquier linaje.",Vector2(735,540),16,grey)
 if g.page==7:
  if g.arm_ready():
   draw_arm_guide(g.draft.look[32])
  else:
   middle(tr("Elige un arma con las flechas para desbloquear el nombre."),Vector2(1103,402),19,WHITE,true)
   middle(tr("Podrás cambiarla en el Refugio."),Vector2(1103,444),17,grey)
 if g.page in [0,2,4]:


  if g.page==4: txt("Vello facial",Vector2(714,Game.gallery(4).position.y-9),16,grey)
  var beta_hair:bool=g.page==2 and Game.beta_model(g.draft)
  var gallery_dye:Color=CreatorPortrait.hair_color(Game.HAIR,g.draft.look[5]) if beta_hair else Color.WHITE
  for i:int in range(Game.gallery_count(g.page,beta_hair)):
   var rect:=Game.gallery_cell(g.page,i,g.draft.look[0]==1,beta_hair)
   var sel:bool=design==i if g.page==0 else g.draft.look[4 if g.page==2 else 10]==i
   if beta_hair: sel=i==int(g.draft.get("mfu_hair",0))
   var hot:=rect.has_point(m)
   ui_tile(rect,sel,hot,&"gallery")
   if sel and g.page!=0 and g.row==0: diamond(rect.position+Vector2(11,11),4,ice)
   if beta_hair:
    var lift:float=ui.weight(rect,hot)-ui.pulse(rect)
    var thumb:=Rect2(rect.get_center()-Vector2(45,57+2.*lift),Vector2(90,90)).grow(3.*lift)
    canvas.draw_texture_rect_region(preload("res://scripts/soul_turn.gd").PICKUP,thumb,Rect2(67,-11,198,198))
    if i>0:
     mfu_hair.draw_icon(canvas,i,thumb,gallery_dye)
    middle("%02d"%(i+1),Vector2(rect.get_center().x,rect.end.y-10),17,UI_ACCENT if sel else SILVER)
    continue
   var tile:=art[ART.find("choices")].get_height()/6
   var origin:=Vector2(i,3*g.draft.look[0]+int(g.page/2))*tile
   var center_tile:=rect.get_center()
   var span:=minf(rect.size.x,rect.size.y-18)
   if g.page==0: span=179.+4.*(ui.weight(rect,hot)-ui.pulse(rect))
   var crop:=Vector2(tile,tile)

   var src:=Rect2(origin,crop)
   var size:=Vector2(span,span*crop.y/crop.x)
   var target:=Rect2(Vector2(center_tile.x-size.x/2,rect.end.y-24-size.y),size)
   if g.page==0: target.position.y-=14.
   if g.page==4: target.position.y+=1
   if g.page==2:
    target=Rect2(center_tile.x-56,center_tile.y-71,112,112)
   if g.draft.look[0]==1 and g.page==2:
    var crop_center:Vector2=front.EYES[i]-Vector2(0,39)
    var cut_rect:=Rect2(crop_center-Vector2(156,156),Vector2(312,312))
    var cell:Vector4=front.CELLS[i]
    var clipped:=cut_rect.intersection(Rect2(cell.x,cell.y,cell.z-cell.x,cell.w-cell.y))
    var factor:=target.size.x/312.
    canvas.draw_texture_rect_region(front.ATLAS,Rect2(target.position+(clipped.position-cut_rect.position)*factor,clipped.size*factor),clipped)
   elif g.draft.look[0]==1:
    style_portrait(i,g.draft.look[Game.CLOTHING],target)
   else:
    canvas.draw_texture_rect_region(art[ART.find("choices")],target,src,Color.WHITE)

   var caption:String=Game.DESIGN_NAMES[i] if g.page==0 else Game.VALUES[4 if g.page==2 else 10][i]
   if g.page==0:
    var title:=Vector2(center_tile.x,rect.end.y-13)
    middle(tr(caption),title,23,UI_ACCENT if sel else WHITE,true)
    if sel:
     var gap:float=serif.get_string_size(tr(caption),0,-1,23).x*.5+16.
     for sign_x:int in [-1,1]: diamond(title+Vector2(sign_x*gap,-7),4.,UI_ACCENT)
   else:
    middle(tr(caption),Vector2(center_tile.x,rect.end.y-10),15 if g.page==2 else 16,ice if sel else WHITE)
 reveal_tab()
 var locked:bool=g.page==7 and not g.arm_ready()
 creator_button(Game.PREVIOUS_BUTTON,tr("Volver") if current==0 else tr("Anterior"),m,false,true,&"creator_previous")
 var next_label:String=tr("Elegir nombre") if g.page==7 else tr("Siguiente") + "   ·   " + tr(Game.PAGES[steps[current+1]])
 creator_button(Game.NEXT_BUTTON,next_label,m,true,not locked,&"creator_next")

var skin_dialog:PanelContainer
var skin_before:Color
var color_field:int=3
var previous_dye:int=0

func dialog_color()->Color:
 if color_field==3: return Game.complexion(game.draft.look)
 return CreatorPortrait.hair_color(Game.VALUES[color_field],game.draft.look[color_field])

func preview_color(tone:Color)->void:
 if color_field==3: Game.set_skin(game.draft.look,tone.to_html(false))
 else: game.draft.look[color_field]=-1-(tone.to_rgba32()>>8)

var skin_hex:LineEdit
var wheel:Control
var hsv:Vector3
var drag_zone:int=0
var accept_skin:Button

func wheel_update(sync_text:bool=true)->void:
 var tone:=Color.from_hsv(hsv.x,hsv.y,hsv.z)
 preview_color(tone)
 if sync_text: skin_hex.text="#"+tone.to_html(false).to_upper()
 accept_skin.disabled=false
 skin_hex.modulate=WHITE
 wheel.queue_redraw()

func color_navigation(event:InputEvent)->bool:
 if not (event is InputEventJoypadButton or event is InputEventKey): return false
 if event is InputEventKey and skin_hex.has_focus() and not event.is_action_pressed(&"ui_text_submit"): return false
 if event.is_action_pressed(&"creator_color"):
  drag_zone=1 if drag_zone!=1 else 2
  wheel.queue_redraw()
  return true
 if event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"ui_text_submit"):
  if not accept_skin.disabled: close_skin_dialog(true)
  return true
 var x:float=float(event.is_action_pressed(&"ui_right",true))-float(event.is_action_pressed(&"ui_left",true))
 var y:float=float(event.is_action_pressed(&"ui_up",true))-float(event.is_action_pressed(&"ui_down",true))
 if x==0. and y==0.: return false
 if drag_zone==1: hsv.x=fposmod(hsv.x+(x+y)/48.,1.)
 else:
  hsv.y=clampf(hsv.y+x*.04,0.,1.)
  hsv.z=clampf(hsv.z+y*.04,0.,1.)
 wheel_update()
 return true

func wheel_input(e:InputEvent)->void:
 if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT: return
 if not (e is InputEventMouseButton or e is InputEventMouseMotion): return
 var p:Vector2=e.position-Vector2(210,160)
 if e is InputEventMouseButton:
  drag_zone=0
  if not e.pressed: return
  if absf(p.length()-139)<16: drag_zone=1
  elif maxf(absf(p.x),absf(p.y))<=83: drag_zone=2
 if e is InputEventMouseMotion and not (e.button_mask&MOUSE_BUTTON_MASK_LEFT): return
 if drag_zone==1: hsv.x=fposmod(p.angle()/TAU,1)
 elif drag_zone==2:
  hsv.y=clampf(p.x/166+0.5,0,1)
  hsv.z=clampf(0.5-p.y/166,0,1)
 else: return
 wheel_update()

func paint_wheel()->void:
 var c:=Vector2(210,160)
 wheel.draw_circle(c,151,Color("00000080"),true,-1,true)
 for i:int in range(240):
  wheel.draw_arc(c,139,i*TAU/240,(i+1.25)*TAU/240,3,Color.from_hsv(i/240.0,.76,.9),16,true)
 for radius:int in [128,150]:
  wheel.draw_arc(c,radius,0,TAU,180,Color(PEARL,.65),1,true)
 for i:int in range(48):
  var axis:=Vector2.from_angle(i*TAU/48.)
  var major:bool=i%4==0
  wheel.draw_line(c+axis*153,c+axis*(160 if major else 156),PEARL if major else Color(PEARL,.38),1,true)
 for side:float in [-1.,1.]:
  var tip:=c+Vector2(side*174.,0)
  wheel.draw_line(tip,tip+Vector2(side*36,0),Color(PEARL,.45),1,true)
  wheel.draw_colored_polygon(PackedVector2Array([tip+Vector2.UP*5,tip+Vector2.RIGHT*3,tip+Vector2.DOWN*5,tip+Vector2.LEFT*3]),PEARL)
 wheel.draw_rect(Rect2(c-Vector2(87,87),Vector2(174,174)),Color(PEARL,.48),false,1)
 var corners:=PackedVector2Array([c+Vector2(-83,-83),c+Vector2(83,-83),c+Vector2(83,83),c+Vector2(-83,83)])
 wheel.draw_polygon(corners,PackedColorArray([Color.WHITE,Color.from_hsv(hsv.x,1,1),Color.from_hsv(hsv.x,1,1),Color.WHITE]))
 wheel.draw_polygon(corners,PackedColorArray([Color("00000000"),Color("00000000"),Color.BLACK,Color.BLACK]))
 wheel.draw_rect(Rect2(c-Vector2(83,83),Vector2(166,166)),Color(WHITE,.45),false,1)
 for p:Vector2 in [c+Vector2.from_angle(hsv.x*TAU)*139,c+Vector2(hsv.y-0.5,0.5-hsv.z)*166]:
  if (drag_zone==1)==(p.distance_to(c)>120.): wheel.draw_arc(p,10,0,TAU,32,Color.WHITE,1.5,true)
  wheel.draw_arc(p,6,0,TAU,32,Color.BLACK,4,true)
  wheel.draw_arc(p,6,0,TAU,32,WHITE,2,true)
 for i:int in range(2):
  var swatch:=Rect2(222*i,365,198,34)
  var accent:Color=SILVER if i==0 else PEARL
  wheel.draw_string(serif,swatch.position-Vector2(0,12),tr("Anterior") if i==0 else tr("Nuevo"),HORIZONTAL_ALIGNMENT_CENTER,198,17,accent)
  wheel.draw_rect(swatch,skin_before if i==0 else dialog_color())
  wheel.draw_rect(swatch.grow(3),Color(accent,.65),false,1)
 wheel.draw_polyline(PackedVector2Array([Vector2(206,376),Vector2(213,382),Vector2(206,388)]),PEARL,1.5,true)

func skin_style(fill:String,edge:String)->StyleBoxFlat:
 var style:=StyleBoxFlat.new()
 style.set_corner_radius_all(0)
 style.bg_color=Color(fill)
 style.border_color=Color(edge)
 style.set_border_width_all(1)
 style.set_content_margin_all(9)
 return style

func open_skin_dialog(field:int=3)->void:
 if skin_dialog: return
 drag_zone=0
 color_field=field
 previous_dye=game.draft.look[field]
 skin_before=dialog_color()
 hsv=Vector3(skin_before.h,skin_before.s,skin_before.v)
 skin_dialog=PanelContainer.new()
 skin_dialog.name="ColorPalette"
 add_child(skin_dialog)
 skin_dialog.modulate.a=0.
 skin_dialog.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).tween_property(skin_dialog,"modulate:a",1.,OPEN_SECONDS)
 var bg:=skin_style("030304fa","ffffff35")
 bg.set_content_margin_all(34)
 bg.shadow_size=18
 bg.shadow_color=Color("00000099")
 skin_dialog.add_theme_stylebox_override("panel",bg)
 var list:=VBoxContainer.new()
 list.add_theme_constant_override("separation",14)
 skin_dialog.add_child(list)
 var title:=Label.new()
 title.text=tr("Tono de piel") if field==3 else tr(Game.LABELS[field])
 title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 title.add_theme_font_override("font",serif)
 title.add_theme_font_size_override("font_size",28)
 title.add_theme_color_override("font_color",WHITE)
 list.add_child(title)
 wheel=Control.new()
 wheel.name="Wheel"
 wheel.custom_minimum_size=Vector2(420,408)
 wheel.draw.connect(paint_wheel)
 wheel.gui_input.connect(wheel_input)
 list.add_child(wheel)
 skin_hex=LineEdit.new()
 skin_hex.alignment=HORIZONTAL_ALIGNMENT_CENTER
 skin_hex.add_theme_font_size_override("font_size",18)
 skin_hex.text="#"+skin_before.to_html(false).to_upper()
 skin_hex.select_all_on_focus=true
 skin_hex.add_theme_font_override("font",font)
 skin_hex.add_theme_color_override("font_color",WHITE)
 skin_hex.add_theme_color_override("caret_color",Color.WHITE)
 skin_hex.add_theme_stylebox_override("normal",skin_style("00000080","ffffff30"))
 skin_hex.add_theme_stylebox_override("focus",skin_style("030304bc","ffffff88"))
 skin_hex.text_changed.connect(func(value:String):
  var code:=value.strip_edges().trim_prefix("#")
  if code.length()!=6 or not code.is_valid_hex_number(false):
   accept_skin.disabled=true
   skin_hex.modulate=Color("ef9684")
   return
  var tone:=Color(code)
  hsv=Vector3(tone.h,tone.s,tone.v)
  wheel_update(false))
 list.add_child(skin_hex)
 var actions:=HBoxContainer.new()
 actions.add_theme_constant_override("separation",12)
 list.add_child(actions)
 for save:bool in [false,true]:
  var button:=Button.new()
  if save: accept_skin=button
  button.text=tr("Aplicar") if save else tr("Cancelar")
  button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  button.custom_minimum_size.y=46
  button.add_theme_stylebox_override("normal",skin_style("ffffff18","ffffff66") if save else skin_style("00000044","ffffff40"))
  button.add_theme_stylebox_override("hover",skin_style("ffffff30","f6f6f6") if save else skin_style("ffffff13","ffffff99"))
  button.add_theme_stylebox_override("pressed",skin_style("00000066","ffffffaa"))
  button.add_theme_font_override("font",serif)
  button.add_theme_font_size_override("font_size",18)
  button.add_theme_color_override("font_color",Color.WHITE if save else SILVER)
  button.add_theme_color_override("font_hover_color",WHITE)
  button.mouse_entered.connect(animate_palette_button.bind(button,1.04))
  button.mouse_exited.connect(animate_palette_button.bind(button,1.))
  button.button_down.connect(animate_palette_button.bind(button,.96))
  button.button_up.connect(animate_palette_button.bind(button,1.))
  button.pressed.connect(close_skin_dialog.bind(save))
  actions.add_child(button)
 skin_dialog.reset_size()
 skin_dialog.position=Vector2(1100,450)-skin_dialog.size/2

func animate_palette_button(button:Button,factor:float)->void:
 var previous:Tween=button.get_meta(&"scale_tween") if button.has_meta(&"scale_tween") else null
 if previous: previous.kill()
 button.pivot_offset=button.size*.5
 var tween:=button.create_tween()
 button.set_meta(&"scale_tween",tween)
 tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).tween_property(button,"scale",Vector2.ONE*factor,.13)

func close_skin_dialog(apply:bool)->void:
 var chosen:=dialog_color()
 if color_field==3: preview_color(skin_before)
 else: game.draft.look[color_field]=previous_dye
 if apply and chosen!=skin_before:
  game.remember()
  preview_color(chosen)
 skin_dialog.hide()
 skin_dialog.queue_free()
 skin_dialog=null
