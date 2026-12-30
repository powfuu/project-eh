extends TextureRect

const GAME_SCENE: String = "res://scenes/EchoesOfDawn.tscn"
const INTRO: String = "res://art/LemonStudioIntro.res"
const TITLE: String = "res://Videos/Echoes_of_Dawn_inicio.res"
const INTRO_SPEED: float = 1.65
const LOGO_SPEED: float = 1.32
# A partir del fotograma 250, el vídeo cambia de golpe la orientación de los gajos.
const LEMON_FRAME: int = 249
const LETTERS_FRAME: int = 318
const LEMON_SETTLED_FRAME: int = 326
const LETTER_REGIONS: Array[Rect2] = [Rect2(0,0,673,1080),Rect2(816,0,1104,1080)]
const LOGO_SCALE: float = 0.5
const NAME_REVEALED_FRAME: int = 342

var frames: Array[PackedByteArray] = []
var fps: int
var elapsed: float = 0.0
var current: int = -1
var image: Image = Image.new()
var screen: ImageTexture
var lemon: ImageTexture
var next_screen:ImageTexture
var decode_job:int=-1
var frame_mix:float=0.0
const MAIN_PT:int=24
const TITLE_MOTION:Texture2D=preload("res://Videos/TitleMotion.res")
const TITLE_SPEED:float=0.68
var title_active: bool = false
var leaving: bool = false
var curtain:=ColorRect.new()
var sparks:ShaderMaterial

const Settings=preload("res://scripts/menu_settings.gd")
const SaveSlot=preload("res://scripts/save_slot.gd")
const Territories=preload("res://scripts/territories.gd")
const NUMERALS:Font=preload("res://fonts/Cinzel.ttf")
enum Page { PROMPT, MAIN, SETTINGS, CONFIRM, LOAD, REPLACE, DELETE }
const DELETE_ACTION:StringName=&"title_delete"
const HOLD_SECONDS:float=1.2
var held_slot:int=-1
var hold_time:float=0.0
var released_progress:float=0.0
var released_at:float=0.0
var hold_input:InputEvent
var hint_device:int=-1
var portrait_circle:=PackedVector2Array()
var portrait_uv:=PackedVector2Array()
var previous_list:Page=Page.LOAD
var picker_amount:float=0.0
var portraits:Dictionary={}
var prepared_game:PackedScene

var slots:Array[Dictionary]=[]
var chosen:int=0
var latest:int=-1
var confirm_after:int=0
var page:Page=Page.PROMPT
var selection:int=0
var available:bool=false
var rows:Array=[]
var notice:String=""
var menu_layer:Control
var back_press:Control
var serif:=FontVariation.new()
var item_style:=preload("res://scripts/menu_item.gd").new()
var motion:=preload("res://scripts/ui_motion.gd").new()
const SOUL_FLAME:=preload("res://art/LlamaAlma.svg")
var transition:Tween
var page_entered:float=0.0
var opening_menu:bool=false
var outgoing_prompt_alpha:float=0.0
const ROW_STAGGER:=0.055
var menu_amount:float=0.0
var last_touch:int=-1000
var skip_menu:bool=false

func _start_windows_panel(panel:String)->void:
 var paths:PackedStringArray=OS.get_environment("PATH").split(";",false)
 paths.append(OS.get_environment("USERPROFILE").path_join(".cache/codex-runtimes/codex-primary-runtime/dependencies/python"))
 for directory:String in paths:
  if directory.to_lower().ends_with("windowsapps"): continue
  for executable:String in ["pythonw.exe","pyw.exe"]:
   var interpreter:String=directory.path_join(executable)
   if FileAccess.file_exists(interpreter) and OS.create_process(interpreter,[panel,"--background"])>0:
    return
 push_warning("dev_options requiere Python 3 para Windows (pythonw.exe o pyw.exe).")

func _dev_options()->Dictionary:
 const OPTIONS:String="res://.lemon/dev_options.json"
 if not OS.has_feature("editor") or get_tree().has_meta(&"return_to_title") or "--verify" in OS.get_cmdline_user_args():
  return {}
 const PANEL:String="res://dev_options.command"
 if FileAccess.file_exists(PANEL):
  for argument:String in OS.get_cmdline_user_args():
   if argument.begins_with("--lemon-port="):
    if OS.has_feature("macos"):
     OS.create_process("/usr/bin/env",["python3",ProjectSettings.globalize_path(PANEL),"--auto"])
    elif OS.has_feature("windows"):
     _start_windows_panel(ProjectSettings.globalize_path(PANEL))
    break
 if not FileAccess.file_exists(OPTIONS): return {}
 var data:Variant=JSON.parse_string(FileAccess.get_file_as_string(OPTIONS))
 if data is Dictionary and data.get("skip_intro") is bool and data.get("skip_menu") is bool:
  return data
 return {}

func _start_first_slot()->bool:
 for index:int in SaveSlot.PATHS.size():
  if SaveSlot.read(ConfigFile.new(),index):
   get_tree().set_meta(&"save_index",index)
   return true
 var free_slot:int=SaveSlot.free_index()
 if free_slot<0: return false
 get_tree().set_meta(&"save_index",free_slot)
 get_tree().set_meta(&"new_game",true)
 return true

func _ready() -> void:
 preload("res://scripts/menu_item.gd").configure_text(get_window())
 _prepare_menu()
 if "--verify" not in OS.get_cmdline_user_args():
  if SaveSlot.migrate()!=OK:
   OS.alert(tr("No se pudieron importar las partidas. Los originales siguen intactos."),ProjectSettings.get_setting("application/config/name"))
   get_tree().quit(1)
   return
  Settings.apply_saved(get_window())
 ResourceLoader.load_threaded_request(GAME_SCENE,"PackedScene")
 var options:Dictionary=_dev_options()
 skip_menu=options.get("skip_menu",false)
 if not skip_menu: ResourceLoader.load_threaded_request(TITLE)
 curtain.color=Color.BLACK
 curtain.mouse_filter=Control.MOUSE_FILTER_IGNORE
 curtain.modulate.a=0.0
 curtain.z_index=1
 add_child(curtain)
 curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 if get_tree().has_meta(&"return_to_title"):
  get_tree().remove_meta(&"return_to_title")
  _show_title()
  return
 if not options.get("skip_intro",false) and ResourceLoader.exists(INTRO):
  var clip: Resource = load(INTRO)
  if clip:
   frames.assign(clip.get_meta("frames",[]))
   fps=clip.get_meta("fps")
 if frames.is_empty() or fps<=0:
  set_process(false)
  _show_title.call_deferred()
  return
 frames.resize(mini(frames.size(),NAME_REVEALED_FRAME+1))
 _show_frame(0)

func _process(delta: float) -> void:
 elapsed+=delta
 if title_active:
  if held_slot>=0:
   hold_time+=delta
   if hold_time>=HOLD_SECONDS:
    chosen=held_slot
    previous_list=page
    _display(Page.DELETE,0)
  motion.time=elapsed
  menu_layer.queue_redraw()
  _advance_title(delta)
  return
 elif current==frames.size()-1:
  set_process(false)
  var fade:=create_tween().set_trans(Tween.TRANS_SINE)
  fade.tween_interval(0.9)
  fade.tween_property(curtain,"modulate:a",1.0,0.26)
  await fade.finished
  _show_title()
  return
 var frame: float = _intro_frame()
 var index: int = mini(floori(frame),frames.size()-1)
 if index>=LEMON_FRAME:
  if lemon==null:
   _show_frame(LEMON_FRAME)
   if lemon==null: return
  queue_redraw()
  if index<LETTERS_FRAME: return
 if index!=current:
  _show_frame(index)

func _intro_frame() -> float:
 var frame: float = elapsed*fps*INTRO_SPEED
 if frame<=LEMON_FRAME: return frame
 return LEMON_FRAME+(frame-LEMON_FRAME)*LOGO_SPEED/INTRO_SPEED

func _draw() -> void:
 if title_active or lemon==null: return
 var source: Vector2 = lemon.get_size()
 var fit: float = maxf(size.x/source.x,size.y/source.y)
 var frame: float = _intro_frame()
 var progress: float = smoothstep(LEMON_FRAME,LEMON_SETTLED_FRAME,frame)
 # La escala logarítmica suaviza la llegada al diámetro de la «o» (129 px).
 var scale_factor: float = pow(LOGO_SCALE*129.0/568.0,progress)
 var center: Vector2 = size*0.5+Vector2(-216.0,22.0)*fit*LOGO_SCALE*progress
 var extent: Vector2 = source*fit*scale_factor
 draw_rect(Rect2(Vector2.ZERO,size),Color.BLACK)
 draw_set_transform(center,0.0)
 draw_texture_rect(lemon,Rect2(-extent*0.5,extent),false)
 draw_set_transform(Vector2.ZERO,0.0)
 if current>=LETTERS_FRAME:
  var logo_size: Vector2 = source*fit*LOGO_SCALE
  var logo: Rect2 = Rect2((size-logo_size)*0.5,logo_size)
  var alpha: float = smoothstep(LETTERS_FRAME,NAME_REVEALED_FRAME,frame)
  # Separar las letras por los espacios a ambos lados de la rodaja original.
  var tint: Color = Color(1.0,1.0,1.0,alpha)
  for region: Rect2 in LETTER_REGIONS:
   var dest: Rect2 = Rect2(logo.position+region.position*fit*LOGO_SCALE,region.size*fit*LOGO_SCALE)
   draw_texture_rect_region(screen,dest,region,tint)

func _show_frame(index: int) -> void:
 if image.load_jpg_from_buffer(frames[index])!=OK:
  set_process(false)
  if title_active: _finish.call_deferred()
  else: _show_title.call_deferred()
  return
 if not title_active and index==LEMON_FRAME:
  texture=null
  texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
  image.generate_mipmaps()
  lemon=ImageTexture.create_from_image(image)
  screen=null
 elif not title_active and index>=LETTERS_FRAME:
  image.generate_mipmaps()
  if screen==null:
   screen=ImageTexture.create_from_image(image)
  else:
   screen.update(image)
 elif screen==null:
  screen=ImageTexture.create_from_image(image)
  texture=screen
 else:
  screen.update(image)
 current=index

func _queue_title_frame()->void:
 var ahead:int=(current+2)%frames.size()
 decode_job=WorkerThreadPool.add_task(image.load_jpg_from_buffer.bind(frames[ahead]))

func _exit_tree()->void:
 if ResourceLoader.load_threaded_get_status(GAME_SCENE)!=ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
  ResourceLoader.load_threaded_get(GAME_SCENE)
 if ResourceLoader.load_threaded_get_status(TITLE)!=ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
  ResourceLoader.load_threaded_get(TITLE)
 if decode_job>=0:
  WorkerThreadPool.wait_for_task_completion(decode_job)
  decode_job=-1

func _set_title_motion()->void:
 var shader:=material as ShaderMaterial
 shader.set_shader_parameter(&"motion_atlas",TITLE_MOTION)
 shader.set_shader_parameter(&"motion_tile",Vector2(current%20,floorf(current/20.0)))

func _prime_title()->void:
 (material as ShaderMaterial).set_shader_parameter(&"title_logo",preload("res://Videos/TitleLogo.res"))
 _set_title_motion()
 if next_screen!=null or current<0: return
 if image.load_jpg_from_buffer(frames[(current+1)%frames.size()])!=OK: return
 next_screen=ImageTexture.create_from_image(image)
 (material as ShaderMaterial).set_shader_parameter(&"current_frame",screen)
 (material as ShaderMaterial).set_shader_parameter(&"next_frame",next_screen)
 _queue_title_frame()

func _advance_title(delta:float)->void:
 if next_screen==null: return
 var shader:=material as ShaderMaterial
 frame_mix+=minf(delta*fps*TITLE_SPEED,1.0)
 if frame_mix>=1.0:
  if WorkerThreadPool.is_task_completed(decode_job):
   WorkerThreadPool.wait_for_task_completion(decode_job)
   # Reutilizar la textura anterior solo cuando deja de ser visible.
   var previous:ImageTexture=screen
   screen=next_screen
   next_screen=previous
   next_screen.update(image)
   shader.set_shader_parameter(&"current_frame",screen)
   shader.set_shader_parameter(&"next_frame",next_screen)
   current=(current+1)%frames.size()
   _set_title_motion()
   frame_mix-=1.0
   _queue_title_frame()
  else:
   frame_mix=1.0
 shader.set_shader_parameter(&"frame_mix",frame_mix)

func _show_title() -> void:
 if "--verify" in OS.get_cmdline_user_args():
  _finish()
  return
 if skip_menu:
  if _start_first_slot():
   _finish()
   return
  ResourceLoader.load_threaded_request(TITLE)
 var clip:Resource=ResourceLoader.load_threaded_get(TITLE)
 if not clip:
  _finish()
  return
 frames.assign(clip.get_meta("frames",[]))
 fps=clip.get_meta("fps",0)
 if frames.is_empty() or fps<=0:
  _finish()
  return
 screen=null
 lemon=null
 elapsed=0.0
 title_active=true
 var title_material:=ShaderMaterial.new()
 title_material.shader=preload("res://scripts/title.gdshader")
 material=title_material
 texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 curtain.modulate.a=1.0
 create_tween().set_trans(Tween.TRANS_SINE).tween_property(curtain,"modulate:a",0.0,0.65)
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 set_process(true)
 _show_frame(0)
 _prime_title()
 _display(Page.PROMPT,0)

func _lemon_hot_reload()->void:
 preload("res://scripts/menu_item.gd").configure_text(get_window())
 _clear_portraits()
 _prepare_menu()
 if title_active:
  _prime_title()
  _display(page,selection)
  if page in [Page.CONFIRM,Page.DELETE]: _prepare_portraits()

func _bind_button(action:StringName,button:JoyButton)->void:
 if InputMap.has_action(action): return
 InputMap.add_action(action)
 var event:=InputEventJoypadButton.new()
 event.button_index=button
 InputMap.action_add_event(action,event)

func _prepare_menu()->void:
 _bind_button(&"title_accept",JOY_BUTTON_A)
 _bind_button(&"title_cancel",JOY_BUTTON_B)
 if not InputMap.has_action(DELETE_ACTION):
  _bind_button(DELETE_ACTION,JOY_BUTTON_X)
  var key:=InputEventKey.new()
  key.keycode=KEY_X
  InputMap.action_add_event(DELETE_ACTION,key)
 if portrait_circle.is_empty():
  for i:int in 64:
   var ray:=Vector2.from_angle(TAU*i/64.0)
   portrait_circle.append(ray*41.0)
   portrait_uv.append(Vector2.ONE*0.5+ray*0.49)
 var old_prompt:Label=get_node_or_null("StartPrompt") as Label
 if old_prompt: old_prompt.hide()
 if not is_instance_valid(menu_layer):
  menu_layer=Control.new()
  menu_layer.name="TitleMenu"
  menu_layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
  add_child(menu_layer)
  menu_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
  menu_layer.draw.connect(_draw_menu)
 menu_layer.material=null
 serif.base_font=preload("res://fonts/CrimsonPro.ttf")
 serif.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("wght"):520}

func _animate_selection()->void:
 motion.time=elapsed
 menu_layer.queue_redraw()

func _scan_slots()->void:
 slots.clear()
 latest=-1
 for i:int in SaveSlot.PATHS.size():
  var cfg:=ConfigFile.new()
  var path:String=SaveSlot.source(i)
  if not SaveSlot.read(cfg,i):
   var occupied:bool=FileAccess.file_exists(path)
   slots.append({"label":tr("Partida ilegible") if occupied else tr("Ranura libre"),"valid":false,"occupied":occupied})
   continue
  var profile:Variant=cfg.get_value(SaveSlot.SECTION,"profile",{})
  var label:String=str(profile.get("label","")) if profile is Dictionary else ""
  if label.is_empty(): label=tr("Noche") if cfg.get_value(SaveSlot.SECTION,"female",true) else tr("Errante")
  var resume:Variant=cfg.get_value(SaveSlot.SECTION,"resume",{})
  var realm:Variant=cfg.get_value(SaveSlot.SECTION,"realm",{})
  var region:int=int(str(realm.get("home","0/0")).get_slice("/",0)) if realm is Dictionary else 0
  if resume is Dictionary and resume.get("region") is int: region=resume.region
  var zone:String=tr(Territories.zone(clampi(region,0,Territories.LAST))[0])
  var stamp:float=cfg.get_value(SaveSlot.SECTION,"saved_at",FileAccess.get_modified_time(path))
  var date:Dictionary=Time.get_datetime_dict_from_unix_time(int(stamp)+int(Time.get_time_zone_from_system().bias)*60)
  var when:String="%02d/%02d/%04d   %02d:%02d"%[date.day,date.month,date.year,date.hour,date.minute]
  var look:Array=profile.look.duplicate() if profile is Dictionary and profile.get("look") is Array else []
  slots.append({"label":label,"zone":zone,"date":when,"stamp":stamp,"valid":true,"occupied":true,"look":look})
  if profile is Dictionary and profile.get("mfu_base") is Array and look.size()>5:
   slots.back()["mfu_base"]=profile.mfu_base
  if profile is Dictionary and profile.has("mfu_hair"):
   slots.back()["mfu_hair"]=int(profile.mfu_hair)
  if latest<0 or stamp>slots[latest].stamp: latest=i
 available=latest>=0

func _game_scene()->PackedScene:
 if not prepared_game:
  prepared_game=ResourceLoader.load_threaded_get(GAME_SCENE) as PackedScene
 return prepared_game

func _clear_portraits()->void:
 for slot:Dictionary in slots: slot.erase("portrait")
 for view:Variant in portraits.values():
  if view is SubViewport: view.queue_free()
 portraits.clear()

func _save_figure(stage:GDScript,game:GDScript,look:Array)->SubViewport:
 var view:=SubViewport.new()
 view.name="SaveFigure%d"%portraits.size()
 view.size=Vector2i(256,256)
 view.transparent_bg=true
 view.disable_3d=true
 view.gui_disable_input=true
 view.render_target_update_mode=SubViewport.UPDATE_ONCE
 add_child(view)
 if look[0]==1:
  var figure:Sprite2D=stage.CreatorPortrait.new()
  view.add_child(figure)
  stage.apply_front_details(look,figure,{})
  figure.present(look,true,game.VALUES)
  # Misma escala y centro de ojos que el retrato de la barra de vida.
  var unit:float=.11*view.size.x/80.
  figure.scale=Vector2.ONE*unit*Vector2(2222,3333)/figure.texture.get_size()
  figure.position=Vector2(view.size)*.5-Vector2(415,456)*unit
 else:
  var figure:=Sprite2D.new()
  figure.name="Cayn"
  figure.texture=stage.CAYN_ICON
  figure.region_enabled=true
  figure.region_rect=Rect2(854,72,540,540)
  figure.position=Vector2(128,128)
  figure.scale=Vector2(view.size)/figure.region_rect.size
  view.add_child(figure)
 return view

func _prepare_portraits()->void:
 if not available: return
 while not prepared_game and ResourceLoader.load_threaded_get_status(GAME_SCENE)==ResourceLoader.THREAD_LOAD_IN_PROGRESS:
  await get_tree().process_frame
  if leaving or page not in [Page.LOAD,Page.REPLACE,Page.DELETE,Page.CONFIRM]: return
 if not _game_scene(): return
 var stage:GDScript=load("res://scripts/stage.gd")
 var game:GDScript=load("res://scripts/game.gd")
 for slot:Dictionary in slots:
  if not slot.valid: continue
  var look:Array=slot.look
  if look.size()<12:
   look=game.BASE_LOOK.duplicate()
   look[0]=1
   look=game.design_look(2,look)
  else:
   look=game.upgrade(look)
  slot.look=look
  game.prepare_female(slot)
  var hair:int=int(slot.mfu_hair) if game.beta_model(slot) else -1
  var key:String=str([look,hair])
  if not portraits.has(key):
   if hair>=0:
    portraits[key]=ImageTexture.create_from_image(stage.mfu_portrait(hair,look[5],look))
   else:
    portraits[key]=_save_figure(stage,game,look)
  slot.portrait=portraits[key] if hair>=0 else portraits[key].get_texture()
 menu_layer.queue_redraw()

func _display(next:Page,index:int)->void:
 _cancel_hold()
 released_progress=0.0
 opening_menu=page==Page.PROMPT and next==Page.MAIN
 if opening_menu:
  outgoing_prompt_alpha=menu_layer.modulate.a*_reveal()*_prompt_alpha(motion.time-page_entered)
 page=next
 page_entered=elapsed
 selection=index
 notice=""
 match page:
  Page.PROMPT:
   rows=[tr("Pulsa cualquier botón para iniciar")]
  Page.MAIN:
   _scan_slots()
   rows=[tr("Continuar partida"),tr("Cargar partida"),tr("Nueva partida"),tr("Ajustes")]
   if not available and selection==0: selection=2
  Page.SETTINGS:
   selection=0
   rows=[Settings.sound_label()]
  Page.DELETE:
   confirm_after=Time.get_ticks_msec()+400
   notice=tr("¿Borrar la partida %02d?")%(chosen+1)
   selection=0
   rows=[tr("Borrar partida")]
  Page.CONFIRM:
   confirm_after=Time.get_ticks_msec()+400
   notice=tr("¿Reemplazar la partida %02d?")%(chosen+1)
   selection=0
   rows=[tr("Reemplazar partida")]
  Page.LOAD,Page.REPLACE:
   _prepare_portraits()
   notice=tr("Cargar partida") if page==Page.LOAD else tr("Reemplazar partida")
   rows=[]
   for slot:Dictionary in slots: rows.append(slot.label)
   if selection>=slots.size():
    for i:int in slots.size():
     if slots[i].occupied:
      selection=i
      break
 motion.reset()
 _animate_selection()
 if transition: transition.kill()
 var target:float=0.0 if page==Page.PROMPT else 1.0
 transition=create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
 transition.tween_method(_set_picker_amount,picker_amount,1.0 if page in [Page.LOAD,Page.REPLACE,Page.DELETE,Page.CONFIRM] else 0.0,0.32)
 if opening_menu:
  menu_layer.modulate.a=1.0
  transition.tween_method(_set_menu_amount,menu_amount,target,0.62).set_trans(Tween.TRANS_CUBIC)
 else:
  transition.tween_method(_set_menu_amount,menu_amount,target,0.52).set_ease(Tween.EASE_IN_OUT)
  transition.tween_property(menu_layer,"modulate:a",1.0,0.24).from(0.0)

func _set_picker_amount(value:float)->void:
 picker_amount=value
 (material as ShaderMaterial).set_shader_parameter(&"picker",value)

func _set_menu_amount(value:float)->void:
 menu_amount=value
 (material as ShaderMaterial).set_shader_parameter(&"menu",value)

func _prompt_rect()->Rect2:
 return Rect2((size.x-800)*0.5,size.y-159,800,80)

func _row(i:int)->Rect2:
 if page in [Page.LOAD,Page.REPLACE]:
  return Rect2((size.x-1010)*0.5,size.y-436+i*110,1010,104)
 if page==Page.PROMPT: return _prompt_rect()
 if page==Page.MAIN:
  return Rect2((size.x-360)*0.5,size.y-344+i*70,360,64)
 var y:float=size.y-(174 if page in [Page.DELETE,Page.CONFIRM] else 210)
 return Rect2((size.x-376)*0.5,y,376,88)

const HINT_BOTTOM:float=74.0

func _back_rect()->Rect2:
 return Rect2(58,size.y-HINT_BOTTOM,178 if page in [Page.CONFIRM,Page.DELETE] else 142,56)

func _delete_rect()->Rect2:
 return Rect2(size-Vector2(350,HINT_BOTTOM),Vector2(292,56))

func _cancel_hold()->void:
 if held_slot<0: return
 released_progress=clampf(hold_time/HOLD_SECONDS,0.0,1.0)
 released_at=elapsed
 held_slot=-1
 hold_time=0.0
 hold_input=null
 menu_layer.queue_redraw()

func _notification(what:int)->void:
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT or what==NOTIFICATION_WM_WINDOW_FOCUS_OUT:
  _cancel_hold()

func _hint_key(action:StringName)->String:
 for binding:InputEvent in InputMap.action_get_events(action):
  if hint_device<0 and binding is InputEventKey:
   return binding.as_text_keycode() if binding.keycode!=KEY_NONE else binding.as_text_physical_keycode()
  if hint_device>=0 and binding is InputEventJoypadButton:
   var device_name:String=Input.get_joy_name(hint_device).to_lower()
   var sony:bool=Input.get_joy_info(hint_device).get("vendor_id",0)==0x054c or "playstation" in device_name or "dualshock" in device_name or "dualsense" in device_name
   match binding.button_index:
    JOY_BUTTON_X: return "□" if sony else tr("X")
    JOY_BUTTON_Y: return "△" if sony else tr("Y")
    JOY_BUTTON_A: return "×" if sony else tr("A")
    JOY_BUTTON_B: return "○" if sony else tr("B")
   return binding.as_text()
 return ""

func _back_label()->String:
 return tr("Cancelar") if page in [Page.CONFIRM,Page.DELETE] else tr("Volver")

func _back_key()->String:
 return _hint_key(&"title_cancel") if hint_device>=0 else ""

func _go_back()->void:
 get_viewport().set_input_as_handled()
 if page==Page.MAIN:
  return
 # Conservar la tecla de la pantalla saliente sin retrasar la navegación.
 if is_instance_valid(back_press): back_press.queue_free()
 var hint:=Control.new()
 back_press=hint
 hint.mouse_filter=Control.MOUSE_FILTER_IGNORE
 hint.position=_back_rect().position
 hint.size=_back_rect().size
 hint.pivot_offset=Vector2(26,28)
 var label:String=_back_label()
 var pad:String=_back_key()
 hint.draw.connect(func()->void:
  item_style.draw_back_hint(hint,serif,Rect2(Vector2.ZERO,hint.size),label,pad)
 )
 add_child(hint)
 var pulse:=hint.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
 pulse.tween_property(hint,"scale",Vector2.ONE*0.86,0.065)
 pulse.parallel().tween_property(hint,"modulate",Color(1.4,1.22,0.86),0.065)
 pulse.tween_property(hint,"scale",Vector2.ONE,0.14)
 var stays:bool=page in [Page.CONFIRM,Page.DELETE]
 pulse.parallel().tween_property(hint,"modulate",Color.WHITE if stays else Color(1,1,1,0),0.14)
 pulse.tween_callback(hint.queue_free)
 match page:
  Page.CONFIRM: _display(Page.REPLACE,chosen)
  Page.DELETE: _display(previous_list,chosen)
  Page.LOAD: _display(Page.MAIN,1)
  Page.SETTINGS: _display(Page.MAIN,3)
  Page.REPLACE: _display(Page.MAIN,2)

func _delete_progress()->float:
 if held_slot>=0: return clampf(hold_time/HOLD_SECONDS,0.0,1.0)
 return released_progress*(1.0-smoothstep(0.0,0.26,elapsed-released_at))

func _draw_delete_hint()->void:
 var r:Rect2=_delete_rect()
 var c:=r.position+Vector2(26,28)
 var progress:float=_delete_progress()
 var ink:=Color("b5b5b7").lerp(item_style.GOLD,progress)
 if hint_device<0:
  item_style.draw_keycap(menu_layer,c,28.0)
  ink=item_style.WHITE.lerp(item_style.GOLD,progress)
  if progress>0.0:
   const CORNERS:=[Vector2(0,-14),Vector2(14,-14),Vector2(14,14),Vector2(-14,14),Vector2(-14,-14),Vector2(0,-14)]
   var left:float=112.0*progress
   for i:int in range(5):
    var start:Vector2=c+CORNERS[i]
    var end:Vector2=c+CORNERS[i+1]
    menu_layer.draw_line(start,start.move_toward(end,left),item_style.GOLD,2,true)
    left-=start.distance_to(end)
    if left<=0.0: break
 else:
  menu_layer.draw_circle(c,17,Color("090709a0"),true,-1,true)
  menu_layer.draw_arc(c,17,0,TAU,48,Color("857b68"),1,true)
  if progress>0.0:
   menu_layer.draw_arc(c,17,-PI*0.5,TAU*progress-PI*0.5,48,item_style.GOLD,2,true)
 menu_layer.draw_string(ThemeDB.fallback_font,c+Vector2(-16,6),_hint_key(DELETE_ACTION),HORIZONTAL_ALIGNMENT_CENTER,32,16,ink)
 menu_layer.draw_string(serif,r.position+Vector2(55,35),tr("Mantener para borrar · %02d")%(selection+1),HORIZONTAL_ALIGNMENT_LEFT,237,18,ink)

func _delete_input(event:InputEvent)->bool:
 if held_slot>=0:
  if hold_input is InputEventScreenTouch:
   if event is InputEventScreenTouch and event.index==hold_input.index and not event.pressed:
    _cancel_hold()
    return true
   if event is InputEventScreenDrag and event.index==hold_input.index:
    if not _delete_rect().has_point(event.position): _cancel_hold()
    return true
  elif hold_input is InputEventMouseButton:
   if event is InputEventMouseMotion:
    if not _delete_rect().has_point(event.position): _cancel_hold()
    return true
   if event is InputEventMouseButton and not event.pressed:
    _cancel_hold()
    return true
  elif event.is_action_released(DELETE_ACTION):
   _cancel_hold()
   return true
  if event is InputEventMouseMotion or event.is_action(DELETE_ACTION): return true
  if event.is_pressed(): _cancel_hold()
 if selection>=slots.size() or not slots[selection].occupied: return false
 var pointer:bool=event is InputEventMouseButton or event is InputEventScreenTouch
 if event.is_action_pressed(DELETE_ACTION) or (pointer and event.pressed and _delete_rect().has_point(event.position)):
  released_progress=0.0
  held_slot=selection
  hold_input=event
  hold_time=0.0
  return true
 return false

func _reveal(delay:float=0.0)->float:
 return smoothstep(0.0,0.36,motion.time-page_entered-delay)

func _draw_heading(label:String,y:float)->void:
 var reveal:float=_reveal()
 var at:=Vector2(0,y+12.0*(1.0-reveal))
 menu_layer.draw_string(NUMERALS,at,label.to_upper(),HORIZONTAL_ALIGNMENT_CENTER,size.x,27,Color(item_style.GOLD,reveal))

func _draw_slot(i:int,r:Rect2,active:bool)->void:
 var reveal:float=_reveal(0.055*i)
 var amount:float=motion.weight(i,active)
 var slot:Dictionary=slots[i]
 var silver:=Color(item_style.SILVER,reveal)
 var ink:=Color(item_style.SILVER.lerp(item_style.WHITE,amount),reveal)
 var accent:=Color(Color("938470").lerp(item_style.GOLD,amount),reveal)
 var origin:=r.position+Vector2(7.0*amount,18.0*(1.0-reveal))
 menu_layer.draw_texture_rect(item_style.stroke,Rect2(r.position.x,r.end.y-1,r.size.x,1),false,Color(item_style.GOLD,reveal*0.17))
 menu_layer.draw_string(NUMERALS,origin+Vector2(20,62),"%02d"%(i+1),HORIZONTAL_ALIGNMENT_CENTER,64,25,accent)
 _draw_medallion(slot,r.position+Vector2(146,52),1.0,active)
 if slot.valid:
  menu_layer.draw_string(serif,origin+Vector2(221,47),slot.label,HORIZONTAL_ALIGNMENT_LEFT,490,28,ink)
  menu_layer.draw_string(serif,origin+Vector2(221,76),slot.zone,HORIZONTAL_ALIGNMENT_LEFT,490,20,silver)
  menu_layer.draw_string(serif,origin+Vector2(739,43),tr("Último guardado"),HORIZONTAL_ALIGNMENT_RIGHT,225,19,accent)
  menu_layer.draw_string(serif,origin+Vector2(739,72),slot.date,HORIZONTAL_ALIGNMENT_RIGHT,225,22,ink)
 else:
  menu_layer.draw_string(serif,origin+Vector2(221,60),slot.label,HORIZONTAL_ALIGNMENT_LEFT,490,23,Color("999599").lerp(ink,amount)*Color(1,1,1,reveal))

func _draw_medallion(slot:Dictionary,at:Vector2,factor:float,selected:bool)->void:
 menu_layer.draw_set_transform(at,0.0,Vector2.ONE*factor)
 menu_layer.draw_circle(Vector2.ZERO,41.5,Color("120d0f"),true,-1,true)
 if slot.has("portrait"):
  menu_layer.draw_colored_polygon(portrait_circle,Color.WHITE,portrait_uv,slot.portrait)
 else:
  menu_layer.draw_texture_rect(SOUL_FLAME,Rect2(-10,-15,20,30),false,Color("93847090"))
 # Mismo oro que STAMINA_GOLD. El aro permanece fijo al mover la selección.
 var rim:=item_style.STAMINA_GOLD if selected and slot.occupied else Color("52483e")
 menu_layer.draw_arc(Vector2.ZERO,41.5,0,TAU,128,rim,1.5,true)
 menu_layer.draw_set_transform(Vector2.ZERO)

func _draw_confirmation()->void:
 var slot:Dictionary=slots[chosen]
 var reveal:float=_reveal(0.07)
 var gold:=Color(item_style.GOLD,reveal)
 var white:=Color(item_style.WHITE,reveal)
 var silver:=Color(item_style.SILVER,reveal)
 var center:=Vector2(size.x*0.5,_row(0).position.y-158+14.0*(1.0-reveal))
 _draw_heading(notice,size.y-457)
 item_style.draw_warmth(menu_layer,center,Vector2(1080,180),0.11*reveal)
 _draw_medallion(slot,Vector2(size.x*0.5-340,_row(0).position.y-158),1.46,true)
 menu_layer.draw_string(serif,center+Vector2(-242,-4 if slot.valid else 10),slot.label,HORIZONTAL_ALIGNMENT_LEFT,355,30,white)
 if slot.valid:
  menu_layer.draw_string(serif,center+Vector2(-242,30),slot.zone,HORIZONTAL_ALIGNMENT_LEFT,355,21,silver)
  menu_layer.draw_string(serif,center+Vector2(120,-9),tr("Último guardado"),HORIZONTAL_ALIGNMENT_RIGHT,288,19,gold)
  menu_layer.draw_string(serif,center+Vector2(120,28),slot.date,HORIZONTAL_ALIGNMENT_RIGHT,288,23,white)
 var detail:String=tr("La partida dejará de aparecer en la lista.") if page==Page.DELETE else tr("Se guardará una copia antes de reemplazarla.")
 menu_layer.draw_string(serif,Vector2(0,center.y+123),detail,HORIZONTAL_ALIGNMENT_CENTER,size.x,20,silver)

func _draw_menu()->void:
 if not title_active: return
 if page not in [Page.PROMPT,Page.MAIN] and not is_instance_valid(back_press):
  item_style.draw_back_hint(menu_layer,serif,_back_rect(),_back_label(),_back_key())
 if page in [Page.LOAD,Page.REPLACE]:
  _draw_heading(notice,_row(0).position.y-22)
  if selection<slots.size():
   var focus:Rect2=motion.slide(&"slot_focus",_row(selection),0.18)
   var power:float=_reveal()*(0.16+0.025*sin(elapsed*2.4))
   item_style.draw_warmth(menu_layer,focus.get_center(),Vector2(1250,136),power)
   var edge:=Rect2(focus.position.x,focus.end.y-1,focus.size.x,1)
   menu_layer.draw_texture_rect(item_style.stroke,edge,false,Color(item_style.GOLD,0.72*_reveal()))
   if slots[selection].occupied: _draw_delete_hint()
  for i:int in slots.size():
   _draw_slot(i,_row(i),i==selection)
  return
 if page in [Page.DELETE,Page.CONFIRM]:
  _draw_confirmation()
 else:
  if page==Page.SETTINGS:
   _draw_heading(tr("Ajustes"),_row(0).position.y-82)
  if notice!="":
   menu_layer.draw_string(serif,Vector2(0,_row(0).position.y-14),notice,HORIZONTAL_ALIGNMENT_CENTER,size.x,24,item_style.GOLD)
 _draw_title_choices()

func _choice_reveal(index:int)->float:
 var delay:float=0.14 if page in [Page.DELETE,Page.CONFIRM,Page.SETTINGS] else 0.0
 if opening_menu:
  # La punta del emblema debe despejar la primera fila antes de mostrarla.
  if menu_amount<0.58: return 0.0
  delay=0.16
 return _reveal(delay+index*ROW_STAGGER)

func _choice_lift(reveal:float)->Vector2:
 return Vector2.DOWN*(26.0 if opening_menu else 18.0)*pow(1.0-reveal,2)

func _prompt_alpha(age:float)->float:
 var phase:float=fposmod(maxf(age,0.0),4.2)
 return smoothstep(0.0,1.5,phase)-smoothstep(2.7,4.2,phase)

func _draw_title_choices()->void:
 var pt:int=MAIN_PT if page==Page.MAIN else item_style.TITLE_PT
 var prompt:bool=page==Page.PROMPT
 var age:float=motion.time-page_entered
 if opening_menu and age<0.16:
  var fade:float=smoothstep(0.0,0.16,age)
  var rect:Rect2=_prompt_rect()
  var color:=Color(Color.WHITE,outgoing_prompt_alpha*(1.0-fade))
  item_style.draw_title_text(menu_layer,serif,rect.get_center(),tr("Pulsa cualquier botón para iniciar"),rect.size.x,color,0.0,1.0,item_style.TITLE_PT,true)
 if not prompt:
  var target:Rect2=_row(selection)
  var width:float=minf(target.size.x-70.0,serif.get_string_size(rows[selection],HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x)
  target=Rect2(target.get_center()-Vector2(width*0.5,0),Vector2(width,0))
  var focus:Rect2=motion.slide(&"title_focus",target,0.18)
  var strength:float=_choice_reveal(selection)
  var anchor:=focus.get_center()+_choice_lift(strength)
  item_style.draw_selection(menu_layer,anchor,anchor.y,420.0,focus.size.x,pt,smoothstep(0.25,1.0,strength))
 for i:int in rows.size():
  var row:Rect2=_row(i)
  var amount:float=0.0 if prompt else motion.weight(i,i==selection)
  var reveal:float=_choice_reveal(i)
  var ink:Color=item_style.SILVER.lerp(item_style.GOLD if page==Page.DELETE else item_style.WHITE,amount)
  if prompt: ink=Color(Color.WHITE,_prompt_alpha(age))
  elif page==Page.MAIN and i==0 and not available: ink=Color("827b80")
  elif page==Page.SETTINGS: reveal*=0.45+0.55*motion.reveal(&"sound",rows[i])
  ink.a*=reveal
  var center:Vector2=row.get_center() if prompt else row.get_center()+_choice_lift(reveal)
  item_style.draw_title_text(menu_layer,serif,center,rows[i],row.size.x,ink,amount,reveal,pt,prompt)

func _unhandled_input(event:InputEvent) -> void:
 if not title_active or leaving or event.is_echo(): return
 if event is InputEventScreenTouch: last_touch=Time.get_ticks_msec()
 if event is InputEventMouseButton and (event.button_index!=MOUSE_BUTTON_LEFT or Time.get_ticks_msec()-last_touch<400): return
 if event is InputEventJoypadButton or event is InputEventKey or event is InputEventMouseButton or event is InputEventScreenTouch:
  var device:int=event.device if event is InputEventJoypadButton else -1
  if device!=hint_device:
   hint_device=device
   menu_layer.queue_redraw()
 if page in [Page.LOAD,Page.REPLACE] and _delete_input(event):
  get_viewport().set_input_as_handled()
  return
 var hover:bool=event is InputEventMouseMotion
 if not hover and not event.is_pressed(): return
 if page==Page.PROMPT:
  if event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton or event is InputEventScreenTouch:
   get_viewport().set_input_as_handled()
   _display(Page.MAIN,0)
  return
 var first:int=1 if page==Page.MAIN and not available else 0
 if hover or event is InputEventMouseButton or event is InputEventScreenTouch:
  if not hover and page in [Page.LOAD,Page.REPLACE,Page.CONFIRM,Page.DELETE,Page.SETTINGS] and _back_rect().has_point(event.position):
   _go_back()
   return
  for i:int in range(first,rows.size()):
   if page==Page.LOAD and i<slots.size() and not slots[i].occupied: continue
   if _row(i).has_point(event.position):
    if selection!=i:
     selection=i
     _animate_selection()
    if not hover:
     get_viewport().set_input_as_handled()
     _activate()
    return
 elif event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"title_cancel"):
  _go_back()
 elif event.is_action_pressed(&"ui_down") or event.is_action_pressed(&"ui_up") or (
  page not in [Page.LOAD,Page.REPLACE] and (event.is_action_pressed(&"ui_right") or event.is_action_pressed(&"ui_left"))):
  get_viewport().set_input_as_handled()
  if page==Page.LOAD and selection>=slots.size(): return
  var step:int=1 if event.is_action_pressed(&"ui_down") or event.is_action_pressed(&"ui_right") else -1
  selection=first+posmod(selection-first+step,rows.size()-first)
  while page==Page.LOAD and selection<slots.size() and not slots[selection].occupied:
   selection=posmod(selection+step,rows.size())
  _animate_selection()
 elif event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"title_accept"):
  get_viewport().set_input_as_handled()
  _activate()

func _activate()->void:
 match page:
  Page.MAIN:
   if selection==3:
    _display(Page.SETTINGS,0)
    return
   _scan_slots()
   if selection==1:
    _display(Page.LOAD,latest if latest>=0 else slots.size())
    return
   if selection==2:
    chosen=SaveSlot.free_index()
    if chosen<0:
     _display(Page.REPLACE,0)
     return
   else:
    if latest<0:
     _display(Page.MAIN,2)
     return
    chosen=latest
  Page.LOAD,Page.REPLACE:
   if selection>=slots.size(): return
   chosen=selection
   if page==Page.REPLACE:
    _display(Page.CONFIRM,0)
    return
   if not slots[chosen].valid: return
  Page.DELETE:
   if Time.get_ticks_msec()<confirm_after: return
   if SaveSlot.archive(chosen)!=OK:
    notice=tr("No se pudo borrar la partida.")
    menu_layer.queue_redraw()
    return
   _clear_portraits()
   if previous_list==Page.REPLACE:
    _display(Page.MAIN,2)
   else:
    _scan_slots()
    _display(Page.LOAD,latest if latest>=0 else slots.size())
   return
  Page.SETTINGS:
   var result:Error=Settings.toggle_sound()
   rows[0]=Settings.sound_label()
   notice=tr("No se pudieron guardar los ajustes.") if result!=OK else ""
   menu_layer.queue_redraw()
   return
  Page.CONFIRM:
   if Time.get_ticks_msec()<confirm_after: return
   if SaveSlot.backup(chosen)!=OK:
    notice=tr("No se pudo guardar una copia. La partida sigue intacta.")
    menu_layer.queue_redraw()
    return
 var starting_new:bool=page==Page.CONFIRM or (page==Page.MAIN and selection==2)
 if not starting_new and not SaveSlot.read(ConfigFile.new(),chosen):
  _display(Page.MAIN,0)
  notice=tr("No se pudo cargar la partida.")
  return
 get_tree().set_meta(&"save_index",chosen)
 if starting_new: get_tree().set_meta(&"new_game",true)
 leaving=true
 var paper:=ShaderMaterial.new()
 paper.shader=preload("res://scripts/title_burn.gdshader")
 menu_layer.material=paper
 _start_sparks()
 var fade:=create_tween()
 fade.tween_method(_set_burn,0.0,1.0,1.45)
 fade.parallel().tween_property(curtain,"modulate:a",1.0,0.34).set_delay(1.31).set_trans(Tween.TRANS_SINE)
 fade.tween_callback(_finish)

func _start_sparks()->void:
 sparks=ShaderMaterial.new()
 sparks.shader=preload("res://scripts/title_sparks.gdshader")
 sparks.set_shader_parameter(&"title_frame",screen)
 var batch:=MultiMesh.new()
 batch.transform_format=MultiMesh.TRANSFORM_2D
 batch.mesh=QuadMesh.new()
 batch.instance_count=1360
 batch.custom_aabb=AABB(Vector3.ZERO,Vector3(size.x,size.y,1.0))
 for i:int in batch.instance_count:
  batch.set_instance_transform_2d(i,Transform2D.IDENTITY)
 var embers:=MultiMeshInstance2D.new()
 embers.name="TitleSparks"
 embers.multimesh=batch
 embers.material=sparks
 add_child(embers)

func _set_burn(value:float)->void:
 sparks.set_shader_parameter(&"extent",size)
 sparks.set_shader_parameter(&"picker",picker_amount)
 sparks.set_shader_parameter(&"burn",value)
 (material as ShaderMaterial).set_shader_parameter(&"burn",value)
 (menu_layer.material as ShaderMaterial).set_shader_parameter(&"burn",value)

func _finish() -> void:
 set_process(false)
 if leaving:
  var overlay:=CanvasLayer.new()
  overlay.layer=100
  get_tree().root.add_child(overlay)
  curtain.reparent(overlay,false)
  var reveal:=overlay.create_tween().set_trans(Tween.TRANS_SINE)
  reveal.tween_interval(0.08)
  reveal.tween_property(curtain,"modulate:a",0.0,0.65)
  reveal.tween_callback(overlay.queue_free)
 var scene:PackedScene=_game_scene()
 if scene:
  get_tree().change_scene_to_packed(scene)
 else:
  get_tree().change_scene_to_file(GAME_SCENE)
