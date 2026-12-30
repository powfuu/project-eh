extends Node
signal bestiary_updated
signal camp_saved(result:Error)
signal combat_sound(cue:StringName,pitch:float)
const Duel=preload("res://scripts/duel.gd")
var duel:=Duel.new()
const Combo=preload("res://scripts/player_combo.gd")
var swing:Combo
var linked_phase:float=0.
var step_velocity:float=0.
var recoil_serial:int=-1
var impact_source:Dictionary={}
const Book = preload("res://scripts/content.gd")
const SaveSlot=preload("res://scripts/save_slot.gd")
const Settings=preload("res://scripts/menu_settings.gd")
var save_index:int=0
const DEFAULT_PRACTICE_ID:int=Tactics.THIEF
var practice_id:int=DEFAULT_PRACTICE_ID
const NAMES := ["Errante","La Enmascarada","Eva","Sélene","Nara","Cayn"]
const ENEMY := ["Ratero de la cripta","Homúnculo","Viuda del velo","Verdugo de hierro","Devorador de escarcha","Caballero del ocaso","Serafín caído","Rey de las cenizas",
 "Soldado del umbral", "Salteador de nichos", "Fosero de la peste",
 "Decapitador de leva", "Horno ambulante", "Novia de la resaca",
 "Jabalí del diezmo", "Zorra de las ofrendas", "Bastión del rubí",
 "Sol insepulto",
 "Centinela del juramento"]
const CREATURES:=[
 [ENEMY[0],"Roía los sellos de las tumbas hasta que aprendió a abrirlas con su daga."],
 ["Roedor del osario","Roía los huesos bajo las lápidas. Ahora espera, vientre en tierra, el sonido de unos pasos."],
 ["Vigía sin carne","La mortaja se deshace y la espada perdió la punta. Aún vigila el camino."],
 [ENEMY[1],"Le dieron un corazón de vidrio. Cada latido abre un poco más la grieta de su pecho."],
 ["Lobo del alba","Aprendió a seguir el repique de las campanas hasta las puertas de los refugios."],
 ["Murciélago de sangre","Anida en las bóvedas. Sus alas desgarradas apenas le sirven para impulsarse."],
 [ENEMY[2],"Bajo la capucha arde la última luz de quienes acudieron a escuchar su plegaria."],
 ["Hiladora de luto","Con la punta de su guadaña recoge los hilos que aún atan a los muertos."],
 ["Oráculo del fango","Las voces ahogadas del pantano hablan por sus muchas lenguas."],
 [ENEMY[3],"Cada muesca de su hacha recuerda una sentencia que nadie se atrevió a leer."],
 ["Toro del bronce","A golpes de maza abrió la puerta del laberinto. Desde entonces custodia sus ruinas."],
 ["Carnicero del pozo","Las cadenas se rompieron hace siglos. Aún arrastra el peso de sus eslabones."],
 [ENEMY[4],"Un hambre antigua late bajo su piel helada. Hasta el aliento de los vivos le da calor."],
 ["Coloso de sal","Creció en el lecho de un mar muerto. Sus puños guardan el frío de las profundidades."],
 ["Ciervo del hambre","En las noches sin luna cuelgan de sus astas las ofrendas que el bosque rechazó."],
 [ENEMY[5],"Juró guardar el paso hasta el alba. En su torre el sol lleva siglos poniéndose."],
 ["Cuervo de la lanza","Desciende cuando callan los ejércitos y reclama el hierro de los vencidos."],
 ["Custodio hueco","Una llama cautiva sostiene la armadura. El roce de la cadena delata su paso."],
 [ENEMY[6],"De sus alas quedan dos cicatrices. Todavía alza los hombros cuando escucha el coro."],
 ["Ángel del sudario","Se vendó los ojos para cruzar el umbral. Su lanza sigue buscando la luz perdida."],
 ["Pontífice de la muda","Cada piel que abandona conserva la memoria de una fe extinguida."],
 [ENEMY[7],"Su reino cabe en un puñado de polvo. Aun así exige que los vivos doblen la rodilla."],
 ["Draco de la caldera","La piedra se agrieta al ritmo de su pulso. Bajo las escamas duerme un volcán."],
 ["Soberano sin sepulcro","La corona flota sobre huesos sin nombre. Solo el filo carmesí recuerda al rey."],
 [ENEMY[8],"Su insignia ya no tiene escudo. Da la misma voz de alto en cada puerta que encuentra."],
 ["Porteador febril","Después de perder la campana siguió cargando el badajo. Al golpear el suelo aún lo oye sonar."],
 ["Lancero de ronda","La orden de relevo nunca llegó. Cuenta sus pasos con la punta de la lanza."],
 [ENEMY[9],"Afila su cuchillo con los dientes de sus víctimas. Se agacha antes de saltar."],
 ["Carcelero del hierro","Fundió las llaves para reforzar su maza. Detrás de su máscara aún se oyen los presos."],
 ["Acólito del rescoldo","Enciende una brasa por cada tumba sin nombre. Si te detienes, encenderá la tuya."],
 [ENEMY[10],"Cava hasta encontrar piedra. Las vendas le impiden ver qué tiene delante del pico."],
 ["Necrófago errante","Aprendió a caminar erguido imitando al último viajero que devoró."],
 ["Ballestero de guardia","La torre cayó hace siglos. Aún espera detrás de la primera línea, con la cuerda tensa."],
 [ENEMY[11],"Hace una muesca en su yelmo por cada cabeza. Hace tiempo que se quedó sin espacio."],
 ["Escribano de espinas","Registraba a los muertos por orden de la reina. Cuando se secó la tinta, afiló la pluma."],
 ["Vicario menguante","Su mitra pierde una esquirla cada luna nueva. Los fragmentos vuelven a él cuando alza el báculo."],
 [ENEMY[12],"Los herreros tapiaron la fragua desde fuera. A medianoche algo salió por la chimenea."],
 ["Corsario de la sima","Arrancó el ancla del pecio que lo arrastró al fondo. Ahora la usa para cobrar sus deudas."],
 ["Buzo del arrecife","El coral selló su escafandra. Golpea las losas para llamar a quienes quedaron bajo cubierta."],
 [ENEMY[13],"En la caracola guarda el último aliento de su amante. El agua le devuelve una voz distinta cada noche."],
 ["Señuelo abisal","La luz sobre su frente imita un farol de puerto. Solo los náufragos conocen el resto de su rostro."],
 ["Prior del musgo","Ató el cráneo del último ciervo a su capucha. Cada primavera brota una rama en su lanza."],
 [ENEMY[14],"Cobra en bronce el paso por el molino. Un golpe de su martillo basta para acuñar la moneda."],
 ["Avispa de ámbar","El enjambre entero duerme dentro de su coraza. La vibración del estoque lo despierta."],
 ["Tocón de la horca","Las raíces crecieron alrededor del patíbulo. Todavía aprietan el nudo cuando alguien se acerca."],
 [ENEMY[15],"Robó una máscara en la fiesta de los muertos. Quien reconoce su rostro recibe el primer corte."],
 ["Grulla de los votos","Corta con la hoz los cordones de los peregrinos. Ninguno ha conseguido desandar el camino."],
 ["Relojero de vísperas","La última campanada partió la esfera de su rostro. Cada golpe intenta hacer avanzar las agujas."],
 [ENEMY[16],"El cuerno abrió una brecha en la muralla. El caballero se quedó en ella para siempre."],
 ["Iria del cristal","Su corona crece con cada invierno que sobrevive la ciudad. Ya empieza a clavarse en el cielo."],
 ["Alcaide de la jaula","La llama violeta devoró primero al prisionero. Ahora lleva al carcelero de celda en celda."],
 [ENEMY[17],"Enterraron al pontífice de cara al amanecer. Al tercer día el sol salió de su tumba."],
 ["Ciempiés de la guerra","Cada placa roja perteneció a un soldado de su ejército. Al desenvainar se oyen cien pasos."],
 ["Draco del último faro","Guardó la luz entre los dientes hasta que volvió la flota. Solo regresaron los barcos vacíos."],
 [ENEMY[18],"Conserva el acero limpio y el puesto vacío. Nadie le ordenó romper filas."],
 ["Patriarca del alba","Entre sus colmillos guarda el hacha del último verdugo. Cuando se encienden sus ojos, la cripta responde bajo tus pies."]]
# Cada familia mantiene tres formas. El rango ya no es el índice de la familia.
const GRADE:=[0,1,2,3,4,5,6,7, 0,1,2,3,4,4,5,5,6,7,
 5]
const DUNGEON_COMMON:=[24,25,26,27,28,29,30,31,32,33]
const BOOK_COLUMNS:=6
const BOOK_PAGE:=BOOK_COLUMNS*3
var folio:int=0
var collected_creatures:Dictionary[int,bool]={}
var viewed_creatures:Dictionary[int,bool]={}
var dev_viewed_creatures:Dictionary[int,bool]={}
var dev_all_creatures:bool=false

func creature_known(id:int)->bool:
 return dev_all_creatures or collected_creatures.has(id)

func needs_reveal(id:int)->bool:
 if collected_creatures.has(id): return not viewed_creatures.has(id)
 return dev_all_creatures and not dev_viewed_creatures.has(id)

func finish_reveal(id:int)->void:
 if not needs_reveal(id): return
 if collected_creatures.has(id):
  viewed_creatures[id]=true
 else:
  dev_viewed_creatures[id]=true

func _collect_creature(id:int)->void:
 if id<0 or id>=CREATURES.size() or collected_creatures.has(id): return
 collected_creatures[id]=true
 if not dev_all_creatures: bestiary_updated.emit()


# La rata comparte rango con el Ratero, pero su lomo queda a ras de la rodilla.
static func wolf_mount(id:int)->float:
 return Tactics.WOLF_MOUNT*Tactics.wolf_scale(id)

static func creature_height(e:Dictionary)->float:
 if Tactics.is_wolf(creature_id(e)): return Tactics.WOLF_BASE_HEIGHT*Tactics.wolf_scale(creature_id(e))
 return .68*Tactics.RAT_SCALE if creature_id(e)==Tactics.RODENT else ENEMY_HEIGHT[e.kind]

static func creature_id(foe:Dictionary)->int:
 return foe.kind*3+foe.form

const RANKS := ["F","C","B","A","A+","S","S+","S++"]
# El rango de jefe pertenece al encuentro, no a toda la familia.
const BOSS_RANK:="X"
const BOSSES:=[Tactics.ELDER_WOLF]

static func rank_for(id:int)->String:
 return BOSS_RANK if id in BOSSES else RANKS[GRADE[id/3]]

static func is_boss(e:Dictionary)->bool:
 return e.get("warden",false) or creature_id(e) in BOSSES

const ENEMY_HP := [7,12,16,22,42,36,46,60,
 8, 14, 17, 23, 31, 34, 39, 45, 53, 68,
 42]
const SOUL_REWARDS := [20,35,55,80,115,160,230,340,
 24, 39, 49, 81, 119, 133, 176, 221, 279, 385,
 202]
const ENEMY_POWER := [14,17,20,23,26,29,33,37,
 14,17,20,23,26,28,30,32,35,39,
 31]
const ENEMY_HEIGHT := [1.72,2.38,2.26,2.65,2.57,2.62,2.82,2.93,
 1.86, 2.03, 2.12, 2.36, 2.54, 2.37, 2.59, 2.48, 2.76, 2.86,
 2.29]
const LOCK_RANGE := 10.0
const FORMS:=[0,2,3,4,1]
const Atlas=preload("res://scripts/world_map.gd")
const PRACTICE_WEST:=Atlas.WEST_EDGE+1.6
# El rival aparece en el patio. La pelea abarca parte de los cerezos
# y termina antes de entrar en la zona de conversación de la capilla.
const PRACTICE_ENTRANCE:=-30.
const PRACTICE_EXIT:=-6.
const PRACTICE_EAST:=PRACTICE_EXIT-2.2
const CAMERA_WEST:=Atlas.WEST_EDGE+6.5
const PEOPLE:=Atlas.REFUGE.people
const MERCHANT:=Atlas.REFUGE.merchant
var atlas:=Atlas.new()
const Realm=preload("res://scripts/realm.gd")
var realm:=Realm.new()
var vitals:=preload("res://scripts/vital_motion.gd").new()
var hero := 0
const START_SOULS:=90000
enum BagPage { INVENTORY, PASSIVES, BLESSINGS, ATTRIBUTES }
const PAGES_BAG:=["Inventario","Pasivas","Bendiciones","Atributos"]
const BLESSING_SLOTS:=["I","II","III"]
const BLESSING_COUNT:int=15
const BLESSING_COLUMNS:int=3
const LEGACY_GEAR_COUNT:int=6
const ATTRIBUTES:=["Vitalidad","Fuerza","Destreza","Inteligencia","Resistencia"]
const EFFECTS:=["Vida máxima","Daño adicional del golpe fuerte","Energía recuperada por segundo","Curación por bebida","Energía máxima"]
const BASE_LIFE: int = 70
const BASE_ENERGY: int = 60
const STAT_CAP:=99
const LEVEL_BUTTON:=Rect2(988,745,578,62)
const DEV_SOULS:int=999_999_999
var dev_max_souls:bool=false
var dev_max_life:bool=false
var dev_max_potions:bool=false
var dev_infinite_roll:bool=false
var _souls:int=START_SOULS
var souls:int:
 get: return maxi(_souls,DEV_SOULS) if dev_max_souls else _souls
 set(value): _souls=value
var soul_flights:Array[SoulFlight]=[]

class SoulFlight:
 const TURN:float=0.36
 const TAKE:float=1.30
 const BREAK:float=1.36
 const DURATION:float=2.0
 var statue:bool=false
 var recovery:bool=false
 var original_side:int=1
 const RANGE:=1.15
 const LAND:=.32
 const WAIT:=.55
 const BOSS_WAIT:float=1.15
 const BOSS_SCALE:float=1.20
 var boss:bool=false
 var drop_tile:int=-1
 var source_id:int=-1
 var release_height:float=0.
 var release_offset:float=0.
 var was_targeted:bool=false
 var grade:int=-1
 var resting:bool=false
 var elapsed:float=0.
 const ARRIVAL:=1.24
 const AFTERGLOW:=.58
 var origin:Vector2
 var direction:float
 var reward:int
 var age:float=0.

 func _init(source:Vector2,facing:float,amount:int)->void:
  origin=source
  direction=facing
  reward=amount

var ranks:=PackedInt32Array([0,0,0,0,0])
var bag_page:int=0
const BLESSING_ACTION := Rect2(1089,731,446,58)
var blessing_cursor:int=0
enum Blessing { DASH, DOUBLE_JUMP, SOUL_CALL, EXTRA_FLASKS }
const UNLOCKED_BLESSINGS: Array[int] = [Blessing.DASH, Blessing.DOUBLE_JUMP, Blessing.SOUL_CALL, Blessing.EXTRA_FLASKS]
var selected_blessing:int=Blessing.DASH
var equipped_blessings:=PackedInt32Array([-1,-1,-1])
var dash_slot:int:
 get: return equipped_blessings.find(Blessing.DASH)
var jump_slot:int:
 get: return equipped_blessings.find(Blessing.DOUBLE_JUMP)
var passive_cursor:int=0
var bag_filter:int=0
var bag_indices:Array[int]=[]
var bag_scroll:int=0
const BAG_FILTERS:=["Todo","Armas","Armadura"]
var stat_cursor:int=0
var pending_ranks:PackedInt32Array=ranks.duplicate()
var preview_steps:int=0
var preview_cost:int=0
var item_hint:bool=false
var save_failed:bool=false

func level()->int:
 var total:int=1
 for rank:int in ranks: total+=rank
 return total

func level_price(offset:int=0)->int:
 var n:int=level()-1+offset
 return 700+45*n+5*n*n+floori(n*n*n*.02)

func guard_bonus(extra:int=0)->int:
 return 2*mini(STAT_CAP,ranks[1]+extra)

func effect(index:int,extra:int=0)->int:
 var rank:int=mini(STAT_CAP,ranks[index]+extra)
 var power:int=mini(rank,30)*2+maxi(0,rank-30)
 match index:
  0: return BASE_LIFE+power*2
  1: return ceili(power/6.0)
  2: return 35+rank+item(hero,3)*2+2*arm_points().w
  3: return 50+power
  4: return BASE_ENERGY+power
 return 0

func set_bag_page(page:int)->void:
 bag_page=posmod(page,PAGES_BAG.size())
 item_hint=false
 pending_ranks.fill(0)
 preview_steps=0
 preview_cost=0
 save_failed=false
 boxes.clear()

static func bag_tab(index:int)->Rect2:
 return Rect2(112+index*180,22,176,48)

static func bag_key(direction:int,filters:bool=false)->Rect2:
 if filters: return Rect2(68 if direction<0 else 462,128,40,44)
 return Rect2(62 if direction<0 else bag_tab(PAGES_BAG.size()-1).end.x+8,22,44,48)

static func filter_tab(index:int)->Rect2:
 return Rect2(111+index*116,128,116,44)

static func blessing_slot(index:int)->Rect2:
 return Rect2(68+148*index,180,138,150)

static func blessing_card(index:int)->Rect2:
 return Rect2(68+148*(index%BLESSING_COLUMNS),393+82*int(index/BLESSING_COLUMNS),138,74)

static func blessing_key(direction:int)->Rect2:
 return Rect2(1089 if direction<0 else 1495,438,40,44)

func toggle_blessing()->void:
 if selected_blessing not in UNLOCKED_BLESSINGS: return
 var origin:int=equipped_blessings.find(selected_blessing)
 if origin==blessing_cursor:
  equipped_blessings[origin]=-1
 else:
  if origin>=0: equipped_blessings[origin]=equipped_blessings[blessing_cursor]
  equipped_blessings[blessing_cursor]=selected_blessing
 _drinks=mini(_drinks,drink_capacity)
 timers.erase("run_tap")
 timers.erase("run_released")
 if jump_slot<0:
  second_jump_ready=false
  timers.erase("second_jump")

func restore_blessings(cfg:ConfigFile)->void:
 equipped_blessings.fill(-1)
 var saved:Variant=cfg.get_value(SaveSlot.SECTION,"blessings") if cfg.has_section_key(SaveSlot.SECTION,"blessings") else null
 if saved is PackedInt32Array:
  for i:int in range(mini(saved.size(),BLESSING_SLOTS.size())):
   var id:int=saved[i]
   if id in UNLOCKED_BLESSINGS and not equipped_blessings.has(id):
    equipped_blessings[i]=id
  return
 # Conservar primero las posiciones I–III y recolocar las antiguas IV–VI.
 var legacy:Array=[cfg.get_value(SaveSlot.SECTION,"dash_slot",-1),cfg.get_value(SaveSlot.SECTION,"jump_slot",-1)]
 for i:int in LEGACY_GEAR_COUNT:
  for id:int in legacy.size():
   if legacy[id] is int and legacy[id]==i:
    var slot:int=i if i<BLESSING_SLOTS.size() else equipped_blessings.find(-1)
    if slot>=0: equipped_blessings[slot]=id
    break

static func passive_row(index:int)->Rect2:
 return Rect2(68,185+index*98,434,86)

static func stat_row(index:int)->Rect2:
 return Rect2(988,155+index*79,578,73)

static func stat_step(index:int,step:int)->Rect2:
 return Rect2(stat_row(index).position+Vector2(374 if step<0 else 530,13),Vector2(46,46))

func preview_rank(index:int,step:int)->void:
 if not seated or panel!="camp_stats": return
 stat_cursor=index
 save_failed=false
 if step>0 and ranks[index]+pending_ranks[index]<STAT_CAP:
  var next_price:int=level_price(preview_steps)
  if seated and preview_cost+next_price>souls: return
  preview_cost+=next_price
  preview_steps+=1
  pending_ranks[index]+=1
 elif step<0 and pending_ranks[index]>0:
  pending_ranks[index]-=1
  preview_steps-=1
  preview_cost-=level_price(preview_steps)

func confirm_level()->void:
 if not seated or panel!="camp_stats": return
 if preview_steps==0 or souls<preview_cost: return
 if not pay(preview_cost): return
 for i:int in range(ranks.size()): ranks[i]+=pending_ranks[i]
 var previous:int=max_life
 max_life=effect(0)
 _life+=max_life-previous
 combat_sound.emit(&"level",1.)
 set_bag_page(BagPage.ATTRIBUTES)

var female:=false

func balance()->String:
 return str(souls)

# Al cerrar o reiniciar el patio se conservan también las almas en vuelo.
const LOST_SOUL_HEIGHT: float = 0.62
const STATUE_SOUL_HEIGHT: float = 0.52

func collect_lost_soul(at: float, amount: int)->void:
 var source: Vector2 = Vector2(at,STATUE_SOUL_HEIGHT)
 var flight: SoulFlight = SoulFlight.new(source,1.0 if x>=at else -1.0,amount)
 flight.statue=true
 flight.original_side=side
 soul_flights.append(flight)
 moving=0
 settle()
 rest_time=0.
 timers.buffer=0.
 timers.parry_buffer=0.
 timers.erase("mfu_brake")
 timers.erase("mfu_turn")

func statue_flight()->SoulFlight:
 for flight:SoulFlight in soul_flights:
  if flight.statue: return flight
 return null

func soul_reach()->float:
 if not is_mfu() or not grounded or remaining("dash")>0.: return 0.
 var reach:float=0.
 for flight:SoulFlight in soul_flights:
  if flight.drop_tile!=-1: continue
  var extend:float=smoothstep(0.,.14,flight.age)
  var release:float=smoothstep(SoulFlight.ARRIVAL,SoulFlight.ARRIVAL+.26,flight.age)
  reach=maxf(reach,extend*(1.-release))
 return reach

func earned_souls()->int:
 var total:int=_souls
 for flight:SoulFlight in soul_flights:
  # El guardián no reaparece al cargar. Conservar su recompensa si se sale durante la derrota.
  if (not flight.resting or (flight.boss and flight.drop_tile>0)) and flight.age<SoulFlight.ARRIVAL:
   total+=flight.reward
 return total

func advance_soul_flights(dt:float,world_dt:float=-1.)->void:
 var absorbed:int=0
 for i:int in range(soul_flights.size()-1,-1,-1):
  var flight:SoulFlight=soul_flights[i]
  if flight.statue:
   var before:float=flight.elapsed
   flight.elapsed+=dt if world_dt<0. else world_dt
   if absf(flight.elapsed-SoulFlight.TAKE)<0.000001: flight.elapsed=SoulFlight.TAKE
   var progress:float=clampf((flight.elapsed-SoulFlight.TURN)/(SoulFlight.TAKE-SoulFlight.TURN),0.,1.)
   flight.age=SoulFlight.ARRIVAL*progress+maxf(0.,flight.elapsed-SoulFlight.TAKE)
   if before<SoulFlight.TAKE and flight.elapsed>=SoulFlight.TAKE:
    absorbed+=flight.reward
    notify(tr("+%d almas")%flight.reward)
   if flight.elapsed>=SoulFlight.DURATION-0.000001:
    side=flight.original_side
    soul_flights.remove_at(i)
   continue
  var step:float=dt*1.45 if flight.recovery else dt
  if flight.resting:
   flight.elapsed+=dt
   var wait:float=SoulFlight.BOSS_WAIT if flight.boss else SoulFlight.WAIT
   if flight.elapsed<wait or flight.drop_tile!=tile: continue
   if not equipped_blessings.has(Blessing.SOUL_CALL):
    if Vector2(x-flight.origin.x,y).length_squared()>SoulFlight.RANGE**2+.00001: continue
   flight.resting=false
   _collect_creature(flight.source_id)
   flight.direction=1. if x>=flight.origin.x else -1.
   step=minf(dt,flight.elapsed-wait)
  var flying:bool=flight.age<SoulFlight.ARRIVAL
  flight.age+=step
  if flying and flight.age>=SoulFlight.ARRIVAL: absorbed+=flight.reward
  if flight.age>=SoulFlight.ARRIVAL+SoulFlight.AFTERGLOW: soul_flights.remove_at(i)
 if absorbed>0:
  _souls+=absorbed
  combat_sound.emit(&"soul",1.)

func pay(price:int)->bool:
 if price<0 or souls<price: return false
 if not dev_max_souls: _souls-=price
 return true

var max_life: int = BASE_LIFE
const PETRIFICATION_SECONDS:float=2.2
const DEATH_SECONDS:float=6.2
var death_time:float=0.
const DEATH_WAIT:float=3.35
const DEATH_ROWS:=[Rect2(610,660,380,50),Rect2(610,716,380,50)]
var death_focus:int=0
var death_confirmed:bool=false
var _life:int=BASE_LIFE
var life:int:
 get: return max_life if dev_max_life and _life>0 else _life
 set(value): _life=value
const BASE_DRINKS:int=3
var drink_capacity:int:
 get: return BASE_DRINKS+2 if equipped_blessings.has(Blessing.EXTRA_FLASKS) else BASE_DRINKS
var _drinks:int=BASE_DRINKS
var drinks:int:
 get: return drink_capacity if dev_max_potions else _drinks
 set(value): _drinks=clampi(value,0,drink_capacity)
var energy: float = BASE_ENERGY
var x := -1.53
var y := 0.0
var vy := 0.0
var side := 1
var grounded := true
var tile := 0
var moving := 0
var elapsed := 0.0
const DAY_START := 360.0
const DAY_LENGTH := 1440.0
const SECONDS_PER_WORLD_MINUTE := 2.0
const DAY_PHASES := ["Temprano","Día","Mediodía","Tarde","Noche"]
const PHASE_HOURS := [6,9,12,18,22]
var day_offset:float=0.0

var dev_minute:int=-1
var dev_weather:int=-1
var dev_options_cache:String=""

func _watch_dev_environment()->void:
 if not OS.has_feature("editor") or test_mode: return
 if not has_node("DevEnvironment"):
  var timer:Timer=Timer.new()
  timer.name="DevEnvironment"
  timer.wait_time=0.5
  timer.process_mode=Node.PROCESS_MODE_ALWAYS
  timer.timeout.connect(_read_dev_environment)
  add_child(timer)
  timer.start()
 _read_dev_environment()

func _read_dev_environment()->void:
 const PATH:String="res://.lemon/dev_options.json"
 var raw:String=FileAccess.get_file_as_string(PATH) if FileAccess.file_exists(PATH) else ""
 if raw==dev_options_cache: return
 dev_options_cache=raw
 var data:Variant=JSON.parse_string(raw) if not raw.is_empty() else {}
 if data is Dictionary: _apply_dev_environment(data)

func _apply_dev_environment(data:Dictionary)->void:
 dev_all_creatures=data.get("all_creatures",false)==true
 dev_max_souls=data.get("max_souls",false)==true
 dev_max_life=data.get("max_life",false)==true
 dev_infinite_roll=data.get("infinite_roll",false)==true
 if dev_infinite_roll: refill_stamina()
 dev_max_potions=data.get("max_potions",false)==true
 dev_minute=-1
 dev_weather=-1
 var clock:String=str(data.get("time",""))
 if data.get("pause_time")==true and clock.length()==5 and clock[2]==":":
  var hour:int=clock.left(2).to_int()
  var minute:int=clock.right(2).to_int()
  if hour>=0 and hour<24 and minute>=0 and minute<60 and clock=="%02d:%02d"%[hour,minute]:
   dev_minute=hour*60+minute
 var mode:String=str(data.get("weather",""))
 if data.get("pause_weather")==true and mode.is_valid_int() and mode.to_int()>=0 and mode.to_int()<CLIMATES.size():
  dev_weather=mode.to_int()

func day_minutes()->float:
 if dev_minute>=0: return float(dev_minute)
 return _world_minutes()

func _world_minutes()->float:
 return fposmod(DAY_START+elapsed/SECONDS_PER_WORLD_MINUTE+day_offset,DAY_LENGTH)

const PHASE_STARTS := [300.0,480.0,720.0,900.0,1200.0]

func day_phase()->int:
 var minutes:float=day_minutes()
 for i:int in range(PHASE_STARTS.size()-1,-1,-1):
  if minutes>=PHASE_STARTS[i]: return i
 return PHASE_STARTS.size()-1

func phase_progress(phase:int)->float:
 var start:float=PHASE_STARTS[phase]
 var finish:float=PHASE_STARTS[(phase+1)%PHASE_STARTS.size()]
 return fposmod(day_minutes()-start,DAY_LENGTH)/fposmod(finish-start,DAY_LENGTH)

const CYCLE:=2.08
const WALK_SPEED:=5.0
const MFU_TROT_ANIMATION_RATE: float = 0.60
const MFU_BACKSTEP_PIXELS: float = 360.0
const MFU_BACKSTEP_CYCLE: float = MFU_BACKSTEP_PIXELS*2.45/469.0
const MFU_BACKSTEP_SECONDS: float = 0.80
const SPRINT_SPEED:=8.6
const MFU_SPRINT_SPEED_RATE: float = 0.85
const MFU_SPRINT_ANIMATION_RATE: float = 0.60
const STAMINA_MAX:=100.
const SPRINT_DRAIN:float=28.
var swing_direction:int=1
const ROLL_COST: float = STAMINA_MAX*0.75
const EVA_DASH_COST: float = STAMINA_MAX*0.15
const MFU_AIR_DASH_COST: float = STAMINA_MAX*0.30
var stamina:float=STAMINA_MAX
var stamina_trail:float=STAMINA_MAX
var stamina_alpha:float=0.
var exhausted:bool=false

func refill_stamina()->void:
 stamina=STAMINA_MAX
 stamina_trail=STAMINA_MAX
 stamina_alpha=0.
 exhausted=false
 timers.stamina_delay=0.

func update_stamina(dt:float,sprinting:bool)->void:
 if dev_infinite_roll: return
 if sprinting and not exhausted:
  stamina=maxf(0.,stamina-SPRINT_DRAIN*dt)
  timers.stamina_delay=maxf(remaining("stamina_delay"),.45)
  exhausted=stamina<=0.
 elif remaining("stamina_delay")<=0. and remaining("dash")<=0.:
  stamina=minf(STAMINA_MAX,stamina+30.*dt)
  if stamina>=30.: exhausted=false
 stamina_trail=maxf(stamina,stamina_trail-65.*dt)
 stamina_alpha=move_toward(stamina_alpha,1. if stamina<STAMINA_MAX else 0.,dt*(12. if stamina<STAMINA_MAX else 3.))


const RUN_SPEED:=8.40
const RUN_CYCLE:=3.50
const TOGGLE_GAIT:=&"toggle_gait"
const DASH_TAP_WINDOW: float = 0.30
var running:bool=false:
 set(held):
  if running==held: return
  running=held
  if gait==0.0: run_blend=1.0 if held and not exhausted else 0.0
var run_blend:float=0.0

func stride_length()->float:
 if playing_beta():
  if moving*side<0 and not focus_enemy.is_empty():
   return MFU_BACKSTEP_CYCLE*profile.look[13]/175.0
  # El ciclo avanza por distancia, así que compensamos la reducción de velocidad.
  var sprint_cycle: float = RUN_CYCLE*MFU_SPRINT_SPEED_RATE/MFU_SPRINT_ANIMATION_RATE
  return lerpf(CYCLE/MFU_TROT_ANIMATION_RATE,sprint_cycle,run_blend)
 return lerpf(CYCLE,RUN_CYCLE,run_blend)
var follow_attack:=false
var katana_action_gait:int=0
var katana_braked:bool=false
var katana_fourth:bool=false

var planted_katana_heavy:bool=false

var katana_draw_time:float=DRAW_TIME

func capture_katana_gait()->void:
 katana_action_gait=0
 katana_braked=remaining("mfu_brake")>0.
 if not katana_braked and moving!=0 and (focus_enemy.is_empty() or moving*side>=0):
  katana_action_gait=2 if run_blend>=.5 else 1

func keep_katana_drawn()->void:
 if is_mfu() and combat_arm()==KATANA_ARM:
  axe_out=true
  timers.erase("armed")

var buffered_heavy:=false
var jump_pending:bool=false
const LAUNCH_TIME:=0.22
var push_time:=0.0

func launch_drive()->float:
 var t:=1.0-push_time/LAUNCH_TIME
 return smoothstep(0,0.19,t)*(1-smoothstep(0.26,1,t))

var air_time:=0.0
var eva_air_speed: float = 0.0
const JUMP_SPEED: float = 9.9
const FALL_GRAVITY: float = 29.0
const MFU_RISE_RATE: float = 1.20
const MFU_CROUCH_FRAMES: int = 4
const MFU_CROUCH_SECONDS: float = 8.0/60.0/0.8
const MFU_LAND_SECONDS: float = 0.18/0.8
const MFU_REST_DELAY: float = 60.0
const MFU_STAND_SECONDS: float = 16.0/48.0
const MFU_TURN_SECONDS:float=0.125
const MFU_TURN_REPEAT_SECONDS:float=0.16
const MFU_BRAKE_FRAMES: int = 16
const MFU_SPRINT_BRAKE_SECONDS: float = 0.40
const MFU_TROT_BRAKE_SECONDS: float = 0.46
var mfu_brake_sprint: bool = false
var after_stand: StringName = &""
const MFU_JUMP_SPEED: float = JUMP_SPEED*sqrt(0.90)
# Parte de la altura máxima que puede caer antes de perder el doble salto.
const SECOND_JUMP_FALL_LIMIT:float=0.30
var second_jump_ready:bool=false
var jump_peak:float=0.0
const MFU_AIR_SPEED_RATE: float = 0.80
const MFU_TROT_JUMP_RATE: float = 1.10
const MFU_SPRINT_JUMP_RATE: float = 1.30
var mfu_jump_rate: float = 1.0
var vault_flash_pending: bool = false
# Apoyo sobre un rival: el pie baja a la cabeza, flexiona y desde ahí sale el impulso.
const VAULT_REACH_SECONDS:float=0.070
const VAULT_HOLD_SECONDS:float=0.085
const VAULT_SECONDS:float=VAULT_REACH_SECONDS+VAULT_HOLD_SECONDS
const VAULT_CROWN:float=0.92
const VAULT_SHOULDER:float=0.19
const VAULT_DROP:float=0.40
var vault_foe:Dictionary={}
var vault_start:Vector2=Vector2.ZERO
var vault_landed:bool=false
const MFU_FALL_RATE: float = 1.10*1.15
var contact_arc:=1.0
var stride := 0.0
var pace:=0.0
var gait:=0.0
var rest_time: float = 0.0
var reversing_rest:bool=false

func parrying()->bool:
 return remaining("guard_raise")>0 or remaining("riposte")>0

func is_mfu()->bool:
 return hero==0 and female

func mfu_wounded()->bool:
 return is_mfu() and life>0 and life*4<=max_life

static func beta_model(data: Dictionary)->bool:
 return data.has("look") and not data.look.is_empty() and data.look[0]==1

const MFU_STYLES:=[5,3,8,7,6,2]
const MFU_LEGACY_HAIR:=[3,2,5,8,6,7,10,1,0,12,14]

static func prepare_female(data:Dictionary)->void:
 if not beta_model(data): return
 var look:Array=data.look
 var fallback:int=0 if data.has("mfu_base") else MFU_LEGACY_HAIR[clampi(look[4],0,10)]
 data.mfu_hair=clampi(int(data.get("mfu_hair",fallback)),0,MFU_HAIR_COUNT-1)
 look[10]=0

func playing_beta()->bool:
 return is_mfu() and beta_model(profile)

func action_ready(for_attack:bool=false,for_air_move:bool=false)->bool:
 if remaining("platform_drop")>0.: return false
 if statue_flight()!=null: return false
 var can_jump_attack:=for_attack and is_mfu()
 if not grounded and not can_jump_attack and not (for_air_move and (playing_beta() or jump_slot>=0)): return false
 if remaining("land")>0. and not (can_jump_attack and duel.aerial and remaining("chain")>0.): return false
 return not jump_pending and not parrying() and remaining("dash")+remaining("attack")+remaining("draw")+remaining("heal")+remaining("flinch")+remaining("broken")==0.

const RAPID_PRESS_GAP:=.14
const COMBAT_INPUTS:Array[StringName]=[&"jump",&"light_attack",&"heavy_attack",&"parry",&"dodge_roll",&"use_flask"]
var using_pad:bool=false

func accept_combat_press()->bool:
 # Dos pulsaciones próximas permiten corregir la intención. Una ráfaga exige soltar el ritmo.
 var repeated:bool=remaining("rapid_press")>0.
 var blocked:bool=remaining("burst")>0.
 timers.rapid_press=RAPID_PRESS_GAP
 if repeated: timers.burst=RAPID_PRESS_GAP
 return not blocked

func prepare_combo()->void:
 if swing!=null: return
 swing=Combo.new()
 add_child(swing)

func reset_combo_motion()->void:
 if swing!=null: swing.finish()
 step_velocity=0.
 linked_phase=0.
 timers.erase("cut_hold")

func combo_attack()->bool:
 return combo>0 and remaining("attack")>0. and duel.cut<=Duel.Cut.THIRD and not duel.ranged and not duel.aerial

func cancel_delay()->float:
 return maxf(0.,Combo.cancel_at(duel.cut)-duel.duration+remaining("attack"))

func cut_active()->bool:
 if not combo_attack(): return phase()>=Duel.impact(strong) and phase()<.65
 if swing!=null: return swing.is_attacking and not swing.shape.disabled
 var age:float=duel.duration-remaining("attack")
 var timing:Vector3=Combo.TIMES[duel.cut]
 return age+.000001>=timing.x and age+.000001<timing.x+timing.y

func clear_combat_queue()->void:
 timers.erase("roll_buffer")
 timers.erase("jump_buffer")
 timers.erase("landing_jump")
 timers.buffer=0.
 timers.parry_buffer=0.
 duel.queued_beat=false

const ATTACK_BUFFER:=.22
const KATANA_LINK:=[.26,.34,.33]

func attack_link_time()->float:
 if is_mfu() and duel.weapon==KATANA_ARM and not katana_fourth:
  return KATANA_LINK[duel.cut]
 return Combo.link_at(duel.cut)

func request_attack(big:bool)->void:
 if remaining("buffer")>0. or remaining("parry_buffer")>0.: return
 if remaining("roll_buffer")>0. or remaining("jump_buffer")>0.: return
 if jump_pending and is_mfu():
  # Both buttons can arrive between two physics frames. Launch first.
  buffered_heavy=big
  duel.queued_beat=false
  timers.buffer=.1
  return
 var response:float=maxf(remaining("riposte"),remaining("dash"))
 if remaining("counter")>0. and response>0.:
  buffered_heavy=big
  duel.queued_beat=false
  timers.buffer=response+.06
  return
 var tail:float=remaining("attack")
 var recovery:float=remaining("attack_recovery")
 if combo_attack():
  var until_link:float=attack_link_time()-duel.duration+tail
  if until_link<=ATTACK_BUFFER+.000001:
   buffered_heavy=big
   duel.queued_beat=remaining("beat")>0.
   timers.buffer=ATTACK_BUFFER
  return
 var delay:float=maxf(remaining("draw"),maxf(remaining("dash"),remaining("land")))
 # Una pulsación durante la recogida de un desvío fallido espera a que
 # termine la postura. Durante el desvío activo se exige confirmar el choque.
 if is_mfu() and remaining("parry")<=0. and remaining("riposte")<=0.:
  delay=maxf(delay,remaining("guard_raise"))
 if tail<=0. and delay>0. and delay<=ATTACK_BUFFER and not action_ready(true) and remaining("flinch")+remaining("broken")+remaining("heal")==0.:
  buffered_heavy=big
  duel.queued_beat=false
  timers.buffer=ATTACK_BUFFER
  return
 if recovery>0. and recovery<=ATTACK_BUFFER and not charge_held:
  buffered_heavy=big
  duel.queued_beat=false
  timers.buffer=recovery+.06
 elif tail<=0.:
  attack(big)
 elif not strong and combo<3 and (duel.connected or tail<=ATTACK_BUFFER):
  buffered_heavy=big
  duel.queued_beat=remaining("beat")>0.
  timers.buffer=tail+.05

func cancel_light(defensive_roll:bool=false)->void:
 if not grounded or remaining("land")>0.: return
 if combo_attack():
  if not (swing.can_cancel if swing!=null else cancel_delay()<=.000001): return
  if swing!=null: swing.finish()
  step_velocity=0.
 elif remaining("attack")<=0. or strong or combo>=3 or (not duel.connected and not defensive_roll): return
 timers.attack=0.
 timers.chain=0.
 timers.buffer=0.
 timers.beat=0.
 duel.queued_beat=false

func toggle_axe()->void:
 if hero!=0 or not action_ready(): return
 if remaining("armed")>0:
  timers.armed=0
  axe_out=false
  timers.draw=DRAW_TIME*0.68
 else:
  axe_out=not axe_out
  timers.draw=DRAW_TIME
 katana_draw_time=timers.draw
 combat_sound.emit(&"equip_weapon",1. if axe_out else .77)

func parry_progress()->float:
 return clampf(1.-remaining("parry_cd")*parry_meter_rate/PARRY_COOLDOWN,0.,1.)

func request_parry()->void:
 if not panel.is_empty() or not grounded or jump_pending: return
 if remaining("heal")+remaining("broken")+remaining("flinch")+remaining("draw")>0.: return
 var delay:float=maxf(remaining("parry_cd"),maxf(remaining("land"),remaining("dash")))
 if combo_attack(): delay=maxf(delay,cancel_delay())
 elif strong or combo>=3 or not duel.connected:
  delay=maxf(delay,remaining("attack"))
 if delay<=PARRY_EPSILON:
  start_parry()
 elif delay<=PARRY_BUFFER+PARRY_EPSILON or (remaining("buffer")<=0. and remaining("riposte")>0.):
  timers.buffer=0.
  duel.queued_beat=false
  timers.parry_buffer=delay

func start_parry(age:float=0.)->void:
 if not panel.is_empty() or remaining("parry_cd")>PARRY_EPSILON or remaining("flinch")>0.: return
 if remaining("riposte")>0.: timers.riposte=0.
 cancel_light()
 if not action_ready(): return
 capture_katana_gait()
 keep_katana_drawn()
 face_action()
 settle()
 moving=0
 guarding=true
 parry_meter_rate=1.0
 timers.parry_cd=PARRY_COOLDOWN-age
 timers.parry_meter=timers.parry_cd+PARRY_FADE
 timers.parry=PARRY_WINDOW-age
 timers.guard_raise=PARRY_MOTION-age
 if is_mfu() and combat_arm()==KATANA_ARM:
  timers.katana_return=timers.guard_raise+KATANA_RETURN
 timers.parry_buffer=0.
 timers.counter=0.
 timers.precision=0.
 timers.perfect=0.
 duel.target={}
 timers.buffer=0
 timers.chain=0.
 combat_sound.emit(&"guard",1.)

func counter_window(e:Dictionary,precise:bool)->void:
 stamina=minf(STAMINA_MAX,stamina+(45. if precise else 30.))
 exhausted=false
 timers.stamina_delay=0.
 timers.withdrawal=0.
 duel.target=e
 timers.counter=Duel.REPLY_TIME
 timers.precision=Duel.REPLY_TIME if precise else 0.
 timers.chain=0.
 timers.attack_recovery=0.
 timers.rapid_press=0.
 timers.burst=0.

func deflect(e:Dictionary,precise:bool)->void:
 # El choque se sitúa dentro del arco antes de que la interrupción anule el salto.
 var contact_x:float=x+side*minf(.78,absf(e.x-x)*.55)
 if creature_id(e)==Tactics.RODENT:
  contact_x=x+side*.21
 var blade:float=e.lift+Tactics.strike_shape(creature_id(e),e.move).y*.8
 var height:float=minf(local_height(x,contact_x,y+1.23),local_height(e.x,contact_x,blade))
 if Tactics.projectile(e.move):
  contact_x=x+side*Tactics.SHOT_RADIUS
  height=.22 if e.move==Tactics.Move.WAVE else local_height(e.origin,contact_x,Tactics.shot_height(e))
 if Tactics.marked(e.move):
  contact_x=clampf(e.mark,x-.38,x+.38)
  height=.35
 elif e.move!=Tactics.Move.FROST:
  e.recoil=side*(.36 if precise else .22)*ENEMY_HEIGHT[0]/ENEMY_HEIGHT[e.kind]
 impacts.add(ImpactField.PARRY,-1,contact_x,side,1.23 if precise else .88,.72 if precise else .48)
 counter_window(e,precise)
 Duel.expose(e,STUN_TIME if precise else PARRY_STUN)
 vitals.parry=1
 guarding=false
 timers.parry=0
 # Acelerar el tramo que falta sin saltar de posición al desviar.
 parry_meter_rate=remaining("parry_cd")/PARRY_REARM
 timers.parry_cd=PARRY_REARM
 timers.parry_meter=PARRY_REARM+PARRY_FADE
 timers.guard_raise=0
 timers.riposte=RIPOSTE_MOTION
 if is_mfu() and combat_arm()==KATANA_ARM:
  timers.katana_return=RIPOSTE_MOTION+KATANA_RETURN
 timers.freeze=.075 if precise else .05
 timers.slow=.12 if precise else .075
 energy=minf(effect(4),energy+item(hero,2))
 pulse(contact_x,height,Color.AQUAMARINE,Feedback.PARRY,int(precise))
 # El impulso conserva el lado del choque y avanza durante la pausa de impacto.
 contact_feedback(Vector2(-side,.28),precise,6.8 if precise else 3.6)
 fx.back().deflected=creature_id(e) if Tactics.projectile(e.move) else -1
 combat_sound.emit(&"perfect" if precise else &"parry",1.)

func riposte_locked(contact_lag:float=0.)->bool:
 var left:float=remaining("riposte")
 return left>0. and RIPOSTE_MOTION-left-contact_lag<PARRY_CLASH-PARRY_EPSILON

func try_deflect(e:Dictionary,contact_lag:float)->bool:
 if not Tactics.can_deflect(creature_id(e),e.move,e.get("warden",false)): return false
 if (e.x-x)*side<0.: return false
 # La postura sigue corriendo tras expirar la ventana activa. Medir en el
 # instante del contacto conserva el último paso de física a cualquier frecuencia.
 var motion:float=remaining("guard_raise")
 var active:float=remaining("parry")
 if motion>0. or active>0.:
  var age:float=PARRY_MOTION-motion if motion>0. else maxf(0.,PARRY_WINDOW-active)
  var lead:float=age-contact_lag
  if lead>=-PARRY_EPSILON and lead<=PARRY_WINDOW+PARRY_EPSILON:
   deflect(e,lead<=Duel.PRECISION+PARRY_EPSILON)
   return true
 # Los golpes frontales simultáneos comparten el choque, sin duplicar la recompensa.
 if riposte_locked(contact_lag):
  Duel.interrupt(e,0.27)
  return true
 return false

func settle()->void:
 push_time=0
 air_time=0
 pace=0
 gait=0
 stride=0

# Ground travel and its animation start on the same physics tick.
func stride_visible()->bool:
 return gait>=0.8

func travel_step(dt:float)->float:
 if charge_held or (planted_katana_heavy and grounded and remaining("attack")>0.):
  settle()
  return 0.
 if grounded:
  if remaining("attack")>0. or (not focus_enemy.is_empty() and moving*side<0):
   run_blend=0.0
  else:
   run_blend=move_toward(run_blend,1.0 if running and not exhausted else 0.0,dt*6.0)
 if parrying(): return 0.0
 if remaining("dash")>0:
  if grounded: settle()
  var progress:float=roll_progress()
  var eva_dash: bool = remaining("eva_dash")>0.0
  var advance:float=roll_curve(progress)-roll_curve(progress-dt/roll_duration(eva_dash))
  if playing_beta() and remaining("dash")<=dt+0.000001:
   # Completar el recorrido antes de que el siguiente paso devuelva el control al trote.
   advance+=1.0-roll_curve(progress)
  var distance: float = ROLL_DISTANCE*1.30 if not eva_dash and playing_beta() else ROLL_DISTANCE
  var travel:float=travel_factor()*distance
  if not eva_dash: travel=maxf(travel,roll_clearance)
  return side*travel*advance
 var busy:=guarding or remaining("attack")+remaining("heal")+remaining("broken")+remaining("flinch")>0
 if not grounded:
  push_time=0
  if hero==1:
   var target: float = moving*maxf(1.05,absf(eva_air_speed))
   eva_air_speed=move_toward(eva_air_speed,target,dt*(16.0 if moving else 4.0))
   pace=eva_air_speed/lerpf(WALK_SPEED,SPRINT_SPEED,run_blend)
   return travel_factor()*eva_air_speed*dt
  # Retain horizontal momentum at takeoff. Braking and reversals stay controllable.
  pace=move_toward(pace,float(moving),dt*(9.0 if moving else 12.0))
  if air_time>0.135: gait=move_toward(gait,absf(pace),dt*6.6)
  var air_speed: float = lerpf(RUN_SPEED,4.85,smoothstep(0.06,0.42,air_time))
  if playing_beta(): air_speed*=MFU_AIR_SPEED_RATE*mfu_jump_rate
  return travel_factor()*pace*dt*air_speed
 if busy:
  push_time=0
  pace=0.0 if remaining("attack")>0. else moving*1.0
  gait=0.0
  var delta_x:float=travel_factor()*moving*dt*5.7*0.38
  if remaining("attack")>0.:
   if combo_attack(): return 0.
   delta_x=side*duel.advance(phase(),dt-held_step,strong)
  return delta_x
 # A released direction cancels the grounded step before another tap.
 if moving==0:
  settle()
  return 0.0
 if moving*pace<0:
  settle()
 if pace==0 and gait==0 and (focus_enemy.is_empty() or moving==side):
  push_time=LAUNCH_TIME
 push_time=maxf(0,push_time-dt)
 pace=move_toward(pace,moving,dt*6.5)
 if focus_enemy.is_empty(): side=moving
 gait=move_toward(gait,1.0,dt*10.2)
 if not stride_visible(): return 0.0
 var sprint_speed: float = SPRINT_SPEED*MFU_SPRINT_SPEED_RATE if playing_beta() else SPRINT_SPEED
 var cycle:float=stride_length()
 var speed:float=lerpf(WALK_SPEED,sprint_speed,run_blend)
 if moving*side<0 and not focus_enemy.is_empty() and playing_beta():
  speed=cycle/MFU_BACKSTEP_SECONDS
 var dx:float=travel_factor()*pace*speed*dt
 # Tras abrir con un básico, recuperar el apoyo antes de retroceder a plena velocidad.
 if pace*swing_direction<0.:
  dx*=1.-.65*smoothstep(0.,.32,remaining("withdrawal"))
 # One step per half cycle.
 stride=fposmod(stride+dx*side/cycle,1.0)
 return dx

var cam := Vector2(0,2.05)
var camera_lead:float=0.65
const REFUGE_UNIT:=84.0
var unit:=REFUGE_UNIT

func camera_height()->float:
 return 2.30

func fixed_horizon()->bool:
 return tile==1 or tile==2 or (tile==0 and x<Atlas.WEST_EDGE)

func camera_ground(at:float)->float:
 return 0. if fixed_horizon() else realm.elevation(at)

var foes: Array[Dictionary] = []
const ImpactField=preload("res://scripts/impact_field.gd")
var impacts:=ImpactField.new()
var fx: Array[Dictionary] = []
var timers: Dictionary = {}
var strong := false
const CHARGE_SECONDS:=.8
const CHARGE_POSE:=.22
var charge_held:bool=false
var charge_ratio:float=0.
var held_step:float=0.
const CUT_HOLD_RATE:=.05
const PARRY_WINDOW:=0.17
const PARRY_MOTION:=PARRY_WINDOW+0.16
const KATANA_RETURN:=.25
const PARRY_COOLDOWN:=0.60
const PARRY_REARM:=0.15
const PARRY_CLASH:=0.10
const PARRY_FADE:=0.14
var parry_meter_rate:float=1.0
const PARRY_BUFFER:=.075
const PARRY_EPSILON:=.000001
const RIPOSTE_MOTION:=.245
const PARRY_COST:=0
const PARRY_STUN:=1.30
const STUN_TIME:=1.50
const DRAW_TIME:=0.42
var axe_out:=false
var guarding := false
var combo := 0
var hits := 0
var serial := 0
var status := ""
var panel := "":
 set(value):
  if (panel=="map") != (value=="map") and is_inside_tree():
   get_window().content_scale_aspect=Window.CONTENT_SCALE_ASPECT_EXPAND if value=="map" else Window.CONTENT_SCALE_ASPECT_KEEP
  if not value.is_empty(): charge_held=false
  panel=value
  if is_node_ready(): _sync_pause()
  if not value.is_empty():
   clear_combat_queue()
   timers.erase("run_tap")
   timers.erase("run_released")

func atlas_offset()->Vector2:
 return (get_viewport().get_visible_rect().size-Vector2(1600,900)).max(Vector2.ZERO)*0.5

var title := ""
var line := ""
var options: Array = []
var talker := 0
var resident_facing:Dictionary[int,int]={}
var speaker := 0
var focus := 0
var boxes: Array[Rect2] = []
var test_mode := false
var auto_move := 0

# El índice del mando puede cambiar al reconectarlo. El comodín de InputMap
# solo se aplica a los controles de juego que instala esta escena.
const ANY_JOYPAD:=-1

func _bind_direction(action:StringName,letter:Key,arrow:Key,button:JoyButton,axis_value:float)->void:
 if InputMap.has_action(action): return
 InputMap.add_action(action)
 for code:Key in [letter,arrow]:
  var key:=InputEventKey.new()
  key.keycode=code
  InputMap.action_add_event(action,key)
 var pad:=InputEventJoypadButton.new()
 pad.device=ANY_JOYPAD
 pad.button_index=button
 InputMap.action_add_event(action,pad)
 var axis:=InputEventJoypadMotion.new()
 axis.device=ANY_JOYPAD
 axis.axis=JOY_AXIS_LEFT_X
 axis.axis_value=axis_value
 InputMap.action_add_event(action,axis)

func _bind_preview(action:StringName,code:Key,axis:JoyAxis,direction:float)->void:
 if InputMap.has_action(action): return
 InputMap.add_action(action)
 var key:=InputEventKey.new()
 key.keycode=code
 InputMap.action_add_event(action,key)
 var stick:=InputEventJoypadMotion.new()
 if action in COMBAT_INPUTS or action in [&"atlas_in",&"atlas_out"]: stick.device=ANY_JOYPAD
 stick.axis=axis
 stick.axis_value=direction
 InputMap.action_add_event(action,stick)

func bind_equipment_button(action:StringName,button:JoyButton,code:Key=KEY_NONE)->void:
 if InputMap.has_action(action): return
 InputMap.add_action(action)
 if code!=KEY_NONE:
  var key:=InputEventKey.new()
  key.keycode=code
  InputMap.action_add_event(action,key)
 var event:=InputEventJoypadButton.new()
 if action in COMBAT_INPUTS or action in [TOGGLE_GAIT,&"practice_kill",&"practice_form",&"practice_next",&"target_lock",&"target_next"]:
  event.device=ANY_JOYPAD
 event.button_index=button
 InputMap.action_add_event(action,event)

func _init()->void:
 bind_equipment_button(TOGGLE_GAIT,JOY_BUTTON_LEFT_STICK,KEY_SHIFT)
 bind_equipment_button(&"creator_view",JOY_BUTTON_LEFT_STICK,KEY_Z)
 bind_equipment_button(&"creator_hair_view",JOY_BUTTON_RIGHT_STICK,KEY_H)
 bind_equipment_button(&"creator_previous",JOY_BUTTON_B,KEY_Q)
 bind_equipment_button(&"creator_next",JOY_BUTTON_A,KEY_E)

func _bind_combat_controls()->void:
 if not InputMap.has_action(&"jump"):
  _bind_preview(&"jump",KEY_SPACE,JOY_AXIS_LEFT_Y,-1.)
  for code:Key in [KEY_W,KEY_UP]:
   var jump_key:=InputEventKey.new()
   jump_key.keycode=code
   InputMap.action_add_event(&"jump",jump_key)
 _bind_preview(&"light_attack",KEY_J,JOY_AXIS_TRIGGER_LEFT,1.)
 _bind_preview(&"heavy_attack",KEY_K,JOY_AXIS_TRIGGER_RIGHT,1.)
 bind_equipment_button(&"parry",JOY_BUTTON_LEFT_SHOULDER,KEY_F)
 bind_equipment_button(&"dodge_roll",JOY_BUTTON_B,KEY_CTRL)
 bind_equipment_button(&"interact",JOY_BUTTON_A,KEY_E)
 bind_equipment_button(&"practice_kill",JOY_BUTTON_Y,KEY_O)
 bind_equipment_button(&"practice_form",JOY_BUTTON_X,KEY_Y)
 bind_equipment_button(&"practice_next",JOY_BUTTON_DPAD_DOWN,KEY_T)
 bind_equipment_button(&"target_lock",JOY_BUTTON_RIGHT_STICK,KEY_L)
 bind_equipment_button(&"target_next",JOY_BUTTON_RIGHT_SHOULDER,KEY_TAB)
 bind_equipment_button(&"use_flask",JOY_BUTTON_DPAD_UP,KEY_Q)
 _bind_direction(&"move_left",KEY_A,KEY_LEFT,JOY_BUTTON_DPAD_LEFT,-1.0)
 _bind_direction(&"move_right",KEY_D,KEY_RIGHT,JOY_BUTTON_DPAD_RIGHT,1.0)

func _ready() -> void:
 prepare_combo()
 refresh_practice_groups()
 set_process(false)
 WeatherWheel.bind_keys()
 _bind_preview(&"atlas_in",KEY_PLUS,JOY_AXIS_TRIGGER_RIGHT,1.)
 _bind_preview(&"atlas_out",KEY_MINUS,JOY_AXIS_TRIGGER_LEFT,1.)
 _bind_preview(&"action_wheel",KEY_V,JOY_AXIS_RIGHT_Y,-1.)
 bind_equipment_button(&"wait_until_night",JOY_BUTTON_RIGHT_SHOULDER,KEY_5)
 bind_equipment_button(&"wait_until_dawn",JOY_BUTTON_LEFT_SHOULDER,KEY_1)
 _bind_combat_controls()
 bind_equipment_button(&"bag_prev",JOY_BUTTON_LEFT_SHOULDER,KEY_Q)
 bind_equipment_button(&"bag_next",JOY_BUTTON_RIGHT_SHOULDER,KEY_E)
 bind_equipment_button(&"store_prev",JOY_BUTTON_LEFT_SHOULDER,KEY_A)
 bind_equipment_button(&"store_next",JOY_BUTTON_RIGHT_SHOULDER,KEY_D)
 bind_equipment_button(&"filter_prev",JOY_BUTTON_X,KEY_Z)
 bind_equipment_button(&"filter_next",JOY_BUTTON_Y,KEY_X)
 bind_equipment_button(&"bag_toggle",JOY_BUTTON_BACK,KEY_I)
 bind_equipment_button(&"equipment_confirm",JOY_BUTTON_A,KEY_E)
 bind_equipment_button(&"equipment_cancel",JOY_BUTTON_B)
 _bind_preview(&"preview_in",KEY_EQUAL,JOY_AXIS_RIGHT_X,1.)
 _bind_preview(&"preview_out",KEY_MINUS,JOY_AXIS_RIGHT_X,-1.)
 _bind_preview(&"preview_up",KEY_PAGEUP,JOY_AXIS_RIGHT_Y,-1.)
 _bind_preview(&"preview_down",KEY_PAGEDOWN,JOY_AXIS_RIGHT_Y,1.)
 if not InputMap.has_action(&"creator_color"):
  InputMap.add_action(&"creator_color")
  var color_key:=InputEventKey.new()
  color_key.keycode=KEY_SPACE
  InputMap.action_add_event(&"creator_color",color_key)
  var color_pad:=InputEventJoypadButton.new()
  color_pad.button_index=JOY_BUTTON_Y
  InputMap.action_add_event(&"creator_color",color_pad)
 if not InputMap.has_action(&"creator_outfit"):
  InputMap.add_action(&"creator_outfit")
  var outfit_key:=InputEventKey.new()
  outfit_key.keycode=KEY_V
  InputMap.action_add_event(&"creator_outfit",outfit_key)
  var outfit_pad:=InputEventJoypadButton.new()
  outfit_pad.button_index=JOY_BUTTON_LEFT_SHOULDER
  InputMap.action_add_event(&"creator_outfit",outfit_pad)
 if not InputMap.has_action(&"rotate_creator"):
  InputMap.add_action(&"rotate_creator")
  var turn_key:=InputEventKey.new()
  turn_key.keycode=KEY_R
  InputMap.action_add_event(&"rotate_creator",turn_key)
  var turn_pad:=InputEventJoypadButton.new()
  turn_pad.button_index=JOY_BUTTON_RIGHT_SHOULDER
  InputMap.action_add_event(&"rotate_creator",turn_pad)
 bind_equipment_button(&"pause_game",JOY_BUTTON_START,KEY_ESCAPE)
 if not InputMap.has_action(&"move_down"):
  _bind_preview(&"move_down",KEY_S,JOY_AXIS_LEFT_Y,1.)
  for binding:InputEvent in InputMap.action_get_events(&"ui_down"):
   if not InputMap.action_has_event(&"move_down",binding):
    InputMap.action_add_event(&"move_down",binding)
 var window:Window=get_window()
 if DisplayServer.get_name()!="headless" and window.mode==Window.MODE_WINDOWED and not window.is_embedded() and window.size==Vector2i(1280,720):
  var available:Rect2i=DisplayServer.screen_get_usable_rect(window.current_screen)
  var units:int=clampi(floori(minf(available.size.x/16.0,available.size.y/9.0)*0.95),80,240)
  window.size=Vector2i(16,9)*units
  window.position=available.get_center()-window.size/2
 Engine.physics_ticks_per_second=120
 if profile: upgrade(profile.look)
 if draft:
  upgrade(draft.look)
  if baseline: upgrade(baseline)
  for snapshot: Dictionary in previous_looks: upgrade(snapshot.look)
 test_mode = "--verify" in OS.get_cmdline_user_args()
 if not test_mode and SaveSlot.migrate()!=OK:
  test_mode=true
  OS.alert(tr("No se pudieron importar las partidas. Los originales siguen intactos."),ProjectSettings.get_setting("application/config/name"))
  get_tree().quit(1)
  return
 save_index=clampi(get_tree().get_meta(&"save_index",0),0,SaveSlot.PATHS.size()-1)
 var starting_new:bool=get_tree().has_meta(&"new_game")
 if starting_new:
  get_tree().remove_meta(&"new_game")
 elif not test_mode: restore()
 select_starting_hero()
 realm.build(0)
 spawn()
 realm.prepare(self)
 if not _resume_position() and realm.home!="0/0":
  realm.travel(self,int(realm.home.get_slice("/",0)),int(realm.home.get_slice("/",1)),true)
 elif resume_state.is_empty() and not is_mfu():
  life=maxi(1,roundi(max_life*.01))
 resume_state.clear()
 # Al cargar, los habitantes y las estatuas ya están presentes.
 realm.world_entry=realm.soul_clock-realm.FORM_SECONDS
 realm.hero_entry=realm.world_entry
 _watch_dev_environment()
 if test_mode:
  call_deferred("verify")

var resume_state:Dictionary={}

func _resume_position()->bool:
 var region:Variant=resume_state.get("region")
 var offset:Variant=resume_state.get("offset")
 if region is int and region>=0 and region<realm.world.size() and (offset is float or offset is int):
  var at:float=realm.world[region].origin+offset
  if is_finite(at) and at>=realm.limits.x and at<=realm.limits.y and realm.area_at(at)==region:
   realm.bind_district(self,region)
   x=at
   if region==0: realm.refuge_map(self)
   side=-1 if resume_state.get("side",1)==-1 else 1
   life=clampi(int(resume_state.get("life",max_life)),1,max_life)
   drinks=int(resume_state.get("drinks",drink_capacity))
   energy=clampf(float(resume_state.get("energy",energy)),0.0,effect(4))
   day_offset=fposmod(float(resume_state.get("minute",DAY_START)),DAY_LENGTH)-DAY_START
   cam=Vector2(x+side*0.9,camera_height()+camera_ground(x))
   realm.update_window(self)
   realm.guide(x)
   if tile: timers.notice=0.0
   return true
 resume_state.clear()
 return false

func save_progress() -> Error:
 if test_mode: return OK
 var cfg := ConfigFile.new()
 for key: String in ["hero","weather","owned","outfit","female","profile"]:
  cfg.set_value(SaveSlot.SECTION,key,get(key))
 cfg.set_value(SaveSlot.SECTION,"souls",earned_souls())
 cfg.set_value(SaveSlot.SECTION,"collected_creatures",collected_creatures.keys())
 cfg.set_value(SaveSlot.SECTION,"viewed_creatures",viewed_creatures.keys())
 cfg.set_value(SaveSlot.SECTION,"ranks",ranks)
 cfg.set_value(SaveSlot.SECTION,"blessings",equipped_blessings)
 cfg.set_value(SaveSlot.SECTION,"realm",realm.state())
 cfg.set_value(SaveSlot.SECTION,"practice_id",practice_id)
 if life>0 and not realm.world.is_empty():
  var region:int=realm.area_at(x)
  cfg.set_value(SaveSlot.SECTION,"resume",{"region":region,"offset":x-realm.world[region].origin,
   "side":side,"life":_life,"drinks":_drinks,"energy":energy,"minute":_world_minutes()})
 cfg.set_value(SaveSlot.SECTION,"saved_at",Time.get_unix_time_from_system())
 var path:String=SaveSlot.PATHS[save_index]
 var result:Error=cfg.save(path+".tmp")
 if result!=OK: return result
 return DirAccess.rename_absolute(path+".tmp",path)

func restore() -> bool:
 var cfg := ConfigFile.new()
 if not SaveSlot.read(cfg,save_index): return false
 soul_flights.clear()
 for key: String in ["hero","souls","weather","owned","outfit","female","profile"]:
  set(key,cfg.get_value(SaveSlot.SECTION,key,get(key)))
 collected_creatures.clear()
 var known:Variant=cfg.get_value(SaveSlot.SECTION,"collected_creatures",[])
 if known is Array:
  for id:Variant in known:
   if id is int and id>=0 and id<CREATURES.size(): collected_creatures[id]=true
 viewed_creatures.clear()
 dev_viewed_creatures.clear()
 var viewed:Variant=cfg.get_value(SaveSlot.SECTION,"viewed_creatures",[])
 if viewed is Array:
  for id:Variant in viewed:
   if id is int and collected_creatures.has(id): viewed_creatures[id]=true
 restore_ranks(cfg)
 restore_blessings(cfg)
 realm.read(cfg)
 var rival:Variant=cfg.get_value(SaveSlot.SECTION,"practice_id",DEFAULT_PRACTICE_ID)
 practice_id=rival if rival is int and rival>=0 and rival<CREATURES.size() else DEFAULT_PRACTICE_ID
 var saved:Variant=cfg.get_value(SaveSlot.SECTION,"resume",{})
 if saved is Dictionary: resume_state=saved
 return true

var night_look:Array=[]
var default_look:Array=BASE_LOOK.duplicate()

func select_starting_hero()->void:
 hero=0
 if profile:
  female=upgrade(profile.look)[0]==1
  prepare_female(profile)
 else:
  female=true
  var saved_arm:int=outfit.get("0/arm",BASE_LOOK[INITIAL_WEAPON_INDEX])
  default_look[INITIAL_WEAPON_INDEX]=saved_arm if saved_arm>=0 and saved_arm<ARMS.size() else BASE_LOOK[INITIAL_WEAPON_INDEX]
  var base:Array=default_look.duplicate()
  base[0]=1
  night_look=design_look(2,base)

func restore_ranks(cfg:ConfigFile)->void:
 ranks.fill(0)
 if not cfg.has_section_key(SaveSlot.SECTION,"ranks"):
  if souls<=0: souls=START_SOULS
 else:
  var data:Variant=cfg.get_value(SaveSlot.SECTION,"ranks")
  if data is PackedInt32Array:
   for i:int in range(mini(data.size(),ranks.size())):
    ranks[i]=clampi(data[i],0,STAT_CAP)
 max_life=effect(0)

var focus_enemy:Dictionary={}
var lock_blend:float=0.
var lock_offset:float=0.

func select_target(cycle:bool=false)->void:
 var previous:Dictionary=focus_enemy
 var best:float=LOCK_RANGE
 var chosen:Dictionary={}
 var after:bool=false
 for e:Dictionary in foes:
  if is_same(e,previous):
   after=true
   continue
  var distance:float=absf(e.x-x)
  if e.hp<=0 or e.tile!=tile or distance>=LOCK_RANGE or (e.has("arena") and not in_combat_area(e)): continue
  if cycle:
   if chosen.is_empty() or after: chosen=e
   if after: break
  elif distance<best:
   best=distance
   chosen=e
 if cycle and chosen.is_empty() and not previous.is_empty(): return
 focus_enemy=chosen
 lock_blend=0.

func toggle_target(cycle:bool=false)->void:
 var previous:=focus_enemy
 if focus_enemy.is_empty():
  select_target()
 elif cycle:
  select_target(true)
 else:
  focus_enemy={}
 if not is_same(previous,focus_enemy): combat_sound.emit(&"tick",.85 if focus_enemy.is_empty() else 1.15)

func target_lock(dt:float)->void:
 if focus_enemy.is_empty(): return
 if focus_enemy.hp<=0 or focus_enemy.tile!=tile or absf(focus_enemy.x-x)>LOCK_RANGE+.5 or (focus_enemy.has("arena") and not in_combat_area(focus_enemy)):
  focus_enemy={}
  return
 lock_blend=minf(1.,lock_blend+dt*5.)
 if not parrying() and remaining("attack")+remaining("dash")==0:
  if not in_combat_area(focus_enemy):
   if moving: side=moving
  elif absf(focus_enemy.x-x)>.05:
   side=1 if focus_enemy.x>x else -1

# La orden puede llegar antes de actualizar la orientación o justo al salir
# de una rodada. Elegir el perfil al arrancar, nunca en mitad del golpe.
func face_action()->void:
 if not focus_enemy.is_empty() and focus_enemy.hp>0 and focus_enemy.tile==tile and in_combat_area(focus_enemy):
  var delta_x:float=focus_enemy.x-x
  if absf(delta_x)>.05 and absf(delta_x)<=LOCK_RANGE+.5:
   side=1 if delta_x>0. else -1
   return
 var axis:=direction()
 if axis!=0: side=axis

func refill_drinks()->void:
 _drinks=drink_capacity

func recover_souls(amount:int,at:float)->void:
 # El depósito se acredita al interactuar. El vuelo no debe sumarlo de nuevo al guardar.
 _souls+=amount
 var source:=Vector2(at,STATUE_SOUL_HEIGHT)
 var flight:=SoulFlight.new(source,1.0 if x>=at else -1.0,0)
 flight.recovery=true
 soul_flights.append(flight)
 combat_sound.emit(&"soul",1.0)

func drink()->void:
 if drinks>0 and action_ready():
  if not dev_max_potions: _drinks-=1
  timers.heal=0.94
  timers.armed=0
  timers.buffer=0
  energy=minf(effect(4),energy+item(hero,1)*8)
  timers.sip=0.64
  combat_sound.emit(&"potion",1.)

const ASH_SECONDS:=[1.5,1.8,2.1,2.5,2.9,3.4,4.1,5.0,
 1.52, 1.77, 2.03, 2.44, 2.86, 3.04, 3.28, 3.59, 4.12, 4.8,
 2.48]
const BOSS_ASH_SECONDS:float=11.
const RESPAWN_DELAY:=0.12
const ARRIVAL_SECONDS:=0.75

static func ash_duration(foe:Dictionary)->float:
 return BOSS_ASH_SECONDS if is_boss(foe) else ASH_SECONDS[foe.kind]

static func ash_progress(foe:Dictionary)->float:
 return clampf(1.-(foe.fade-RESPAWN_DELAY)/ash_duration(foe),0.,1.)
const FOE_REACH:=1.85
const FOE_APPROACH_MARGIN: float = 0.22
const Tactics=preload("res://scripts/rival_tactics.gd")
const HomunculusMind=preload("res://scripts/homunculus_mind.gd")
const Repertoire=preload("res://scripts/rival_repertoire.gd")
const RivalMind=preload("res://scripts/rival_mind.gd")
const Gait=preload("res://scripts/rival_gait.gd")
const CLAW_START:=.655
const CLAW_END:=.9

func add_minion(kind:int,loc:int,start:float)->void:
 var hp:int=ENEMY_HP[kind]
 foes.append({"x":start,"base":start,"tile":loc,"kind":kind,"form":0,"move":Tactics.PRIMARY[kind*3],
  "wind":.65,"active":.2,"recovery":.6,"mark":start,"missed":false,"evaded":false,"hp":hp,"max":hp,
  "side":-1,"cool":0.16,"clock":0.0,"stun":0.0,"guard":0.0,"break_flash":0.,"opened":0.0,"last":-1,"flash":0.0,
  "fade":0.0,"arrival":ARRIVAL_SECONDS,"spent":false,"lunge":0.0,"lift":0.0,"step":0,"stride":0.0,
  "motion":0.0,"drive":0.,"lag":float(hp),"dazed":0.,"rest":0.,"brace":0.,"recoil":0.,
  "echo":0.,"retort":false,"history":{},"read":Tactics.Read.new(),"fence":0.,"fence_cd":0.,"bait":0.,"origin":start,
  "volley":0,"last_cast":0,"velocity":0.,"run":0.,"flight":0.,"climb":0.,"plant":0.})

# El Refugio tiene una zona segura al este del patio. Las salas que
# proporcionan sus propios límites no heredan ese umbral ni sus paredes.
func add_creature(id:int,loc:int,start:float,arena:Vector2=Vector2.ZERO)->void:
 assert(id>=0 and id<CREATURES.size())
 add_minion(id/3,loc,start)
 var foe:Dictionary=foes.back()
 foe.form=id%3
 # Sólo el Devorador recibe la reserva de vida de la forma principal.
 if id in [Tactics.ELDER_WOLF,Tactics.SPINNER,13,14]:
  foe.max=96 if id==Tactics.ELDER_WOLF else (21 if id==Tactics.SPINNER else 28)
  foe.hp=foe.max
  foe.lag=float(foe.max)
 foe.move=Tactics.PRIMARY[id]
 if arena!=Vector2.ZERO:
  assert(arena.x<arena.y and start>=arena.x and start<=arena.y)
  foe.arena=arena

# Dejar sitio para el cuerpo en la pared sin agotar el paso del ataque.
static func pursuit_bounds(e:Dictionary)->Vector2:
 if e.has("arena"): return e.arena
 if Tactics.impact_rhythm(creature_id(e),e.get("warden",false)):
  # La guardia del Carcelero ya reserva el espacio del primer apoyo.
  var inset:float=creature_gap(e)
  if creature_id(e)!=Tactics.JAILER: inset+=FOE_APPROACH_MARGIN
  return Vector2(PRACTICE_ENTRANCE+inset,PRACTICE_EXIT-inset)
 return Vector2(PRACTICE_ENTRANCE+1.6,PRACTICE_EAST)

func in_combat_area(e:Dictionary)->bool:
 if not e.has("arena"): return x>=PRACTICE_ENTRANCE and x<PRACTICE_EXIT
 var arena:Vector2=e.arena
 return x>=arena.x and x<=arena.y

func defeat_rival()->void:
 if focus_enemy.is_empty() or focus_enemy.hp<=0 or focus_enemy.tile!=tile: return
 if absf(focus_enemy.x-x)>LOCK_RANGE+.5: return
 for foe:Dictionary in foes:
  if is_same(foe,focus_enemy):
   foe.arrival=0.
   strike(foe,foe.hp)
   return

func next_rival(change_form:bool=false)->void:
 if foes.is_empty() or foes[0].tile!=tile or foes[0].has("arena"): return
 var old:Dictionary=foes[0]
 var kind:int=old.kind if change_form else (old.kind+1)%ENEMY.size()
 set_rival(kind*3+(old.form+int(change_form))%practice_count(kind))

func set_rival(id:int)->void:
 impacts.clear()
 var old:Dictionary=foes[0]
 timers.counter=0.
 clear_combat_queue()
 timers.precision=0.
 timers.perfect=0.
 timers.hits=0.
 timers.chain=0.
 timers.beat=0.
 hits=0
 duel.connected=false
 duel.target={}
 var locked:bool=is_same(old,focus_enemy)
 foes.pop_front()
 practice_id=id
 add_creature(practice_id,tile,old.base)
 foes.push_front(foes.pop_back())
 if not realm.world.is_empty():
  realm.world[0].foes[0]=foes[0]
  realm.population[0]=foes[0]
 foes[0].x=old.x
 foes[0].side=1 if x>old.x else -1
 if locked:
  focus_enemy=foes[0]
  lock_blend=0.0
 notify("%s  ·  %s"%[tr(CREATURES[practice_id][0]),rank_for(id)])

func spawn()->void:
 resident_facing.clear()
 var respawning:bool=death_time>0.
 death_time=0.
 death_focus=0
 death_confirmed=false
 realm.hero_entry=realm.soul_clock
 mfu_jump_rate=1.0
 vault_flash_pending=false
 cancel_vault()
 after_stand=&""
 impacts.clear()
 souls=earned_souls()
 soul_flights.clear()
 duel=Duel.new()
 combo=0
 strong=false
 seated=false
 camp_target=""
 axe_out=false
 rest_time=0.0
 settle()
 panel=""
 tile=0
 x=-1.53
 y=0.0
 vy=0
 side=1
 unit=REFUGE_UNIT
 cam=Vector2(x+0.9,y+camera_height())
 camera_lead=0.65
 lock_offset=camera_lead
 grounded=true
 energy=effect(4)
 refill_stamina()
 life=max_life
 refill_drinks()
 guarding=false
 hits=0
 timers.clear()
 impact_source={}
 reset_combo_motion()
 charge_held=false
 charge_ratio=0.
 jump_pending=false
 second_jump_ready=false
 fx.clear()
 focus_enemy={}
 foes.clear()
 add_creature(practice_id,0,PRACTICE_WEST)
 if not realm.world.is_empty():
  realm.world[0].foes[0]=foes[0]
  realm.population[0]=foes[0]
  realm.active_cell=-999
 if not respawning:
  notify(tr("E   Salir al valle       ·       M   Mapa       ·       Tab   Mundo"))

func remaining(key:String)->float:
 return timers.get(key,0.0)

func notify(text:String)->void:
 status=text
 timers.notice=1.8

const CAYN_SLOT:int=0
const CAYN_SPEAKER:int=5
const EVA_SLOT: int = 1

func resident_visible(slot: int)->bool:
 return slot==CAYN_SLOT or (slot==EVA_SLOT and hero!=EVA_SLOT)

func words(id:int)->Array:
 if id==5:
  return ["Al otro lado del puente hay una campana. De niños la tocábamos para avisar de que volvíamos a casa.", "¿Quién la toca ahora?", "¿Me acompañas?", "Ayer oí dos golpes. Mi hermana era la única que llamaba así.", "Claro. Déjame ir delante esta vez."]
 return Book.VOICES[str(id)]

func person()->int:
 if tile or (grounded and y>0.0): return 0
 var nearest:float=1.49
 var speaker_id:int=0
 for i:int in range(PEOPLE.size()):
  if not resident_visible(i): continue
  var distance:float=absf(x-PEOPLE[i])
  if distance<nearest:
   nearest=distance
   speaker_id=CAYN_SPEAKER if i==CAYN_SLOT else FORMS[i]
 return speaker_id

func hint()->String:
 if not tile and grounded and person(): return ""
 if remaining("notice")>0: return status
 return ""

func menu(kind:String,heading:String,body:String,choices:Array)->void:
 panel=kind
 focus=0
 title=heading
 line=body
 options=choices
 boxes.clear()

func transform_into(id:int)->void:
 realm.hero_entry=realm.soul_clock
 after_stand=&""
 duel=Duel.new()
 axe_out=false
 rest_time=0.0
 settle()
 if person():
  x=-1.53
  side=1
 hero=id
 panel=""
 timers.clear()
 impact_source={}
 reset_combo_motion()
 charge_held=false
 charge_ratio=0.
 jump_pending=false
 second_jump_ready=false
 cancel_vault()
 moving=0
 guarding=false
 focus_enemy={}
 pulse(x,y+1,Color.AQUAMARINE)
 notify("Ahora juegas como "+hero_name(hero))
 combat_sound.emit(&"heal",.8)

func conversation(id:int)->void:
 var slot:int=CAYN_SLOT if id==CAYN_SPEAKER else FORMS.find(id)
 if slot==CAYN_SLOT or slot==EVA_SLOT:
  var left:bool=x<PEOPLE[slot] or (is_equal_approx(x,PEOPLE[slot]) and side>0)
  resident_facing[slot]=-1 if left else 1
 talker=id
 speaker=id
 var q:Array=words(id)
 if id==5 and hero==0:
  menu("chat",NAMES[id],q[0],[q[1],q[2],"Despedirme"])
  return
 menu("chat",NAMES[id],q[0],[q[1],q[2],"Volver a ser "+hero_name(0) if id==5 or FORMS[hero]==id else "Convertirme en "+NAMES[id]])

const CAMP_X:float=Realm.CAMP_X
const LADDER_X:float=-2.25
const PLATFORM_HEIGHT:float=3.35
const PLATFORM_HALF_WIDTH:float=1.85
const DROP_PREP:float=.10
const DROP_RECOVERY:float=.50

func tap_down()->void:
 if not playing_beta() or not action_ready() or support_height()==0. or charge_held or remaining("stand")>0.:
  timers.erase("down_tap")
  return
 if remaining("down_tap")==0.:
  timers.down_tap=.30
  return
 timers.erase("down_tap")
 settle()
 rest_time=0.
 timers.platform_drop=DROP_PREP+1.
 timers.erase("mfu_dash_pose")
 timers.erase("landing_grace")
 second_jump_ready=false

func near_ladder()->bool:
 return tile==0 and grounded and absf(x-LADDER_X)<=0.50

func support_height()->float:
 if tile==0 and y>=PLATFORM_HEIGHT and absf(x-LADDER_X)<=PLATFORM_HALF_WIDTH:
  return PLATFORM_HEIGHT
 return 0.0

const CAMP_REACH:float=2.24
var seated:bool=false
var camp_target:String=""
var seat_x:float=0.

func near_fire()->bool:
 if tile or y>0.0: return false
 var distance:float=absf(x-CAMP_X)
 if not grounded or x<CAMP_X-Realm.CAMP_LEFT_REACH or x>CAMP_X+CAMP_REACH: return false
 for i:int in range(PEOPLE.size()):
  if not resident_visible(i): continue
  if absf(x-PEOPLE[i])<minf(distance,1.49): return false
 return true

func sit_at_camp(key:String,statue_x:float)->void:
 var fire:float=statue_x+Realm.WOOD_OFFSET
 seat_x=fire+Realm.SEAT_DISTANCE
 camp_target=key
 focus_enemy={}
 guarding=false
 run_blend=0.
 rest_time=0.
 moving=0
 settle()
 timers.erase("mfu_brake")
 timers.erase("mfu_turn")
 timers.erase("turn_grace")
 timers.erase("mfu_turn_repeat")
 if absf(x-seat_x)<.001: finish_camp_walk()

func finish_camp_walk()->void:
 x=seat_x
 side=-1
 moving=0
 settle()
 seated=true
 realm.home=camp_target
 camp_target=""
 camp_menu()
 save_camp()

func save_camp()->void:
 if not test_mode:
  camp_saved.emit(save_progress())

var camp_rest:Tween

var atlas_flight:float=0.
var warp_light:float=0.

func _start_camp_rest()->void:
 _begin_fade("")

func start_map_travel(key:String)->void:
 if camp_rest: return
 realm.map_notice=""
 _begin_fade(key)

func _begin_fade(destination:String)->void:
 var overlay:CanvasLayer=CanvasLayer.new()
 overlay.name="CampRest" if destination.is_empty() else "MapTravel"
 overlay.layer=100
 add_child(overlay)
 var veil:ColorRect=ColorRect.new()
 veil.name="Fade"
 veil.color=Color.BLACK
 veil.modulate.a=0.0
 overlay.add_child(veil)
 veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 camp_rest=create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
 if not destination.is_empty():
  camp_rest.tween_property(self,"atlas_flight",1.,.82).set_trans(Tween.TRANS_LINEAR)
  camp_rest.tween_callback(_close_travel_map)
  camp_rest.tween_property(self,"warp_light",1.,1.22).set_trans(Tween.TRANS_LINEAR)
  camp_rest.parallel().tween_property(veil,"modulate:a",1.,.26).set_delay(.96)
  camp_rest.tween_callback(_arrive_at_fire.bind(destination))
  camp_rest.tween_interval(.32)
  camp_rest.tween_property(self,"warp_light",0.,1.25).set_trans(Tween.TRANS_LINEAR)
  camp_rest.parallel()
 else:
  camp_rest.tween_property(veil,"modulate:a",1.0,0.8)
  camp_rest.tween_callback(_apply_camp_rest)
  camp_rest.tween_interval(0.9)
 camp_rest.tween_property(veil,"modulate:a",0.0,1.1 if destination.is_empty() else .31)
 camp_rest.tween_callback(overlay.queue_free)
 camp_rest.finished.connect(func()->void: camp_rest=null)

func _close_travel_map()->void:
 panel=""
 if pause_stage.atlas_retained:
  camp_rest.pause()
  pause_stage.atlas_closed.connect(camp_rest.play,CONNECT_ONE_SHOT)

func _arrive_at_fire(destination:String)->void:
 atlas_flight=0.
 realm.warp(self,destination)
 # El velo del viaje ya cubre la aparición. Evitar un segundo fundido al reanudar.
 realm.arrival=3.1
 realm.hero_entry=realm.soul_clock-realm.FORM_SECONDS

func _apply_camp_rest()->void:
 day_offset=fposmod(day_offset+6.0*60.0,DAY_LENGTH)
 realm.rest_world(self)
 resident_facing.clear()
 life=max_life
 energy=effect(4)
 refill_stamina()
 refill_drinks()
 vitals.demo=-1.
 combat_sound.emit(&"heal",1.)
 line=tr("Vida, energía y frascos restaurados")

func camp_menu()->void:
 menu("camp",realm.nearest(x).get("label","Hoguera") if tile else tr("Hoguera del refugio"),"",[tr("Descansar"),tr("Subir de nivel"),tr("Esperar hasta…"),tr("Levantarse")])

func interact()->void:
 if not action_ready() or charge_held or not camp_target.is_empty(): return
 if near_ladder():
  settle()
  x=LADDER_X
  y=0.0 if y>0.0 else PLATFORM_HEIGHT
  vy=0.0
  return
 if not tile and y>0.0: return
 if realm.interact(self): return
 if near_fire():
  if remaining("attack")+remaining("dash")+remaining("heal")+remaining("flinch")+remaining("draw")+remaining("broken")>0: return
  timers.land=0.
  timers.riposte=0.
  timers.guard_raise=0.
  timers.buffer=0.
  sit_at_camp("0/0",CAMP_X)
  return
 if person(): conversation(person())
 elif x>=Atlas.WEST_EDGE and x< -5:
  var before:=x
  var framing:Vector2=cam
  var zoom:float=unit
  spawn()
  x=before
  cam=framing
  unit=zoom
  side=1 if foes[0].x>x else -1
  notify("Práctica reiniciada")

const WeatherWheel=preload("res://scripts/weather_wheel.gd")
var wheel_map:bool=false
var wheel_inventory:int=-1
var wheel_axis_held:bool=false
var quick_settings:bool=false
var weather_stick:=Vector2.ZERO

func open_wheel(index:int=0)->void:
 weather_stick=Vector2.ZERO
 menu("wheel",realm.data[0] if tile else tr("Refugio"),"",[
  tr("Inventario"),tr("Editar personaje") if profile else tr("Crear personaje"),
  tr("Libro de criaturas"),Settings.sound_label(),tr("Cambiar clima"),
  tr("Cambiar hora"),tr("Accesos rápidos"),tr("Mapa")])
 focus=index

func open_shortcuts(index:int=0)->void:
 menu("shortcuts",tr("Accesos rápidos"),"",[tr("Pasivas"),tr("Bendiciones"),tr("Atributos"),tr("Ajustes")])
 focus=index

func open_weather()->void:
 weather_stick=Vector2.ZERO
 menu("weather",realm.data[0] if tile else tr("Refugio"),"",CLIMATES.duplicate())
 focus=weather

var pause_active:bool=false
var previous_time_scale:float=1.0

func _sync_pause()->void:
 var paused:bool=not world_running()
 if paused==pause_active: return
 pause_active=paused
 if paused:
  previous_time_scale=Engine.time_scale
 # TIME también anima la iluminación del escenario.
 Engine.time_scale=0.0 if paused else previous_time_scale
 pause_stage.set_process(not paused)
 pause_stage.ui.instant=paused
 set_process(paused)
 var mode:ProcessMode=PROCESS_MODE_DISABLED if paused else PROCESS_MODE_INHERIT
 get_node("CombatAudio").process_mode=mode
 get_node("RefugeMusic").process_mode=mode
 if paused:
  pause_stage.hud_face.hide()
  pause_stage.queue_redraw()

func _process(_delta:float)->void:
 if pause_active:
  pause_stage.advance_menu(pause_stage.OPEN_SECONDS)

@onready var pause_stage:Node=$Stage

func _exit_tree()->void:
 if pause_active: Engine.time_scale=previous_time_scale

func pause_game()->void:
 after_stand=&""
 timers.erase("landing_jump")
 if jump_pending and playing_beta():
  timers.buffer=0.0
 jump_pending=false
 menu("pause",realm.data[0] if tile else tr("Refugio"),"",[tr("Continuar"),tr("Ajustes"),tr("Volver a la pantalla de título")])

func _lemon_hot_reload()->void:
 bind_equipment_button(&"creator_view",JOY_BUTTON_LEFT_STICK,KEY_Z)
 prepare_female(profile)
 if panel=="creator":
  prepare_female(draft)
  restore_visible_page()
 _bind_combat_controls()
 realm.refresh_west(self)
 realm.refresh_encounters(self)
 prepare_combo()
 _watch_dev_environment()
 refresh_practice_groups()
 max_life=effect(0)
 _life=mini(_life,max_life)
 energy=minf(energy,effect(4))
 pause_stage=get_node("Stage")
 _sync_pause()
 # Las partidas abiertas antes del cambio solo tenían Start en esta acción.
 var bindings:Array[InputEvent]=InputMap.action_get_events(&"pause_game")
 if bindings.size()==1 and bindings[0] is InputEventJoypadButton and bindings[0].button_index==JOY_BUTTON_START:
  var escape:=InputEventKey.new()
  escape.keycode=KEY_ESCAPE
  InputMap.action_add_event(&"pause_game",escape)
 WeatherWheel.bind_keys()
 _bind_preview(&"action_wheel",KEY_V,JOY_AXIS_RIGHT_Y,-1.)
 if panel=="settings":
  menu("settings",tr("Ajustes"),"",[Settings.sound_label()])
 elif panel=="pause" and options.size()!=3:
  var previous:int=focus
  pause_game()
  focus=clampi(previous-5,0,2)
 elif panel=="wheel": open_wheel(focus)
 elif panel=="shortcuts": open_shortcuts(focus)

func return_to_title()->void:
 var tree:SceneTree=get_tree()
 tree.set_meta(&"return_to_title",true)
 if tree.change_scene_to_file("res://scenes/Intro.tscn")!=OK:
  tree.remove_meta(&"return_to_title")
  line=tr("No se pudo abrir la pantalla de título.")

func close_pause_panel()->void:
 if panel=="settings":
  if quick_settings: open_shortcuts(3)
  else:
   pause_game()
   focus=1
  return
 if panel=="shortcuts":
  open_wheel(6)
  return
 if panel=="day_phase" and not seated:
  open_wheel(5)
  return
 if panel=="weather":
  open_wheel(4)
  return
 if panel=="bestiary":
  open_wheel(2)
  return
 if panel in ["inventory","camp_stats"]: set_bag_page(0)
 if panel=="inventory" and wheel_inventory>=0:
  if wheel_inventory==0: open_wheel()
  else: open_shortcuts(wheel_inventory-1)
  wheel_inventory=-1
  return
 if seated:
  if panel=="camp":
   seated=false
   panel=""
  else:
   var previous_panel:String=panel
   camp_menu()
   focus=2 if previous_panel=="day_phase" else 1
  return
 panel=""

var answer:=0
func choose(n:int)->void:
 if camp_rest: return
 if n<0 or n>=options.size(): return
 match panel:
  "visit": realm.visit(self,n)
  "weather":
   weather=n
   panel=""
  "inventory":
   slot=inventory_slots[n]
   var variant_id:=equipment_ids[n]
   if variant_id!=0 and not owned.has(stock(variant_id)): return
   equip_entry(variant_id)
   combat_sound.emit(&"equip",1.)
   shop(slot,true)
  "shop":
   var entry:int=equipment_ids[n]
   var price:=cost(entry)
   if not pay(price):
    line="Te faltan %d."%(price-souls)
    return
   owned[stock(entry)]=true
   combat_sound.emit(&"coin" if price>0 else &"equip",1.)
   equip_entry(entry)
   shop(slot)
   focus=n
   line="Ya es tuyo. Que te traiga de vuelta."
  "chat":
   if n==2:
    if talker==5 and hero==0: panel=""; return
    transform_into(0 if talker==5 or FORMS[hero]==talker else FORMS.find(talker))
    return
   answer=n
   speaker=0
   menu("reply",hero_name(hero),options[n],["Continuar"])
  "reply":
   speaker=talker
   menu("answer",NAMES[talker],words(talker)[3+answer],["Otra pregunta","Nos vemos en el refugio."])
  "answer":
   if n==0: conversation(talker)
   else: panel=""
  "camp":
   match n:
    0:
     _start_camp_rest()
    1:
     menu("camp_stats",tr("Atributos"),"",[])
     set_bag_page(BagPage.ATTRIBUTES)
    2: open_day_menu()
    3: close_pause_panel()
  "pause":
   if n==0: panel=""
   elif n==1:
    quick_settings=false
    menu("settings",tr("Ajustes"),"",[Settings.sound_label()])
   elif n==2: return_to_title.call_deferred()
  "shortcuts":
   if n==3:
    quick_settings=true
    menu("settings",tr("Ajustes"),"",[Settings.sound_label()])
   else:
    wheel_inventory=n+1
    shop(slot,true)
    set_bag_page(wheel_inventory)
  "wheel":
   if n==0:
    wheel_inventory=0
    shop(slot,true)
   elif n==1: edit_profile()
   elif n==2:
    book_rank=""
    book_matches.clear()
    filter_focused=false
    folio=creature_id(foes[0]) if not foes.is_empty() else 0
    menu("bestiary",tr("Libro de criaturas"),"",[])
   elif n==3:
    if test_mode: AudioServer.set_bus_mute(0,not AudioServer.is_bus_mute(0))
    elif Settings.toggle_sound()!=OK: line=tr("No se pudieron guardar los ajustes.")
    options[n]=Settings.sound_label()
   elif n==4: open_weather()
   elif n==5: open_day_menu()
   elif n==6: open_shortcuts()
   elif n==7:
    wheel_map=true
    realm.open_map(self,false)
  "settings":
   if test_mode: AudioServer.set_bus_mute(0,not AudioServer.is_bus_mute(0))
   else: line=tr("No se pudieron guardar los ajustes.") if Settings.toggle_sound()!=OK else ""
   options[0]=Settings.sound_label()
  "day_phase":
   day_offset=PHASE_HOURS[n]*60.0-DAY_START-elapsed/SECONDS_PER_WORLD_MINUTE
   if seated: close_pause_panel()
   else: panel=""

func open_day_menu()->void:
 var labels:Array[String]=[]
 for i:int in range(DAY_PHASES.size()):
  labels.append("%02d:00   ·   %s"%[PHASE_HOURS[i],tr(DAY_PHASES[i])])
 menu("day_phase",tr("El paso del tiempo"),"",labels)
 focus=day_phase()

static func store_tab(j:int)->Rect2:
 return Rect2(112+j*120,22,116,48)

static func store_direction(event:InputEvent)->int:
 if event.is_action_pressed(&"store_prev"): return -1
 if event.is_action_pressed(&"store_next"): return 1
 if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
  if bag_key(-1).has_point(event.position): return -1
  if bag_key(1).has_point(event.position): return 1
 return 0

static func store_pager(direction:int)->Rect2:
 return Rect2(331 if direction<0 else 458,177,44,40)

func combat_press(event:InputEvent,action:StringName)->bool:
 return event.is_action_pressed(action) and (not event is InputEventJoypadMotion or Input.is_action_just_pressed_by_event(action,event))

func interrupt_rest()->void:
 if rest_time>=MFU_REST_DELAY and playing_beta():
  var seated_fraction: float = clampf((rest_time-MFU_REST_DELAY)*24.0/15.0,0.0,1.0)
  reversing_rest=seated_fraction<1.0
  timers.stand=MFU_STAND_SECONDS*seated_fraction
 rest_time=0.0

func second_jump_in_reach()->bool:
 return vy>=0.0 or jump_peak-y<jump_peak*SECOND_JUMP_FALL_LIMIT

func perform_action(action: StringName)->void:
 if remaining("platform_drop")>0.: return
 if statue_flight()!=null: return
 if remaining("stand")>0.0:
  if after_stand==&"": after_stand=action
  return
 match action:
  &"jump":
   if combo_attack():
    cancel_light()
    if combo_attack() and grounded and cancel_delay()<=PARRY_BUFFER:
     timers.buffer=0.
     timers.parry_buffer=0.
     duel.queued_beat=false
     timers.jump_buffer=PARRY_BUFFER
     return
   if grounded and playing_beta() and remaining("land")>0.0:
    timers.landing_jump=remaining("land")
   elif action_ready():
    jump_pending=true
    if playing_beta() and remaining("landing_grace")==0.0:
     timers.mfu_crouch=MFU_CROUCH_SECONDS
    second_jump_ready=jump_slot>=0
    timers.erase("second_jump")
   elif jump_slot>=0 and second_jump_ready and second_jump_in_reach() and (jump_pending or (not grounded and action_ready(false,true))):
    second_jump_ready=false
    timers.second_jump=MFU_CROUCH_SECONDS+0.20
  &"light_attack": request_attack(false)
  &"heavy_attack": request_attack(true)
  &"parry": request_parry()
  &"dodge_roll":
   dodge_roll()
   if grounded and not jump_pending and remaining("dash")==0.0 and (dev_infinite_roll or (stamina>=ROLL_COST and not exhausted)):
    var window:float=maxf(RAPID_PRESS_GAP,remaining("land"))
    if remaining("dash_cd")<=window: timers.roll_buffer=window
  &"use_flask": drink()
  &"interact": interact()
  &"dash": dodge_roll(true)

const SETTINGS_BACK:=Rect2(58,826,142,56)

const PRACTICE_CENTER:=Vector2(558,443)
const PRACTICE_COLUMNS:=5
const PRACTICE_BACK:=Rect2(105,799,230,62)
const PRACTICE_SWITCH:=Rect2(645,799,310,62)
const PRACTICE_APPLY:=Rect2(1130,799,300,62)
var practice_form:int=-1

static func practice_count(kind:int)->int:
 return mini(3,CREATURES.size()-kind*3)

static func practice_slot(index:int)->Rect2:
 return Rect2(86+index%PRACTICE_COLUMNS*192,143+index/PRACTICE_COLUMNS*151,178,139)

var practice_groups:Array[PackedInt32Array]=[]

func refresh_practice_groups()->void:
 practice_groups.clear()
 for rank:String in RANKS+[BOSS_RANK]:
  var members:PackedInt32Array=PackedInt32Array()
  for id:int in CREATURES.size():
   if rank_for(id)==rank: members.append(id)
  if not members.is_empty(): practice_groups.append(members)
 if panel=="practice": focus_practice_rival(practice_form>=0)

func focus_practice_rival(wheel:bool)->void:
 for index:int in practice_groups.size():
  var variant:int=practice_groups[index].find(practice_id)
  if variant<0: continue
  focus=index
  practice_form=variant if wheel else -1
  return

func practice_selection()->int:
 return practice_groups[focus][maxi(0,practice_form)]

func practice_angle()->float:
 return TAU/practice_groups[focus].size()

func practice_hit(point:Vector2)->int:
 if practice_form<0:
  for i:int in practice_groups.size():
   if practice_slot(i).has_point(point): return i
  return -1
 var offset:Vector2=point-PRACTICE_CENTER
 if offset.length()<116. or offset.length()>290.: return -1
 return posmod(roundi(Vector2.UP.angle_to(offset)/practice_angle()),practice_groups[focus].size())

func practice_switch()->void:
 weather_stick=Vector2.ZERO
 if practice_form>=0: practice_form=-1
 else: practice_form=maxi(0,practice_groups[focus].find(practice_id))

func practice_apply()->void:
 panel=""
 set_rival(practice_selection())
 if test_mode or not is_inside_tree(): return
 var result:Error=save_practice_choice(SaveSlot.source(save_index))
 if result!=OK: push_warning("practice_id: "+error_string(result))

# Conservar el último descanso y su fecha. La primera hoguera crea la ranura.
func save_practice_choice(path:String)->Error:
 if not FileAccess.file_exists(path): return OK
 var cfg:=ConfigFile.new()
 var result:Error=cfg.load(path)
 if result!=OK: return result
 var section:String=SaveSlot.SECTION if cfg.has_section(SaveSlot.SECTION) else SaveSlot.legacy_folder().to_lower()
 if not cfg.has_section(section): return ERR_FILE_CORRUPT
 cfg.set_value(section,"practice_id",practice_id)
 result=cfg.save(path+".tmp")
 if result!=OK: return result
 return DirAccess.rename_absolute(path+".tmp",path)

func practice_move(step:int)->void:
 if practice_form>=0:
  practice_form=posmod(practice_form+step,practice_groups[focus].size())
 elif absi(step)==PRACTICE_COLUMNS:
  var column:int=focus%PRACTICE_COLUMNS
  var rows:int=1+(practice_groups.size()-1-column)/PRACTICE_COLUMNS
  focus=column+posmod(focus/PRACTICE_COLUMNS+signi(step),rows)*PRACTICE_COLUMNS
 else:
  focus=posmod(focus+step,practice_groups.size())

func practice_input(event:InputEvent)->void:
 if event is InputEventMouse:
  var index:int=practice_hit(event.position)
  if event is InputEventMouseMotion or (event.pressed and event.button_index==MOUSE_BUTTON_LEFT):
   if index>=0:
    if practice_form<0: focus=index
    else: practice_form=index
   if event is InputEventMouseMotion: return
   if PRACTICE_BACK.has_point(event.position): panel=""
   elif PRACTICE_SWITCH.has_point(event.position): practice_switch()
   elif index>=0 or PRACTICE_APPLY.has_point(event.position): practice_apply()
  elif event.pressed:
   match event.button_index:
    MOUSE_BUTTON_RIGHT: panel=""
    MOUSE_BUTTON_WHEEL_UP: practice_move(-1)
    MOUSE_BUTTON_WHEEL_DOWN: practice_move(1)
  return
 if event is InputEventJoypadMotion and practice_form>=0:
  if event.axis==JOY_AXIS_LEFT_X: weather_stick.x=event.axis_value
  elif event.axis==JOY_AXIS_LEFT_Y: weather_stick.y=event.axis_value
  else: return
  if weather_stick.length()>.65:
   practice_form=posmod(roundi(Vector2.UP.angle_to(weather_stick)/practice_angle()),practice_groups[focus].size())
  return
 if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"equipment_cancel") or event.is_action_pressed(&"pause_game"):
  panel=""
 elif event.is_action_pressed(&"practice_form"):
  practice_switch()
 elif event.is_action_pressed(&"practice_next") and practice_form>=0 and not event.is_action_pressed(&"ui_down"):
  practice_switch()
 elif event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"equipment_confirm"):
  practice_apply()
 else:
  for i:int in 4:
   if combat_press(event,WeatherWheel.DIRECTIONS[i]) or combat_press(event,WeatherWheel.WHEEL_KEYS[i]):
    var stride:int=PRACTICE_COLUMNS if practice_form<0 and i%2==0 else 1
    practice_move(-stride if i==0 or i==3 else stride)
    return

func death_input(event:InputEvent)->void:
 if death_confirmed or death_time<2.58: return
 if event is InputEventMouseMotion or event is InputEventMouseButton:
  for index:int in DEATH_ROWS.size():
   if DEATH_ROWS[index].has_point(event.position):
    death_focus=index
    death_confirmed=event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT
    return
 elif event.is_action_pressed(&"ui_up"):
  death_focus=0
 elif event.is_action_pressed(&"ui_down"):
  death_focus=1
 elif event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"equipment_confirm"):
  death_confirmed=true

func _unhandled_input(event:InputEvent)->void:
 if not panel.is_empty() or event.is_action_pressed(&"pause_game"): timers.erase("down_tap")
 if life<=0 and panel.is_empty():
  death_input(event)
  get_viewport().set_input_as_handled()
  return
 if camp_rest or not camp_target.is_empty(): return
 if panel=="practice":
  practice_input(event)
  get_viewport().set_input_as_handled()
  return
 if panel in ["weather","wheel"]:
  if WeatherWheel.handle(self,event): get_viewport().set_input_as_handled()
  return
 if panel=="settings":
  if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and SETTINGS_BACK.has_point(event.position):
   close_pause_panel()
   get_viewport().set_input_as_handled()
   return
  if event.is_action_pressed(&"ui_down"): focus=(focus+1)%options.size()
  elif event.is_action_pressed(&"ui_up"): focus=posmod(focus-1,options.size())
  elif event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"equipment_confirm"): choose(focus)
  elif event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"equipment_cancel") or event.is_action_pressed(&"pause_game"): close_pause_panel()
  else: return
  get_viewport().set_input_as_handled()
  return
 if panel.is_empty() and statue_flight()!=null and not event.is_action_pressed(&"pause_game"): return
 if panel.is_empty():
  if rest_time>0.0 and playing_beta():
   for action: StringName in [&"move_left",&"move_right",TOGGLE_GAIT,&"interact",&"target_lock",&"target_next"]:
    if event.is_action_pressed(action):
     interrupt_rest()
     break
  if event is InputEventKey: using_pad=false
  elif event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value)>.5):
   using_pad=true
  if combat_press(event,&"move_down"):
   tap_down()
   get_viewport().set_input_as_handled()
   return
  for action:StringName in COMBAT_INPUTS:
   if not combat_press(event,action): continue
   interrupt_rest()
   get_viewport().set_input_as_handled()
   if action not in [&"light_attack",&"heavy_attack"] and not accept_combat_press() and not (action in [&"dodge_roll",&"parry"] and incoming_strike()): return
   # Una pulsación ofensiva no descarta la salida defensiva ya reservada.
   if action not in [&"light_attack",&"heavy_attack"]:
    timers.erase("roll_buffer")
    timers.erase("jump_buffer")
   perform_action(action)
   return
 if panel.is_empty() and event.is_action_pressed(&"practice_kill"):
  defeat_rival()
  get_viewport().set_input_as_handled()
  return
 if panel=="bestiary":
  var slot:int=book_slot(folio)
  if event.is_action_pressed(&"ui_left") or event.is_action_pressed(&"ui_right"):
   var step:int=-1 if event.is_action_pressed(&"ui_left") else 1
   if filter_focused: cycle_book_rank(step)
   else: _select_folio(slot+step)
  elif event.is_action_pressed(&"ui_up"):
   if filter_focused: filter_focused=false
   elif slot%BOOK_PAGE>=BOOK_COLUMNS: _select_folio(slot-BOOK_COLUMNS)
  elif event.is_action_pressed(&"ui_down"):
   if slot%BOOK_PAGE+BOOK_COLUMNS>=BOOK_PAGE or slot+BOOK_COLUMNS>=book_count():
    filter_focused=true
   else: _select_folio(slot+BOOK_COLUMNS)
  elif filter_focused and event.is_action_pressed(&"ui_accept"): filter_focused=false
  elif event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause_game"): close_pause_panel()
  else: return
  get_viewport().set_input_as_handled()
  return
 if not tile and panel.is_empty() and (event.is_action_pressed(&"practice_next") or event.is_action_pressed(&"practice_form")):
  if foes.is_empty() or foes[0].tile!=tile or foes[0].has("arena"): return
  menu("practice",tr("Rival de entrenamiento"),"",[])
  focus_practice_rival(event.is_action_pressed(&"practice_form"))
  weather_stick=Vector2.ZERO
  get_viewport().set_input_as_handled()
  return
 if panel.is_empty() and (event.is_action_pressed(&"target_lock") or event.is_action_pressed(&"target_next")):
  toggle_target(event.is_action_pressed(&"target_next"))
  get_viewport().set_input_as_handled()
  return
 if panel.is_empty() and event.is_action_pressed(&"interact"):
  perform_action(&"interact")
  get_viewport().set_input_as_handled()
  return
 if panel=="creator" and typing:
  name_input(event)
  get_viewport().set_input_as_handled()
  return
 if panel=="creator" and not typing and event.is_action_pressed(&"creator_outfit") and not get_node("Stage").skin_dialog:
  bare_preview=not bare_preview
  get_viewport().set_input_as_handled()
  return
 if panel=="creator" and not typing and event.is_action_pressed(&"rotate_creator") and not get_node("Stage").skin_dialog:
  rotate_preview()
  get_viewport().set_input_as_handled()
  return
 if panel.is_empty() and event.is_action_pressed(&"pause_game"):
  pause_game()
  get_viewport().set_input_as_handled()
  return
 if event is InputEventJoypadButton and panel=="creator" and not get_node("Stage").skin_dialog:
  if event.is_action_pressed(&"ui_left"): adjust_feature(-1)
  elif event.is_action_pressed(&"ui_right"): adjust_feature(1)
  elif event.is_action_pressed(&"ui_up"): move_creator_row(-1)
  elif event.is_action_pressed(&"ui_down"): move_creator_row(1)
  elif event.is_action_pressed(&"ui_accept"): creator_step(1,true)
  elif event.is_action_pressed(&"ui_cancel"): creator_step(-1)
  elif event.is_action_pressed(&"pause_game"): creator_step(1,true)
  else: return
  get_viewport().set_input_as_handled()
  return
 if panel=="inventory" and bag_page!=0: return
 if panel=="shop":
  var direction:int=store_direction(event)
  if direction:
   move_equipment(direction,0)
   get_viewport().set_input_as_handled()
   return
 if event is InputEventJoypadButton and panel in ["inventory","shop"]:
  if event.is_action_pressed(&"ui_left"): move_equipment(-1,0)
  elif event.is_action_pressed(&"ui_right"): move_equipment(1,0)
  elif event.is_action_pressed(&"ui_up"): move_equipment(0,-1)
  elif event.is_action_pressed(&"ui_down"): move_equipment(0,1)
  elif event.is_action_pressed(&"equipment_confirm"): choose(focus)
  elif event.is_action_pressed(&"equipment_cancel"): close_pause_panel()
  else: return
  get_viewport().set_input_as_handled()
  return
 if panel=="day_phase":
  var handled:bool=true
  if event.is_action_pressed(&"wait_until_night"): choose(PHASE_HOURS.size()-1)
  elif event.is_action_pressed(&"wait_until_dawn"): choose(0)
  elif event.is_action_pressed(&"ui_right"): focus=PHASE_HOURS.size()-1
  elif event.is_action_pressed(&"ui_left"): focus=0
  else: handled=false
  if handled:
   get_viewport().set_input_as_handled()
   return
 if panel.is_empty() and event.is_action_pressed(&"action_wheel"):
  if event is InputEventJoypadMotion:
   if wheel_axis_held: return
   wheel_axis_held=true
  open_wheel()
  get_viewport().set_input_as_handled()
  return
 if event is InputEventJoypadButton and panel in ["pause","shortcuts","day_phase","camp","visit"]:
  if event.is_action_pressed(&"ui_down"): focus=(focus+1)%options.size()
  elif event.is_action_pressed(&"ui_up"): focus=posmod(focus-1,options.size())
  elif event.is_action_pressed(&"ui_accept") or (panel=="pause" and event.is_action_pressed(&"equipment_confirm")): choose(focus)
  elif event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause_game"): close_pause_panel()
  else: return
  get_viewport().set_input_as_handled()
  return
 if panel.is_empty() and event.is_action(TOGGLE_GAIT):
  running=event.is_pressed()
  if dash_slot>=0 and ((grounded and (hero==0 or hero==1)) or playing_beta()):
   if event.is_action_released(TOGGLE_GAIT):
    timers.run_released=remaining("run_tap")
   elif event.is_action_pressed(TOGGLE_GAIT):
    if remaining("run_released")>0.0:
     timers.run_tap=0.0
     timers.run_released=0.0
     if dash_gait_ready() and accept_combat_press(): perform_action(&"dash")
    else:
     timers.run_tap=DASH_TAP_WINDOW
  get_viewport().set_input_as_handled()

func bag_input(event:InputEvent)->bool:
 if bag_page==BagPage.BLESSINGS:
  if event is InputEventKey or event is InputEventMouseButton: using_pad=false
  elif event is InputEventJoypadButton: using_pad=true
 if not seated and (event.is_action_pressed(&"bag_prev") or event.is_action_pressed(&"bag_next")):
  set_bag_page(bag_page+(-1 if event.is_action_pressed(&"bag_prev") else 1))
  return true
 var click:bool=event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT
 if click and not seated:
  for direction:int in [-1,1]:
   if bag_key(direction).has_point(event.position):
    set_bag_page(bag_page+direction)
    return true
  for i:int in range(PAGES_BAG.size()):
   if bag_tab(i).has_point(event.position):
    set_bag_page(i)
    return true
 if bag_page==0:
  for direction:int in [-1,1]:
   var action:StringName=&"filter_prev" if direction<0 else &"filter_next"
   if event.is_action_pressed(action) or (click and bag_key(direction,true).has_point(event.position)):
    filter_bag(bag_filter+direction)
    return true
  if click:
   for i:int in range(BAG_FILTERS.size()):
    if filter_tab(i).has_point(event.position):
     filter_bag(i)
     return true
  if event is InputEventMouseMotion or click: item_hint=false
  return false
 if event.is_action_pressed(&"equipment_cancel") or event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause_game"):
  close_pause_panel()
 elif bag_page==BagPage.BLESSINGS:
  for step:int in [-1,1]:
   var binding:StringName=&"filter_prev" if step<0 else &"filter_next"
   if event.is_action_pressed(binding) or (click and blessing_key(step).has_point(event.position)):
    blessing_cursor=posmod(blessing_cursor+step,BLESSING_SLOTS.size())
    return true
  if event.is_action_pressed(&"equipment_confirm") or event.is_action_pressed(&"ui_accept") or (click and BLESSING_ACTION.has_point(event.position)):
   toggle_blessing()
  elif click:
   for i:int in BLESSING_SLOTS.size():
    if blessing_slot(i).has_point(event.position): blessing_cursor=i
   for i:int in BLESSING_COUNT:
    if blessing_card(i).has_point(event.position): selected_blessing=i
  elif event.is_action_pressed(&"ui_left") or event.is_action_pressed(&"ui_right"):
   selected_blessing=posmod(selected_blessing+(-1 if event.is_action_pressed(&"ui_left") else 1),BLESSING_COUNT)
  elif event.is_action_pressed(&"ui_up") or event.is_action_pressed(&"ui_down"):
   selected_blessing=posmod(selected_blessing+(-BLESSING_COLUMNS if event.is_action_pressed(&"ui_up") else BLESSING_COLUMNS),BLESSING_COUNT)
 elif bag_page==BagPage.PASSIVES:
  if click or event is InputEventMouseMotion:
   for i:int in range(SLOTS.size()):
    if passive_row(i).has_point(event.position): passive_cursor=i
  elif event.is_action_pressed(&"ui_up") or event.is_action_pressed(&"ui_left"):
   passive_cursor=posmod(passive_cursor-1,SLOTS.size())
  elif event.is_action_pressed(&"ui_down") or event.is_action_pressed(&"ui_right"):
   passive_cursor=posmod(passive_cursor+1,SLOTS.size())
 elif panel=="camp_stats" and seated:
  if click:
   if seated and LEVEL_BUTTON.has_point(event.position): confirm_level()
   else:
    for i:int in range(ATTRIBUTES.size()):
     if stat_row(i).has_point(event.position):
      var step:int=int(stat_step(i,1).has_point(event.position))-int(stat_step(i,-1).has_point(event.position))
      preview_rank(i,step)
      break
  elif event.is_action_pressed(&"ui_up") or event.is_action_pressed(&"ui_down"):
   preview_rank(posmod(stat_cursor+(-1 if event.is_action_pressed(&"ui_up") else 1),ATTRIBUTES.size()),0)
  elif event.is_action_pressed(&"ui_left") or event.is_action_pressed(&"ui_right"):
   preview_rank(stat_cursor,1 if event.is_action_pressed(&"ui_right") else -1)
  elif seated and (event.is_action_pressed(&"equipment_confirm") or event.is_action_pressed(&"ui_accept")):
   confirm_level()
 return true

const BESTIARY_BACK:=Rect2(64,814,176,56)

static func book_arrow(step:int)->Rect2:
 return Rect2(706 if step<0 else 894,817,60,48)

const BOOK_FILTER:=Rect2(260,814,344,56)
static var book_ranks:Array=[""]+RANKS+[BOSS_RANK]
var book_rank:String=""
var book_matches:Array[int]=[]
var filter_focused:bool=false

func book_count()->int:
 return CREATURES.size() if book_rank.is_empty() else book_matches.size()

func book_id(slot:int)->int:
 return slot if book_rank.is_empty() else book_matches[slot]

func book_slot(id:int)->int:
 return id if book_rank.is_empty() else book_matches.find(id)

func cycle_book_rank(step:int)->void:
 filter_focused=true
 var choice:int=book_ranks.find(book_rank)
 for attempt:int in range(book_ranks.size()):
  choice=wrapi(choice+step,0,book_ranks.size())
  book_rank=book_ranks[choice]
  book_matches.clear()
  if book_rank.is_empty(): return
  for id:int in range(CREATURES.size()):
   if rank_for(id)==book_rank: book_matches.append(id)
  if not book_matches.is_empty():
   folio=book_matches[0]
   return

func _select_folio(index:int)->void:
 if index>=0 and index<book_count(): folio=book_id(index)

func turn_folio(step:int)->void:
 _select_folio((book_slot(folio)/BOOK_PAGE+step)*BOOK_PAGE)

static func creature_slot(id:int)->Rect2:
 return Rect2(71+150*(id%BOOK_COLUMNS),191+200*int((id%BOOK_PAGE)/BOOK_COLUMNS),134,134)

func _input(event:InputEvent)->void:
 if life<=0 and panel.is_empty():
  return
 if camp_rest or not camp_target.is_empty():
  get_viewport().set_input_as_handled()
  return
 if wheel_axis_held and event is InputEventJoypadMotion and event.is_action_released(&"action_wheel"):
  wheel_axis_held=false
 if panel in ["pause","wheel","shortcuts","weather","settings","practice","creator"]:
  if event is InputEventKey or event is InputEventMouseButton: using_pad=false
  elif event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value)>.65): using_pad=true
 if panel=="settings" and not (event is InputEventMouseMotion or event is InputEventMouseButton): return
 if panel in ["weather","wheel","practice"] and not (event is InputEventKey and event.keycode==KEY_F11): return
 if panel=="shop" and event.is_pressed():
  if event is InputEventKey or event is InputEventMouseButton: using_pad=false
  elif event is InputEventJoypadButton: using_pad=true
  if store_direction(event): return
 if panel=="bestiary":
  if event.is_action_pressed(&"bag_prev") or event.is_action_pressed(&"bag_next"):
   turn_folio(-1 if event.is_action_pressed(&"bag_prev") else 1)
   get_viewport().set_input_as_handled()
   return
  if event is InputEventMouseMotion or event is InputEventMouseButton:
   var click:bool=event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT
   if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
    var direction:int=-1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1
    if BOOK_FILTER.has_point(event.position): cycle_book_rank(direction)
    else: turn_folio(direction)
   elif click and BOOK_FILTER.has_point(event.position):
    cycle_book_rank(-1 if event.position.x<BOOK_FILTER.get_center().x else 1)
   elif click and BESTIARY_BACK.has_point(event.position):
    close_pause_panel()
   elif click or event is InputEventMouseMotion:
    var first:int=book_slot(folio)/BOOK_PAGE*BOOK_PAGE
    if click:
     for step:int in [-1,1]:
      if book_arrow(step).has_point(event.position):
       turn_folio(step)
       break
    for id:int in range(first,mini(first+BOOK_PAGE,book_count())):
     if creature_slot(id).has_point(event.position):
      filter_focused=false
      folio=book_id(id)
      break
   get_viewport().set_input_as_handled()
  if not (event is InputEventKey and event.keycode==KEY_F11): return
 if (panel.is_empty() or panel=="inventory") and event.is_action_pressed(&"bag_toggle"):
  if statue_flight()!=null: return
  if panel.is_empty():
   wheel_inventory=-1
   shop(slot,true)
  else: close_pause_panel()
  get_viewport().set_input_as_handled()
  return
 if panel in ["inventory","camp_stats"] and bag_input(event):
  get_viewport().set_input_as_handled()
  return
 if panel=="map":
  if wheel_map and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"equipment_cancel")):
   wheel_map=false
   open_wheel(7)
   get_viewport().set_input_as_handled()
   return
  if event is InputEventMouse:
   event=event.xformed_by(Transform2D(0.0,-atlas_offset()))
  if not realm.map_input(self,event) and atlas.handle(event,x): panel=""
  get_viewport().set_input_as_handled()
  return
 if panel=="creator":
  if not typing:
   creator_input(event)
   if typing or panel=="wheel": get_viewport().set_input_as_handled()
  return
 if event is InputEventMouseMotion or event is InputEventMouseButton:
  if panel.is_empty(): return
  if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
   var step:int=1 if event.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1
   if panel=="shop" and equipment_ids.size()>SHOP_ROWS:
    focus=posmod(focus+step*SHOP_ROWS,equipment_ids.size())
    return
   if panel=="inventory" and bag_page==0 and bag_indices.size()>BAG_CAPACITY:
    var row:int=clampi(bag_scroll+step,0,last_bag_scroll())
    if row!=bag_scroll:
     bag_scroll=row
     var index:int=bag_indices.find(focus)+step*BAG_COLUMNS
     focus=bag_indices[clampi(index,0,bag_indices.size()-1)]
     boxes.clear()
    return
  var pos:Vector2=event.position if panel in ["day_phase","shop","inventory"] else get_viewport().get_mouse_position()
  if panel=="shop" and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
   if equipment_ids.size()>SHOP_ROWS:
    for direction:int in [-1,1]:
     if store_pager(direction).has_point(pos):
      focus=posmod(focus+direction*SHOP_ROWS,equipment_ids.size())
      return
   for j:int in range(SLOTS.size()):
    if store_tab(j).has_point(pos):
     shop(j)
     return
  for i:int in range(boxes.size()):
   if boxes[i].has_point(pos):
    if panel=="inventory": item_hint=true
    focus=i
    if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT: choose(i)
    return
 if not event is InputEventKey or not event.pressed or event.echo: return
 var key:int=event.keycode
 if key==KEY_F11:
  DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
  return
 if panel!="":
  if event.is_action_pressed(&"pause_game") or event.is_action_pressed(&"wheel_back"):
   close_pause_panel()
   get_viewport().set_input_as_handled()
  elif panel=="shop" and hero==0 and profile.is_empty() and key==KEY_B:
   female=not female
  elif panel=="inventory" and key in [KEY_A,KEY_D]:
   move_equipment(1 if key==KEY_D else -1,0)
  elif panel=="inventory" and key in [KEY_LEFT,KEY_RIGHT]:
   move_equipment(1 if key==KEY_RIGHT else -1,0)
  elif panel=="inventory" and key in [KEY_UP,KEY_DOWN]:
   move_equipment(0,1 if key==KEY_DOWN else -1)
  elif panel=="shop" and key in [KEY_LEFT,KEY_RIGHT]:
   focus=posmod(focus+(1 if key==KEY_RIGHT else -1),options.size())
  elif key==KEY_DOWN: focus=(focus+1)%options.size()
  elif key==KEY_UP: focus=posmod(focus-1,options.size())
  elif key in [KEY_SPACE,KEY_ENTER,KEY_E]:
   get_viewport().set_input_as_handled()
   choose(focus)
  elif panel!="inventory" and key>=KEY_1 and key<=KEY_4:
   var first:int=focus-focus%SHOP_ROWS if panel=="shop" else 0
   choose(first+key-KEY_1)
  return
 if statue_flight()!=null: return
 if key in [KEY_H,KEY_E] and not action_ready(): return
 match key:
  KEY_F6: vitals.toggle_preview()
  KEY_M:
   wheel_map=false
   realm.open_map(self,false)
  KEY_C:
   if accept_combat_press(): toggle_axe()
  KEY_H:
   transform_into((hero+1)%FORMS.size())

const ROLL_SECONDS:=0.44
const MFU_ROLL_SECONDS:float=0.48
const MFU_ROLL_RISE_SECONDS:float=0.075
const MFU_DASH_SECONDS:float=0.17
const MFU_DASH_ANIMATION_SECONDS:float=0.30
const ROLL_INVULNERABILITY:=.20
const PERFECT_ROLL_WINDOW:=.11
const ROLL_DISTANCE:=3.2
var roll_clearance:float=0.0

static func roll_curve(t:float)->float:
 return smoothstep(0.,.92,t)

func roll_duration(eva_dash: bool)->float:
 if not playing_beta(): return ROLL_SECONDS
 return MFU_DASH_SECONDS if eva_dash else MFU_ROLL_SECONDS

func roll_progress()->float:
 return 1.-clampf(remaining("dash")/roll_duration(remaining("eva_dash")>0.0),0.,1.)

func dash_gait_ready()->bool:
 if dash_slot<0: return false
 if not grounded: return playing_beta()
 if not playing_beta() or (stride_visible() and run_blend<0.5 and pace*direction()>0.0): return true
 # El contacto corta el trote. Permitir la salida en ambas direcciones desde parado.
 if charge_held: return false
 for foe: Dictionary in foes:
  if solid_foe(foe) and absf(foe.x-x)<=creature_gap(foe)+FOE_APPROACH_MARGIN+0.000001:
   return true
 return false

func incoming_strike()->bool:
 for foe:Dictionary in foes:
  if foe.tile!=tile or foe.hp<=0 or foe.arrival>0. or foe.stun>0. or foe.spent: continue
  if foe.clock<=0. or foe.clock>CLAW_END or absf(foe.x-x)>=LOCK_RANGE or not in_combat_area(foe): continue
  if foe.wind*(1.-foe.clock/CLAW_START)<=Duel.WARNING: return true
 return false

func dodge_roll(eva_dash: bool = false)->void:
 if eva_dash and not dash_gait_ready(): return
 if not grounded and not eva_dash: return
 var cost: float = EVA_DASH_COST if eva_dash else ROLL_COST
 if not grounded: cost=MFU_AIR_DASH_COST
 if remaining("dash_cd")>0. or (not dev_infinite_roll and (stamina<cost or exhausted)): return
 cancel_light(not eva_dash and remaining("attack")>0. and incoming_strike())
 if action_ready(false,eva_dash):
  timers.erase("roll_buffer")
  timers.parry_buffer=0.
  var duration: float = roll_duration(eva_dash)
  var recovery_base:float=0.55 if playing_beta() and not eva_dash else ROLL_SECONDS
  if not dev_infinite_roll:
   stamina-=cost
   exhausted=stamina<=0.
   timers.stamina_delay=recovery_base+.35
  timers.guard_raise=0
  timers.riposte=0
  timers.parry=0
  if direction(): side=direction()
  # Medir el rival antes de desactivar el contacto durante la esquiva.
  roll_clearance=0.0
  if not eva_dash:
   var nearest:float=INF
   for foe:Dictionary in foes:
    var ahead:float=(foe.x-x)*side
    if ahead<0.0 or ahead>=nearest or not solid_foe(foe): continue
    var gap:float=creature_gap(foe)
    if ahead<=gap+FOE_APPROACH_MARGIN+0.000001:
     nearest=ahead
     roll_clearance=ahead+gap
  timers.dash=duration
  timers.eva_dash=duration if eva_dash else 0.0
  if not grounded: vy=0.0
  if eva_dash and playing_beta(): timers.mfu_dash_pose=MFU_DASH_ANIMATION_SECONDS
  timers.armed=0
  timers.buffer=0
  timers.dash_cd=recovery_base+.12
  timers.attack=0
  timers.chain=0.
  timers.inv=maxf(remaining("inv"),ROLL_INVULNERABILITY)
  combat_sound.emit(&"roll",1.)

func direction()->int:
 if not camp_target.is_empty(): return int(signf(seat_x-x))
 if statue_flight()!=null: return 0
 if not panel.is_empty(): return 0
 if test_mode: return auto_move
 return int(Input.is_action_pressed(&"move_right"))-int(Input.is_action_pressed(&"move_left"))

func spend(cost:int)->bool:
 if remaining("flinch")>0 or energy<cost or remaining("broken")>0 or remaining("heal")>0: return false
 energy-=cost
 timers.rest_energy=0.52
 return true

func combat_arm()->int:
 if hero!=0: return -1
 if profile: return profile.look[INITIAL_WEAPON_INDEX]
 if outfit.has("0/arm"): return default_look[INITIAL_WEAPON_INDEX]
 return night_look[INITIAL_WEAPON_INDEX] if female and not night_look.is_empty() else -1

func combat_scale()->float:
 var look:Array=profile.look if profile else (night_look if not night_look.is_empty() else default_look)
 return look[13]/175.

# Fijar la altura al tomar impulso. Si el blanco salta o rueda después,
# la hoja conserva el gesto elegido y no corrige su trayectoria en el aire.
func low_cut_weight()->float:
 var nearest:float=duel.reach+duel.drive
 var weight:float=0.
 var size:float=combat_scale()
 var contact:float=2.06 if duel.cut==Duel.Cut.ECLIPSE else 1.94
 for e:Dictionary in foes:
  if e.tile!=tile or e.hp<=0 or e.arrival>0. or not in_combat_area(e): continue
  var ahead:float=(e.x-x)*side
  if ahead<=0.: continue
  var feet:float=height_above_foe(e)-e.lift
  if absf(feet)>1.65: continue
  var surface:float=ahead-body_extent(e,side,feet)
  if surface>nearest: continue
  nearest=surface
  weight=clampf((contact-(creature_height(e)-feet)/size)/.73,0.,1.24)
 return weight

func attack(big:bool)->void:
 if not action_ready(true) or remaining("attack_recovery")>0.: return
 var response:bool=remaining("counter")>0. and not duel.target.is_empty() and duel.target.hp>0 and duel.target.tile==tile and in_combat_area(duel.target)
 var timed:bool=duel.queued_beat and remaining("chain")>0.
 var discount:int=12 if response else (5 if timed else 0)
 if not spend(attack_cost(big)-discount): return
 capture_katana_gait()
 var chain:int=combo if remaining("chain")>0. and not response else 0
 # El cuarto corte reutiliza el reloj y el coste del remate de su categoría.
 katana_fourth=chain==3 and grounded and is_mfu() and combat_arm()==KATANA_ARM
 if chain==3: chain=2 if katana_fourth else 0
 duel.begin(big,chain,response,remaining("precision")>0.,timed,combat_arm(),not grounded)
 var katana_heavy:bool=is_mfu() and duel.weapon==KATANA_ARM and duel.cut==Duel.Cut.HEAVY and grounded

 planted_katana_heavy=katana_heavy and katana_action_gait>0
 if grounded:
  timers.erase("mfu_brake")
  timers.erase("mfu_turn")
  run_blend=0.
  settle()
  katana_action_gait=0
 if katana_heavy:
  duel.duration=.60
 if response: side=1 if duel.target.x>x else -1
 else: face_action()
 var distance:float=free_distance(side)
 var step:float=Duel.ADVANCE[duel.cut]

 if not planted_katana_heavy and not duel.aerial and not duel.ranged and distance<step+duel.reach-1.:
  duel.drive=clampf(distance-.12,0.,step)
 if is_mfu() and not duel.aerial and not duel.ranged: duel.low_cut=low_cut_weight()
 timers.counter=0.
 timers.perfect=0.
 timers.beat=0.
 follow_attack=hero==0 and (remaining("armed")>0.31 or (axe_out and remaining("draw")<DRAW_TIME*0.62))
 keep_katana_drawn()
 timers.draw=0
 strong=big
 charge_ratio=0.
 charge_held=big and grounded and not response and panel.is_empty() and InputMap.has_action(&"heavy_attack") and Input.is_action_pressed(&"heavy_attack")
 combo=0 if big else chain+1
 serial+=1
 linked_phase=0.
 step_velocity=0.
 timers.attack=duel.duration
 if combo_attack():
  var timing:Vector3=Combo.TIMES[duel.cut]
  duel.duration=timing.x+timing.y+timing.z
  timers.attack=duel.duration
  if is_inside_tree():
   prepare_combo()
   swing.start(duel.cut,duel.reach,side)
 if duel.ranged: combat_sound.emit(&"prepare",.18/(duel.duration*Duel.impact(big)))
 var finisher:bool=big or combo==3
 timers.chain=0. if finisher else timers.attack+.38
 if combo==3 and not katana_fourth and is_mfu() and duel.weapon==KATANA_ARM and not duel.aerial:
  timers.chain=timers.attack+.38
 if finisher and not combo_attack(): timers.attack_recovery=timers.attack+(.085 if big else .1)
 if hero==0 and not axe_out: timers.armed=timers.attack+0.63
 timers.buffer=0
 timers.parry=0
 timers.guard_raise=0
 timers.riposte=0

# Retenemos solo el reloj del golpe. El rival y los demás temporizadores siguen activos.
func advance_charge(dt:float)->float:
 if not charge_held: return 0.
 if remaining("attack")<=0. or not Input.is_action_pressed(&"heavy_attack"):
  charge_held=false
  return 0.
 var windup_left:float=remaining("attack")-duel.duration*(1.-CHARGE_POSE)
 var held:float=dt-clampf(windup_left,0.,dt)
 var until_full:float=(1.-charge_ratio)*CHARGE_SECONDS
 if held>=until_full or is_equal_approx(held,until_full):
  charge_ratio=1.
  charge_held=false
  return minf(held,until_full)
 charge_ratio+=held/CHARGE_SECONDS
 return held

func phase()->float:
 if combo_attack():
  # Conservar las claves del dibujo. El filo cruza al comenzar la fase activa.
  var t:Vector3=Combo.TIMES[duel.cut]
  var age:float=duel.duration-remaining("attack")
  if age<t.x: return Duel.impact(false)*age/t.x
  if age<t.x+t.y: return lerpf(Duel.impact(false),.51,(age-t.x)/t.y)
  return lerpf(.51,1.,(age-t.x-t.y)/t.z)
 return 1.-remaining("attack")/duel.duration

# La primera muestra activa debe enseñar el filo al contacto, aunque el
# paso de física haya cruzado varias claves. Recuperar la fase sin rebobinar.
func weapon_phase()->float:
 var progress:=phase()
 if duel.contact_phase<=0. or progress<duel.contact_phase or progress>=.69: return progress
 var delay:float=duel.contact_phase-Duel.impact(strong)
 return progress-delay*(1.-smoothstep(duel.contact_phase,.69,progress))

enum Feedback { PULSE, HEAL, HIT, HURT, PARRY, SHATTER, BLOCK, EVADE, VAULT }

func pulse(px:float,py:float,color:Color,kind:Feedback=Feedback.PULSE,value:int=0)->void:
 var label:String="" if kind==Feedback.HURT else str(value)
 if kind==Feedback.HEAL: label="+"+label
 fx.append({"p":Vector2(px,py),"age":0.0,"duration":0.86 if kind==Feedback.HEAL else (0.51 if kind==Feedback.PULSE else 0.68),
  "color":color,"kind":kind,"text":label,"value":value,"side":side,"lane":hits%2 if kind==Feedback.HIT else 0})

func collect(all:bool=false)->void:
 for i:int in range(fx.size()-1,-1,-1):
  var o:Dictionary=fx[i]
  if all or o.age>=o.duration:
   fx.remove_at(i)

# Eje en coordenadas de pantalla. Se conserva aunque el atacante se gire.
func contact_feedback(axis:Vector2,heavy:bool,peak:float)->void:
 var event:Dictionary=fx.back()
 event.axis=axis.normalized()
 event.heavy=heavy
 event.kick=peak

func hurt(amount:int,axis:Vector2=Vector2.ZERO,heavy:bool=false)->void:
 if life<=0 or (not tile and absf(x-CAMP_X)<1.25): return
 interrupt_rest()
 after_stand=&""
 guarding=false
 clear_combat_queue()
 timers.precision=0.
 var damage:int=clampi(amount,0,life)
 if not dev_max_life: _life-=damage
 vitals.impact()
 timers.sip=0
 timers.heal=0
 timers.parry=0
 timers.guard_raise=0
 timers.riposte=0
 # Cada ataque ya se consume al conectar. Solo el equipo protege del siguiente.
 timers.inv=item(hero,5)*0.045
 timers.flinch=0.32
 timers.armed=0
 timers.counter=0.
 timers.perfect=0.
 timers.chain=0.
 timers.hits=0.
 timers.attack=0
 reset_combo_motion()
 charge_held=false
 charge_ratio=0.
 hits=0
 if damage>0:
  if heavy: timers.freeze=maxf(remaining("freeze"),.068)
  combat_sound.emit(&"hurt",.84 if heavy else 1.)
  pulse(x,y+1,Color.SALMON,Feedback.HURT,damage)
  if axis==Vector2.ZERO: axis=Vector2(-side,.35)
  contact_feedback(axis,heavy,5.6 if heavy else 2.2)

func melee_impact(e:Dictionary)->void:
 var pause:float=.08 if combo==3 or strong else .045
 if is_mfu() and duel.weapon==KATANA_ARM and not duel.aerial:
  pause=.05 if strong or katana_fourth else .025
 e.hit_hold=pause
 if recoil_serial==serial: return
 recoil_serial=serial
 step_velocity=-side*120./100.
 if duel.aerial and not grounded: vy=minf(vy,0.0)
 timers.cut_hold=pause

func strike(e:Dictionary,damage:int,critical:bool=false,echo:bool=false)->void:
 if e.hp<=0: return
 hits=hits+1 if remaining("hits")>0 else 1
 timers.hits=1.78
 var heavy:bool=strong or combo==3 or echo
 var final_hit:bool=damage>=e.hp
 var slam:bool=heavy or critical or final_hit or (duel.aerial and not duel.ranged)
 if e.lift<.45:
  impacts.add(ImpactField.STRIKE,-1,e.x,side,.88 if slam else .46,.79 if slam else .24,slam)
 var decisive:bool=critical or final_hit
 var local_hit:bool=not echo and not duel.ranged and remaining("attack")>0.
 if local_hit:
  melee_impact(e)
  e.white_time=.025
 else: timers.freeze=maxf(remaining("freeze"),.096 if decisive else (.063 if heavy else .034))
 e.hp=maxi(0,e.hp-damage)
 e.flash=0.16
 e.hit_side=side
 e.hit_power=1.36 if critical or final_hit else (1.14 if heavy else .84)
 var height:float=creature_height(e)
 var contact:=Vector2(e.x,e.lift+height*.52)
 if duel.ranged and not echo:
  contact=duel.endpoint
 else:
  if duel.aerial and not echo:
   contact.y=clampf(height_above_foe(e)+.69,contact.y,e.lift+height*.94)
  var extent:=body_extent(e,side,contact.y-e.lift)
  contact.x-=side*minf(extent,maxf(0.,(e.x-x)*side))
  contact.y=local_height(e.x,contact.x,contact.y)
 pulse(contact.x,contact.y,Color.GOLD if heavy else Color.WHITE,Feedback.HIT,damage)
 var slope:float=-.88 if combo==2 or duel.cut==Duel.Cut.ECLIPSE else .68
 if duel.ranged or duel.cut in [Duel.Cut.LUNGE,Duel.Cut.REPLY]: slope=0.
 elif duel.aerial: slope=1.6
 var kick:float=5.2 if decisive else (4. if heavy else 2.15)
 if strong and not echo: kick+=2.6*charge_ratio*charge_ratio
 if local_hit:
  fx.back().cut_ms=Time.get_ticks_msec()
  kick=4. if heavy else 2.5
  if not duel.aerial: slope=1.25 if heavy else 0.
  if is_mfu() and duel.weapon==KATANA_ARM and not duel.aerial:
   if strong or katana_fourth:
    kick=5.1+1.5*charge_ratio
   elif combo==2:
    slope=-.88
    kick=3.
   elif combo==3:
    slope=0.
    kick=3.6
 contact_feedback(Vector2(side,slope),heavy or decisive,kick)
 if final_hit and is_boss(e):
  fx.back().boss_fall=true
 fx.back().critical=decisive
 fx.back().timed=duel.on_beat or echo
 fx.back().echo=echo
 var cue:StringName=&"crush" if critical or final_hit else (&"heavy" if heavy else &"hit")
 combat_sound.emit(&"echo" if echo else cue,1.+.022*mini(hits-1,5))
 if e.hp==0:
  combat_sound.emit(&"ash",1.)
  e.echo=0.
  e.fade=ash_duration(e)+RESPAWN_DELAY
  if tile: realm.defeated(self,e)
  timers.slow=.14
  var source:=Vector2(e.x,e.lift+height*.56)
  var drop:=SoulFlight.new(source,1. if x>=e.x else -1.,SOUL_REWARDS[e.kind])
  drop.drop_tile=e.tile
  drop.source_id=creature_id(e)
  drop.original_side=e.side
  var soul_center:Vector2=e.get("soul_center",Vector2(0.,-height*.5))
  drop.release_height=e.lift-soul_center.y
  drop.release_offset=soul_center.x
  drop.was_targeted=is_same(focus_enemy,e)
  drop.grade=GRADE[e.kind]
  drop.boss=is_boss(e)
  # earned_souls garantiza la recompensa de los jefes que no reaparecen.
  if drop.boss and drop.drop_tile>0: _collect_creature(drop.source_id)
  if drop.boss: drop.elapsed=-BOSS_ASH_SECONDS*.5
  drop.resting=true
  soul_flights.append(drop)

# El cuerpo bloquea el avance, pero las armas conservan su propio alcance.
static func creature_gap(e:Dictionary)->float:
 var id:=creature_id(e)
 if id==Tactics.JAILER: return Tactics.JAILER_GAP
 if id==Tactics.GRAVEDIGGER: return 1.55
 if id==Tactics.SPINNER: return 1.55
 if id==Tactics.GHOUL: return 1.52
 if Tactics.is_wolf(id): return 1.58*Tactics.wolf_scale(id)
 return .78*Tactics.RAT_SCALE if id==Tactics.RODENT else body_gap(e.kind)

static func body_gap(kind:int)->float:
 return .63+.21*ENEMY_HEIGHT[kind]

func solid_foe(e:Dictionary)->bool:
 return e.tile==tile and e.hp>0 and e.arrival<=0. and remaining("dash")<=0. and height_above_foe(e)-e.lift<creature_height(e)*.78

func vaulting()->bool:
 return not vault_foe.is_empty()

func vault_elapsed()->float:
 return VAULT_SECONDS-remaining("vault")

func cancel_vault()->void:
 vault_foe={}
 vault_landed=false
 timers.erase("vault")

func start_vault(e:Dictionary)->bool:
 if e.tile!=tile or e.hp<=0 or e.arrival>0.0 or remaining("dash")>0.0 or statue_flight()!=null: return false
 var height:float=creature_height(e)
 var distance:float=absf(x-e.x)/creature_gap(e)
 # Desde el borde del cuerpo solo se busca el apoyo si el personaje avanza hacia el rival.
 if distance>(1.04 if (e.x-x)*moving>0.0 else 0.55): return false
 # El hacha y el hocico ensanchan la colisión, pero el pie solo alcanza el lomo cercano.
 if creature_id(e)==Tactics.ELDER_WOLF and absf(x-e.x)>height*VAULT_SHOULDER+0.48: return false
 var clearance:float=y+realm.elevation(x)-e.lift-realm.elevation(e.x)
 # Subiendo deprisa solo se apoya si el pie llega a la cabeza. Nunca se la succiona desde arriba.
 var margin:float=VAULT_DROP if vy<MFU_JUMP_SPEED*0.5 else 0.12
 if clearance<height*0.78 or clearance>height*VAULT_CROWN+margin: return false
 vault_flash_pending=false
 vault_foe=e
 vault_start=Vector2(x,y)
 vault_landed=false
 timers.vault=VAULT_SECONDS
 return true

func advance_vault()->void:
 var e:Dictionary=vault_foe
 var height:float=creature_height(e)
 if remaining("dash")>0.0 or absf(x-e.x)>creature_gap(e)*1.6:
  cancel_vault()
  return
 var weight:float=smoothstep(0.0,VAULT_REACH_SECONDS,vault_elapsed())
 var shoulder:float=clampf(vault_start.x-e.x,-VAULT_SHOULDER*height,VAULT_SHOULDER*height)
 x=clampf(lerpf(vault_start.x,e.x+shoulder,weight),realm.limits.x,realm.limits.y)
 var crown:float=e.lift+height*VAULT_CROWN+realm.elevation(e.x)-realm.elevation(x)
 y=lerpf(vault_start.y,crown,weight)
 vy=MFU_JUMP_SPEED if playing_beta() else JUMP_SPEED
 if not vault_landed and vault_elapsed()>=VAULT_REACH_SECONDS:
  vault_landed=true
  combat_sound.emit(&"land",1.)
  fx.append({"kind":Feedback.VAULT,"target":e,"takeoff_x":vault_start.x,"p":Vector2(e.x,e.lift+height*VAULT_CROWN),"age":0.0,"duration":0.32})
 if remaining("vault")<=0.000001:
  cancel_vault()
  combat_sound.emit(&"jump",1.)

func free_distance(axis:float)->float:
 var space:float=INF
 for e:Dictionary in foes:
  var ahead:float=(e.x-x)*axis
  if ahead>0. and solid_foe(e):
   space=minf(space,maxf(0.,ahead-creature_gap(e)))
 return space

static func approach_step(space:float,dt:float)->float:
 return space*(1.-exp(-16.*dt))

func separate_foe(e:Dictionary,start_x:float,dt:float)->void:
 if not solid_foe(e): return
 var direction_x:float=1. if x>=start_x else -1.
 var gap:float=creature_gap(e)
 if (x-e.x)*direction_x>=gap: return
 # Recuperar la distancia al aterrizar o terminar una esquiva sin teletransportar.
 var current:float=absf(x-start_x)
 var spacing:float=gap if current>=gap-.01 else current+approach_step(gap-current,dt)
 var bounds:=pursuit_bounds(e)
 var west:float=bounds.x
 var east:float=bounds.y
 e.x=clampf(x-direction_x*spacing,west,east)
 if (x-e.x)*direction_x<spacing and statue_flight()==null:
  x=clampf(e.x+direction_x*spacing,realm.limits.x,realm.limits.y)

# El eje de desplazamiento está entre los pies. La parte vulnerable
# más cercana depende del perfil y de la altura que barre el arma.
static func body_extent(e:Dictionary,attack_side:float,bottom:float)->float:
 var id:=creature_id(e)
 var h:=creature_height(e)
 var facing:float=e.side
 if e.read.pivot_left>0. and Tactics.TURN_SECONDS.has(id) and e.read.pivot_left>Tactics.Read.turn_duration(id)-.5*Tactics.TURN_SECONDS[id]:
  facing=-facing
 var front:=attack_side*facing<0.
 var z:=maxf(0.,bottom/h)
 var load:=smoothstep(.38,CLAW_START,e.clock)*(1.-smoothstep(CLAW_END,1.,e.clock))
 if Tactics.is_wolf(id):
  # El hocico acaba antes del hacha. La cola y el pañuelo son decorativos.
  var body:=lerpf(.58,.28,smoothstep(.71,1.,z))
  if not front: return h*body
  var snout:=.88+.055*load if id==Tactics.WOLF else .89
  return h*maxf(body,lerpf(snout,.35,smoothstep(.53,1.,z)))
 if id==Tactics.RODENT:
  return h*(lerpf(.88+.12*load,.36,smoothstep(.55,1.,z)) if front else .55)
 if id==Tactics.THIEF:
  return h*(.39+.07*load if front else .23)
 if id==Tactics.HOMUNCULUS:
  return h*(.36+.08*load if front else .24)
 if id in [Tactics.SENTINEL,Tactics.WATCHMAN]:
  return h*(.18+.04*load if front else .15)
 return h*lerpf(.19,.13,smoothstep(.72,1.,z))

# El piso dibujado bajo cada apoyo puede tener distinta cota. Las ondas y
# marcas de suelo, en cambio, siguen la altura local de la víctima.
func local_height(origin:float,at:float,height:float)->float:
 return height if tile==0 else height+realm.elevation(origin)-realm.elevation(at)

func height_above_foe(e:Dictionary)->float:
 return local_height(x,e.x,y)

func melee_connects(e:Dictionary,predict:bool=false)->bool:
 if e.has("tumble"):
  var roll_age:float=absf(e.tumble)*FOSERO_ROLL_TIME
  if roll_age>=.14 and roll_age<.14+ROLL_INVULNERABILITY: return false
 if e.tile!=tile or not in_combat_area(e): return false
 var ahead:float=(e.x-x)*side
 var feet:float=height_above_foe(e)-e.lift
 var drop:float=duel.aerial_drop(strong) if duel.aerial else 0.
 var surface:=body_extent(e,side,feet-drop)
 # Conservar el límite trasero del corte y la caída real de cada arma.
 if ahead>0.: ahead=maxf(0.,ahead-surface)
 # Los rivales son datos de simulación, sin nodos de física. Se prueba su
 # superficie contra la forma local del arma en el mismo paso del contacto.
 if not predict and swing!=null and combo_attack(): return swing.contains_surface(ahead,feet)
 return duel.in_melee_arc(ahead,feet,creature_height(e),strong)

func aim_shot()->Dictionary:
 var distance:float=duel.reach
 var target:Dictionary={}
 for e:Dictionary in foes:
  if not in_combat_area(e): continue
  var ahead:float=(e.x-x)*side
  if ahead<0.: continue
  ahead=maxf(0.,ahead-body_extent(e,side,.52*creature_height(e)))
  if ahead>distance: continue
  # Overflying a rival removes body contact, not the line of fire.
  if duel.aerial:
   if e.tile!=tile or e.hp<=0 or e.arrival>0.: continue
  elif not solid_foe(e): continue
  target=e
  distance=ahead
 duel.endpoint=Vector2(x+side*distance,1.33 if duel.aerial else y+1.33)
 if not target.is_empty():
  duel.endpoint.y=local_height(target.x,duel.endpoint.x,target.lift+creature_height(target)*.52)
 if duel.aerial:
  var shoulder:float=1.65*(profile.look[13]/175. if profile else 1.)
  duel.aim=clampf(atan2(local_height(x,duel.endpoint.x,y+shoulder)-duel.endpoint.y,maxf(.01,distance)),-.62,1.46)
 return target

func release_shot()->void:
 if duel.released: return
 var target:=aim_shot()
 duel.released=true
 combat_sound.emit(&"shot",.9 if strong else 1.)
 if target.is_empty(): return
 resolve_cut(target,x-target.x)

func resolve_cut(e:Dictionary,dist:float)->void:
 var consecutive:bool=e.last==serial-1
 e.last=serial
 var response:bool=duel.countering() and is_same(duel.target,e)
 var back:bool=strong and e.clock>.72 and dist*e.side<-.24
 var critical:bool=response or back or e.opened>0.
 if e.fence>0.:
  var parried:bool=Tactics.parrying(e) and dist*e.side>0. and not (strong or critical or duel.ranged)
  e.fence=0.
  e.clock=0.
  if parried:
   # El desvío detiene el filo. La réplica tiene su propio aviso y se puede esquivar.
   e.retort=true
   e.cool=0.
   timers.attack=0.
   reset_combo_motion()
   timers.buffer=0.
   timers.chain=0.
   timers.beat=0.
   melee_impact(e)
   timers.flinch=.16
   timers.hits=0.
   hits=0
   pulse(e.x+e.side*.66,1.3,Color.LIGHT_BLUE,Feedback.EVADE)
   fx.back().fenced=true
   combat_sound.emit(&"block",1.14)
   return
 var braced:bool=e.brace>0. and dist*e.side>0.
 e.brace=0.
 if braced and not (strong or duel.on_beat or critical):
  # El rebote anticipa una respuesta. Se puede desviar al recuperar el arma.
  e.cool=0.
  e.retort=true
  e.guard*=.6
  melee_impact(e)
  timers.chain=0.
  hits=0
  pulse(e.x+e.side*.48,1.18,Color.LIGHT_BLUE,Feedback.BLOCK)
  contact_feedback(Vector2(side,0.),false,2.)
  fx.back().cut_ms=Time.get_ticks_msec()
  combat_sound.emit(&"block",1.)
  return
 duel.connected=true
 if not critical and not strong and not duel.ranged and not duel.aerial and combo==1:
  swing_direction=side
  timers.withdrawal=.64
 timers.beat=Duel.BEAT
 timers.rapid_press=0.
 timers.burst=0.
 var shattered:bool=false
 if critical:
  e.opened=0.
  energy=minf(effect(4),energy+14+3*arm_points().z)
  timers.rest_energy=.12
  if back: notify("Golpe por la espalda")
 elif e.dazed<=0.:
  var force:float=duel.force+(.85 if duel.on_beat else 0.)
  if strong: force*=1.+charge_ratio*.5
  if braced: force+=1.25
  shattered=Duel.pressure(e,force*(1.+guard_bonus()*.01))
  if not shattered and absf(dist)<2.6 and (e.clock==0. or (strong and e.clock<.14)):
   if strong or duel.on_beat: Duel.interrupt(e,.10)
   if consecutive and combo==2 and Duel.can_brace(e): e.brace=.66
 e.recoil=side*(.43 if strong else (.27 if combo==3 else .135))
 if duel.ranged: e.recoil*=.32
 var damage:int=Duel.POWER[duel.cut]+weapon_damage()+int(duel.on_beat)+duel.bonus_damage()
 if strong: damage+=effect(1)+roundi(charge_ratio*4.)
 elif combo==3: damage+=item(hero,4)
 if critical: damage+=4
 if response and duel.precise:
  if duel.cut==Duel.Cut.ECLIPSE:
   e.echo=.158
  else: damage+=2
 strike(e,damage,critical)
 if shattered and e.hp>0:
  pulse(e.x,creature_height(e)*.54,Color.GOLD,Feedback.SHATTER)
  if duel.ranged: timers.freeze=.082
  combat_sound.emit(&"break",1.)

func widow_destination(e:Dictionary)->float:
 var away:float=signf(e.x-x)
 var distance:float=absf(e.x-x)
 if away==0. or e.tile!=tile or e.get("veil_cd",0.)>0.: return e.x
 var bounds:=pursuit_bounds(e)
 # El destino queda fijado al empezar la recogida. Girarse permite responder.
 var pressure:bool=e.move in [Tactics.Move.BOLT,Tactics.Move.FEINT,Tactics.Move.REAP]
 if distance>=4.6 or ((pressure or distance>2.65) and side*away>0.):
  var behind:float=x-away*(2.15 if distance>=4.6 else 3.65)
  if widow_can_land(e,behind): return behind
 var spacing:float=6.75 if distance<4.6 else 2.15
 var target:float=clampf(x+away*spacing,bounds.x,bounds.y)
 if widow_can_land(e,target): return target
 # En un rincón puede cruzar al otro lado, con el mismo aviso previo.
 var escape:float=x-away*4.25
 return escape if widow_can_land(e,escape) else e.x

func widow_can_land(e:Dictionary,target:float)->bool:
 var bounds:=pursuit_bounds(e)
 if target<bounds.x or target>bounds.y or absf(target-e.x)<2.5: return false
 if e.tile!=tile or absf(target-x)<1.72 or absf(local_height(target,e.x,0.))>.35: return false
 if e.has("veil_side") and (target-x)*e.veil_side<=0.: return false
 for other:Dictionary in foes:
  if other.tile==tile and other.hp>0 and not is_same(other,e) and absf(other.x-target)<1.6:
   return false
 return true

func finish_veil(e:Dictionary)->void:
 var target:float=e.veil_target
 e.erase("veil_target")
 e.erase("veil_wind")
 if not widow_can_land(e,target): return
 impacts.add(ImpactField.WAKE,Tactics.WIDOW,e.x,e.side,.56,.45)
 e.veil_origin=e.x
 e.veil_arrival=.28
 e.veil_cd=.62
 e.x=target
 e.side=signf(x-target)
 e.read.pivot_left=0.
 if e.has("_flow"):
  e._flow.heading=e.side
  e._flow.turn_rate=0.
 e.velocity=0.
 e.cool=.38
 impacts.add(ImpactField.WAKE,Tactics.WIDOW,target,-e.side,.56,.45)
 combat_sound.emit(&"enemy_magic",.82)

const FOSERO_ROLL_TIME:float=MFU_ROLL_SECONDS+.14

func fosero_roll(e:Dictionary,brain:RivalMind,ready:bool,far:float,bounds:Vector2,dt:float)->bool:
 var t:float=absf(e.get("tumble",0.))
 e.tumble_cd=maxf(0.,e.get("tumble_cd",0.)-dt)
 if not ready or e.clock>0. or e.arrival>0. or e.brace>0.:
  e.tumble=0.
  return false
 if t==0.:
  if e.tumble_cd>0. or e.read.pivot_left>0. or e.retort or (x-e.x)*e.side<=0.: return false
  var evade:bool=far<2.8 and brain.charge_seen>=brain.reaction
  var chase:bool=far>=3.65 and (far>6.4 or e.volley>=2) and e.cool<=.24
  if not evade and not chase: return false
  var stride:float=-3.2 if evade else minf(4.5,far-1.85)
  var landing:float=clampf(e.x+e.side*stride,bounds.x,bounds.y)
  if absf(landing-e.x)<1.65: return false
  e.tumble_span=(landing-e.x)*e.side
  e.tumble_cd=4.2
  e.velocity=0.
 var next:float=minf(1.,t+dt/FOSERO_ROLL_TIME)
 var advance:float=e.tumble_span*(roll_curve(next)-roll_curve(t))
 if advance>0.: advance=minf(advance,maxf(0.,(x-e.x)*e.side-1.65))
 e.x=clampf(e.x+advance*e.side,bounds.x,bounds.y)
 e.tumble=signf(e.tumble_span)*next if next<1. else 0.
 e.cool=maxf(e.cool,.16)
 return true

# Dos rivales cercanos pueden cubrirse sin arrancar el mismo aviso al unísono.
# Sólo al iniciar una acción. Nunca desplazar un contacto ya anunciado.
func stagger_openings(e:Dictionary)->void:
 if foes.size()<2: return
 for other:Dictionary in foes:
  if is_same(e,other) or other.tile!=tile or other.hp<=0 or other.arrival>0.: continue
  if other.clock>0. or other.stun>0. or other.retort: continue
  if absf(other.x-x)>5.3 or not in_combat_area(other): continue
  other.cool=maxf(other.cool,.24 if (other.x-x)*e.side<0. else .34)

func update_enemy(e:Dictionary,dt:float,queued_age:float=-1.,previous_x:float=INF)->void:
 if e.hp<=0:
  if e.has("tag") and e.fade<=RESPAWN_DELAY:
   if not e.farm: return
   e.fade-=dt
   if e.fade> -24. or absf(e.base-x)<5.: return
  else:
   e.fade-=dt
   if e.has("tag") and e.fade<=RESPAWN_DELAY: return
  if e.fade<=0:
   e.hp=e.max
   e.lag=float(e.max)
   e.x=e.base
   e.arrival=ARRIVAL_SECONDS
   e.lift=0.0
   e.flash=0.0
   e.side=1 if x>e.x else -1
   e.clock=0.0
   e.step=0
   e.history.clear()
   e.read=Tactics.Read.new()
   e.erase("mind")
   e.erase("tumble")
   e.erase("tumble_cd")
   e.volley=0
   e.last_cast=0
   e.velocity=0.
   e.run=0.
   e.flight=0.
   e.climb=0.
   e.plant=0.
   e.fence=0.
   e.fence_cd=0.
   e.bait=0.
   e.missed=false
   e.motion=0.0
   e.drive=0.
   e.stride=0.
   e.erase("paw_phase")
   e.erase("paw_weight")
   e.erase("paw_stride")
   e.foot_lock=Vector2.ZERO
   e.erase("footfalls")
   e.erase("_flow")
   e.cool=0.16
   e.stun=0.0
   e.dazed=0.0
   e.opened=0.0
   e.guard=0.0
   e.break_flash=0.
   e.rest=0.
   e.recoil=0.
   e.brace=0.
   e.retort=false
   e.echo=0.
   e.evaded=false
   e.spent=false
  return
 if e.arrival>0.:
  e.arrival=maxf(0.,e.arrival-dt)
  return
 e.flash=maxf(0,e.flash-dt)
 e.lag=maxf(e.hp,e.lag-dt*e.max*0.68)
 e.cool-=dt
 e.opened=maxf(0.,e.opened-dt)
 e.stun=maxf(0,e.stun-dt)
 e.dazed=maxf(0,e.dazed-dt)
 Duel.tick(e,dt)
 if e.echo>0.:
  e.echo=maxf(0.,e.echo-dt)
  if e.echo<=0.:
   e.recoil=side*.28
   strike(e,3,true,true)
   if e.hp==0: return
 var dist:float=x-e.x
 var far:=absf(dist)
 var id:int=creature_id(e)
 var speed:float=Tactics.TEMPO[id].x
 var bounds:=pursuit_bounds(e)
 var west:float=bounds.x
 var east:float=bounds.y
 var ready:bool=e.stun<=0 and e.tile==tile and in_combat_area(e) and (not e.has("arena") or far<LOCK_RANGE)
 var read:Tactics.Read=e.read
 read.pivot_left=maxf(0.,read.pivot_left-dt)
 if ready:
  read.observe(dist,y,x-previous_x if is_finite(previous_x) else 0.,dt)
 else:
  read.reset_contact(dt,e.stun>0.)
 var mind:HomunculusMind=rival_mind(e,id)
 var brain:RivalMind=mind as RivalMind
 if ready: watch_player(mind,e,far,dt)
 else: mind.disrupt(e)
 var start_x:float=e.x
 if id==Tactics.WIDOW:
  e.veil_cd=maxf(0.,e.get("veil_cd",0.)-dt)
  e.veil_arrival=maxf(0.,e.get("veil_arrival",0.)-dt) if ready else 0.
  if not ready or (e.clock<CLAW_END and not e.has("veil_wind")):
   e.erase("veil_side")
   e.erase("veil_target")
   e.erase("veil_wind")
  elif e.has("veil_target") and not widow_can_land(e,e.veil_target):
   e.erase("veil_target")
   e.erase("veil_wind")
  if ready and e.clock==0. and e.veil_cd<=0. and not e.has("veil_wind") and far>=5.45:
   var chase:float=widow_destination(e)
   if chase!=e.x:
    e.veil_target=chase
    e.veil_side=signf(chase-x)
    e.veil_wind=.32
  if e.has("veil_wind"):
   e.veil_wind-=dt
   if e.veil_wind<=0.:
    finish_veil(e)
    start_x=e.x
    dist=x-e.x
    far=absf(dist)
 var released:=false
 var expired:=false
 var melee_tail:float=-1.
 var approach:float=creature_gap(e)+FOE_APPROACH_MARGIN
 # El Carcelero frena a distancia de maza. El jugador puede seguir entrando.
 if id==Tactics.JAILER: approach=Tactics.JAILER_APPROACH
 var travel:=0.
 var stalk:=1.
 e.fence_cd=maxf(0.,e.fence_cd-dt)
 if e.stun>0:
  e.clock=0.
  e.fence=0.
  e.bait=0.
 var rolling_pick:bool=id==Tactics.GRAVEDIGGER and fosero_roll(e,brain,ready,far,bounds,dt)
 if e.clock<=0 and not rolling_pick:
  if e.stun<=0. and far>.09:
   if read.rear>0. and dist*e.side<0. and not e.retort:
    var pivot_time:float=.085+.054*Tactics.TEMPO[id].y
    if read.settle>pivot_time:
     read.duration*=pivot_time/read.settle
     read.settle=pivot_time
    e.cool=pivot_time
   read.face(e,id,signf(dist))
  var charging:bool=strong and charge_ratio>.18 and phase()<Duel.impact(true)
  var retreat_limit:float=west if e.side>0 else east
  if id==Tactics.WIDOW and (e.has("veil_wind") or e.veil_arrival>0.):
   travel=0.
  elif ready and (e.brace>0. or read.pivot_left>0.):
   travel=maxf(far-approach,0.)
  elif ready and brain==null:
   var cornered:bool=e.x<=west+.001 if e.side>0 else e.x>=east-.001
   var move:int=mind.decide(e,far,cornered)
   if move>=0:
    Tactics.begin(e,id,move,x,approach)
    stagger_openings(e)
    mind.hesitate(e)
   else:
    travel=mind.spacing(e,far,approach,elapsed,cornered)
    stalk=mind.pace(travel)
  elif ready and charging and far<2.72 and e.x!=retreat_limit and GRADE[e.kind]>0 and Tactics.skirmisher(id) and not e.retort and brain.charge_seen>=brain.reaction and brain.charge_seen<brain.reaction+.24:
   # Un paso tras reconocer la carga. Sostener el arma no bloquea la IA.
   travel=far-2.72
  elif ready and e.cool<=0. and remaining("sip")<=0. and Tactics.can_fence(e,far) and (
   id!=Tactics.SENTINEL or (grounded and not charging and not brain.linking)):
   e.fence=Tactics.FENCE_DURATION
   e.fence_cd=2.85 if id==Tactics.SENTINEL else 4.2
   e.clock=.001
   combat_sound.emit(&"enemy_blade",1.14)
  elif ready:
   var healing:bool=remaining("sip")>0.
   var move:int=-1
   if e.cool<=0.:
    var blocked:bool=e.x>=(east-.001) if e.side>0 else e.x<=(west+.001)
    var sees_jump:bool=not grounded and brain.air_seen>=brain.reaction
    var sees_heal:bool=healing and brain.heal_seen>=brain.reaction
    move=brain.select(e,far,sees_heal,sees_jump,pace*e.side,blocked)
   if id in [Tactics.RODENT,Tactics.WOLF,Tactics.ELDER_WOLF] and move>=0 and not Tactics.ranged(move):
    # Comprobar la posición real de llegada antes de comprometer la mordida.
    var runway:float=east-e.x if e.side>0. else e.x-west
    var needed:float=far-Tactics.span(move,id)
    if needed>minf(runway,Tactics.strike_shape(id,move).w)+.00001: move=-1
   if move>=0 and far<=Tactics.reach(move,id):
    Tactics.begin(e,id,move,x,approach)
    stagger_openings(e)
    if e.retort:
     if id!=Tactics.ORACLE: e.wind=clampf(e.wind*.7,.42,.55)
     e.retort=false
    else: brain.hesitate(e)
   elif id==Tactics.CROSSBOW and far<3.85 and e.x!=retreat_limit and (e.cool>0. or far>Tactics.span(Tactics.Move.SLAM,id)):
    travel=far-Tactics.spacing(id,e)
   elif id==Tactics.RODENT and e.step>0 and not Tactics.closing(e.move) and not brain.linking and e.x!=retreat_limit and far<2.58 and (e.cool>0. or brain.patience>0.):
    # Recobrar distancia durante la pausa después de una mordida corta.
    travel=far-2.58
   elif e.cool<=0. and brain.patience>0.:
    travel=brain.prowl(e,far,approach,elapsed,e.x==retreat_limit)
    stalk=brain.pace(travel)
   else:
    var gap:float=maxf(approach,Tactics.spacing(id,e))
    if e.cool<=0. or healing or read.away>.25:
     # Si no hay acción viable, avanzar hasta poder golpear. Esto también
     # saca a los hechiceros de su posición tras agotar la salva.
     travel=maxf(0.,far-minf(gap,1.8))
    elif read.settle>0.:
     var remaining_step:float=read.settle/read.duration
     var space:float=far-approach
     travel=clampf(space,-.36,.42)*remaining_step if read.follow>0. else minf(0.,far-2.12)*remaining_step
     travel*=absf(read.follow)
    elif Tactics.skirmisher(id) and e.step>0 and e.volley==0 and not Tactics.closing(e.move):
     travel=far-maxf(gap,2.38)
    elif e.missed and GRADE[e.kind]>=3 and far<1.85:
     travel=far-1.85
    else:
     travel=maxf(far-gap,0.)
  elif e.stun<=0:
   travel=(e.base-e.x)*e.side
 if not rolling_pick and e.clock<=0. and e.stun<=0. and not (id==Tactics.WIDOW and (e.veil_arrival>0. or e.has("veil_wind"))):
  var top:float=Tactics.pursuit_speed(id) if ready else speed
  if e.brace>0.: top=speed*.36
  e.x+=Gait.travel(e,id,travel,speed*stalk,top*stalk,dt)
 else:
  e.velocity=0.
 var contact_lag:float=0.
 # Al esquivar por detrás o saltar por encima, el golpe anunciado conserva su dirección hasta la recuperación.
 if ready and e.clock>0. and e.clock<CLAW_END and e.fence<=0. and dist*e.side<0. and (remaining("dash")>0. or not grounded):
  read.dodge_cross=true
  read.crossed=true
  # El apoyo que ya consumió el salto sigue contando para su alcance.
  if not Tactics.is_wolf(id) or e.move!=Tactics.Move.POUNCE: e.plant=0.
 # Al fijar la presa, el rayo y la grieta ya no giran con ella.
 var pin_jump:bool=id==Tactics.HOMUNCULUS and e.move==Tactics.Hunt.PIN and e.clock>0.
 var lock_at:float=Tactics.pin_launch(e.wind,CLAW_START) if pin_jump else .4
 var knife_jump:bool=id==Tactics.THIEF and e.move==Tactics.Move.POUNCE and e.clock>0.
 if knife_jump: lock_at=Tactics.thief_takeoff(e.wind,CLAW_START)
 var biting:bool=id==Tactics.RODENT and e.clock>0.
 if biting: lock_at=minf(.4,Tactics.bite_launch(e.move,e.wind,CLAW_START))
 var vault:bool=id in [Tactics.SENTINEL,Tactics.WOLF,Tactics.ELDER_WOLF] and e.move==Tactics.Move.POUNCE and e.clock>0. and e.fence<=0.
 if vault: lock_at=Tactics.lunge_start(e,lock_at,CLAW_START)
 # El golpe conserva el perfil anunciado hasta salir del contacto.
 # El despegue sigue usando lock_at, independientemente de la orientación.
 var warden:bool=e.get("warden",false)
 var committed:bool=e.clock>0. and e.clock<CLAW_END
 var widow_cast:bool=id==Tactics.WIDOW and ready and e.clock>0. and Tactics.ranged(e.move)
 if widow_cast:
  # El sello conserva su marca. La campana termina de oscilar hacia
  # el lado anunciado aunque el jugador cruce durante el último instante.
  if e.clock<CLAW_START:
   if Tactics.marked(e.move):
    if absf(e.mark-e.x)>.001: read.face(e,id,signf(e.mark-e.x))
    committed=true
   else:
    committed=e.wind*(1.-e.clock/CLAW_START)<=.12 or read.dodge_cross
  else:
   var since_cast:float=(e.clock-CLAW_START)*e.active/(CLAW_END-CLAW_START)
   committed=since_cast<.08
 if committed and ready and dist*e.side<-.09: read.crossed=true
 if not committed and not (id==Tactics.SENTINEL and e.fence>0.) and ready and e.clock>0. and dist*e.side<-.09 and (widow_cast or not read.dodge_cross or e.clock>=CLAW_END):
  read.face(e,id,signf(dist))
  read.rear=maxf(read.rear,.74)
  if e.fence<=0.:
   read.crossed=true
   if e.clock<CLAW_START:
    e.plant=0.
    if not Tactics.marked(e.move): e.mark=x
   elif not Tactics.ranged(e.move) and (e.spent or e.move in [Tactics.Move.SLAM,Tactics.Move.FROST,Tactics.Move.CRUSH]):
    # El golpe ya consumido o clavado en el suelo se recoge de inmediato.
    e.clock=maxf(e.clock,CLAW_END)
 var recovering:bool=e.clock>=CLAW_END
 if e.fence>0.:
  e.fence=maxf(0.,e.fence-dt)
  e.clock=.21 if Tactics.parrying(e) else .08
  if e.fence<=0.:
   e.clock=0.
   e.cool=.24
 elif e.bait>0.:
  # Amaga, recoge el arma y cede terreno antes de la estocada baja.
  var half:float=Tactics.bait_time(id)*.5
  var before:float=smoothstep(0.,half,e.bait)
  e.bait=maxf(0.,e.bait-dt)
  e.clock=.001+.46*sin(PI*e.bait/Tactics.bait_time(id))
  var room:float=clampf(Tactics.reach(e.move,id)-absf(e.mark-e.origin),0.,.38)
  e.x-=e.side*room*(before-smoothstep(0.,half,e.bait))
  var limit:float=Tactics.strike_shape(id,e.move).w if Tactics.impact_rhythm(id,warden) else Tactics.SHAPE[e.move].w
  e.lunge=clampf((e.mark-e.x)*e.side-approach,0.,limit)
 elif e.clock>0:
  var old:float=e.clock
  # El reloj de pose mantiene el contacto del dibujo y del golpe en la misma ventana.
  if id==Tactics.GRAVEDIGGER and e.move==Tactics.Move.SIGIL and old<CLAW_START:
   var tracking:float=clampf(e.wind*(1.-old/CLAW_START)-Tactics.PLAGUE_LOCK,0.,dt)
   var radius:float=Tactics.reach(e.move,id)
   e.mark=move_toward(e.mark,clampf(x,e.origin-radius,e.origin+radius),4.8*tracking)
  if old<CLAW_START: e.clock+=dt*CLAW_START/e.wind
  elif old<CLAW_END: e.clock+=dt*(CLAW_END-CLAW_START)/e.active
  else:
   mind.judge(e)
   e.clock+=dt*.26/Tactics.recovery_time(id,e)
  if id==Tactics.ELDER_WOLF and e.move==Tactics.Move.SIGIL and e.clock>=CLAW_START:
   var style:int=e.get("spell",0)
   if style==Tactics.Magic.Art.RAIN:
    for i:int in range(1,Tactics.Magic.count(e)):
     var impact:=lerpf(CLAW_START,CLAW_END,Tactics.Magic.delay(i))
     if old<impact and e.clock>=impact:
      impacts.add(e.move,id,e.mark+Tactics.Magic.offset(style,i,0.),e.side,Tactics.Magic.RADIUS[style],.85,true)
      if i%2: combat_sound.emit(&"enemy_magic",1.14)
  var warn_at:float=CLAW_START*(1.-Duel.WARNING/e.wind)
  if old<warn_at and e.clock>=warn_at: combat_sound.emit(&"warn",1.)
  if old<CLAW_START and e.clock>=CLAW_START:
   released=true
   contact_lag=maxf(0.,dt-e.wind*(1.-old/CLAW_START))
   if id==Tactics.ELDER_WOLF and e.move==Tactics.Move.SIGIL and e.get("spell",0)==Tactics.Magic.Art.FAULT:
    Tactics.Magic.plant(e,x)
    combat_sound.emit(&"maul",.82)
   if Tactics.projectile(e.move):
    e.origin=e.x
    read.shot_side=e.side
   # Después del contacto, la fracción de paso que queda ya pertenece
   # al reloj activo. Evita repetir o saltar una pose en el cambio.
   e.clock=CLAW_START+contact_lag*(CLAW_END-CLAW_START)/e.active
   var sound:StringName=&"enemy_blade"
   match e.move:
    Tactics.Move.POUNCE,Tactics.Move.DIVE,Tactics.Move.RUSH: sound=&"claw"
    Tactics.Move.SLAM,Tactics.Move.ERUPTION,Tactics.Move.CRUSH,Tactics.Move.QUAKE: sound=&"maul"
    Tactics.Move.SIGIL,Tactics.Move.FROST,Tactics.Move.BOLT,Tactics.Move.WAVE: sound=&"enemy_magic"
   if id==Tactics.ORACLE and e.move==Tactics.Move.SIGIL: sound=&"maul"
   if id==Tactics.HOMUNCULUS:
    match e.move:
     Tactics.Hunt.BITE,Tactics.Hunt.PIN: sound=&"claw"
     Tactics.Hunt.RIFT:
      read.shot_side=e.side
      sound=&"maul"
     Tactics.Hunt.HEART,Tactics.Hunt.GAZE: sound=&"enemy_magic"
   if id==Tactics.SENTINEL and Tactics.closing(e.move): sound=&"enemy_blade"
   if biting or (id==Tactics.WOLF and Tactics.closing(e.move)): sound=&"bite"
   if id==Tactics.ELDER_WOLF and not Tactics.ranged(e.move): sound=&"maul" if e.move==Tactics.Move.POUNCE else &"enemy_blade"
   combat_sound.emit(sound,clampf(1.33-ENEMY_HEIGHT[e.kind]*.17,.79,1.08))
  if id==Tactics.WIDOW and ready and old<CLAW_END and e.clock>=CLAW_END and (Tactics.ranged(e.move) or Tactics.direct_strike(id,e.move)):
   var landing:float=widow_destination(e)
   if landing!=e.x:
    e.veil_target=landing
    e.veil_side=signf(landing-x)
  if old<CLAW_END and e.clock>=CLAW_END:
   expired=not e.spent
   if Tactics.direct_strike(id,e.move,warden):
    melee_tail=clampf((e.clock-CLAW_END)*e.active/(CLAW_END-CLAW_START),0.,dt)
    e.clock=CLAW_END
  var launch:float=.16 if e.move==Tactics.Move.RUSH else .4
  if Tactics.charged(e.move): launch=.54
  if pin_jump or knife_jump or biting or (vault and Tactics.is_wolf(id)): launch=lock_at
  if old<launch and not read.crossed: mind.track(e,far,approach,dt)
  if Tactics.grounded_strike(id,e.move) or id==Tactics.HOMUNCULUS or Repertoire.has(id): launch=Tactics.lunge_start(e,launch,CLAW_START)
  var push:float=smoothstep(launch,CLAW_START,e.clock)-smoothstep(launch,CLAW_START,old)
  if id==27 and e.move==Tactics.Move.POUNCE:
   push=Tactics.raider_leap(e.clock,CLAW_START,CLAW_END)-Tactics.raider_leap(old,CLAW_START,CLAW_END)
  if vault or knife_jump or (biting and e.move==Tactics.Move.POUNCE):
   push=clampf((minf(e.clock,CLAW_START)-maxf(old,launch))/(CLAW_START-launch),0.,1.)
  if pin_jump:
   push=Tactics.pin_progress(e.clock,e.wind,CLAW_START)-Tactics.pin_progress(old,e.wind,CLAW_START)
  # Tactics.begin arranca en .001. Incluir el apoyo entero incluso
  # cuando el rival entra justo en el límite del alcance.
  var braking:float=clampf((.15-old)/.149,0.,1.)
  var left:float=clampf((.15-e.clock)/.149,0.,1.)
  var advance:float=(e.lunge-e.plant)*push+e.plant*(braking*braking-left*left)
  if read.crossed and not biting and not (vault and Tactics.is_wolf(id)):
   # Usar sólo el tramo pendiente y frenar al llegar al nuevo apoyo.
   advance=minf(advance,maxf(0.,dist*e.side-approach))
  e.x+=e.side*advance
  if e.clock>=1.16:
   e.missed=not e.spent or e.evaded
   e.clock=0.
   read.release(id,e)
   e.cool=mind.pause(read.duration)
   if Tactics.casting_distance(id,e) and not read.crossed: e.cool=.28
   if id==Tactics.WIDOW and e.has("veil_target") and ready:
    finish_veil(e)
    start_x=e.x
 e.x=clampf(e.x,west,east)
 var leap:float=clampf((e.clock-.22)/.54,0.,1.)
 Gait.fly(e,id,absf(e.x-start_x),speed,dt,e.move==Tactics.Move.DIVE and e.clock>0.)
 # El Pontífice y el Draco se abalanzan con las garras a ras del suelo.
 var airborne:bool=e.fence<=0. and e.move in [Tactics.Move.POUNCE,Tactics.Move.DIVE] and id not in [20,22]
 e.lift=e.flight
 if airborne:
  if id==Tactics.HOMUNCULUS:
   if pin_jump and e.clock>0.:
    var air:float=Tactics.pin_progress(e.clock,e.wind,CLAW_START)
    e.lift+=Tactics.HUNT_SHAPE[e.move].z*4.*air*(1.-air)
  elif vault or knife_jump or (biting and e.move==Tactics.Move.POUNCE):
   var arc:float=clampf(inverse_lerp(lock_at,CLAW_START,e.clock),0.,1.)
   e.lift+=4.*arc*(1.-arc)*Tactics.strike_shape(id,e.move).z
  else: e.lift+=sin(PI*leap)**2*Tactics.SHAPE[e.move].z
 separate_foe(e,start_x,dt)
 if id==Tactics.JAILER:
  # Conservar el lado comprometido. No arrastrar el hierro tras una esquiva.
  var room:float=clampf(absf(x-e.x),Tactics.JAILER_GAP,3.) if e.tile==tile else 3.
  var previous:float=e.get("maul_space",room)
  if read.crossed or remaining("dash")>0.:
   room=previous if e.clock>0. and e.clock<CLAW_END else move_toward(previous,room,dt*3.)
  elif e.spent or e.clock>=CLAW_END:
   room=minf(room,previous+dt*1.6)
  e.maul_space=room
 # La carrera continúa durante la preparación de una embestida a ras del suelo.
 var braking_step:bool=e.clock>0. and e.clock<.15 and e.plant>0.
 var striding:bool=e.clock<=0. or braking_step or e.bait>0. or (e.move==Tactics.Move.RUSH and e.clock<CLAW_START)
 var walking:float=(e.x-start_x)*e.side if striding and not rolling_pick and e.stun<=0. else 0.
 Gait.advance(e,id,walking,speed,ENEMY_HEIGHT[e.kind],dt)
 if tile!=0 and e.tile==tile and e.clock>0. and e.clock<CLAW_END and Tactics.ranged(e.move):
  # El aviso y la cabeza de la onda se apoyan en el terreno. El virote
  # se mantiene en el plano horizontal desde el que salió.
  var at:float=e.mark
  if Tactics.projectile(e.move):
   if e.clock<CLAW_START: at=e.x if e.move==Tactics.Move.BOLT else e.x+e.side*Tactics.shot_start(e)
   elif e.move==Tactics.Move.BOLT: at=e.origin
   else: at=Tactics.shot_x(e,(e.clock-CLAW_START)/(CLAW_END-CLAW_START))
  e.effect_floor=local_height(at,e.x,0.)
 if released and e.tile==tile: impacts.release(e,id)
 dist=x-e.x
 if not duel.ranged and e.last!=serial and cut_active():
  if melee_connects(e):
   resolve_cut(e,dist)
 if e.hp==0 or e.stun>0 or e.clock<CLAW_START or recovering: return
 if not e.spent and e.tile==tile and in_combat_area(e):
  resolve_enemy_contact(e,id,dt,previous_x,queued_age,contact_lag,expired,melee_tail)
 # Resolver primero el último tramo. Un desvío puede haber cancelado la acción.
 if e.clock<CLAW_END: return
 if not e.spent or e.evaded:
  if not e.spent and remaining("dash")<=0. and not read.jumped and not read.crossed and (x-read.target_x)*e.side>.24:
   e.recovery*=.68 if read.retreats>0. else .85
  else:
   if id!=Tactics.SPINNER or e.move not in [Tactics.Move.THRUST,Tactics.Move.LOW,Tactics.Move.SWEEP] or read.crossed or read.dodge_cross:
    e.recovery=maxf(e.recovery,Tactics.TEMPO[id].w*.8)+.12
  if ready and not e.spent: read.missed(x,e.side,e.move)
 if melee_tail>=0.:
  mind.judge(e)
  e.clock=CLAW_END+melee_tail*.26/Tactics.recovery_time(id,e)

func rival_mind(e:Dictionary,id:int)->HomunculusMind:
 var mind:HomunculusMind=e.get("mind")
 var own:RivalMind=mind as RivalMind
 # Otra variante de la misma familia trae su propia mente.
 if mind==null or (own.id if own!=null else Tactics.HOMUNCULUS)!=id:
  mind=HomunculusMind.new() if id==Tactics.HOMUNCULUS else RivalMind.new(id,GRADE[e.kind]/7.)
  e.mind=mind
 return mind

# Traduce la postura visible del jugador. Nunca consulta los botones.
func watch_player(mind:HomunculusMind,e:Dictionary,far:float,dt:float)->void:
 var swinging:bool=remaining("attack")>0. and not charge_held
 var exposed:bool=swinging and (duel.ranged or (not duel.connected and (phase()>=.65 or not melee_connects(e,true))))
 var charging:bool=strong and charge_ratio>.18 and phase()<Duel.impact(true)
 mind.perceive(e,far,remaining("sip")>0.,charging,not grounded,serial,exposed,dt)

func resolve_enemy_contact(e:Dictionary,id:int,dt:float,previous_x:float,queued_age:float,contact_lag:float,expired:bool,melee_tail:float=-1.)->void:
 var read:Tactics.Read=e.read
 var warden:bool=e.get("warden",false)
 var collision_x:=INF
 if id==Tactics.HOMUNCULUS and not Tactics.can_deflect(id,e.move):
  var t:float=(e.clock-CLAW_START)/(CLAW_END-CLAW_START)
  if t>1. and e.move!=Tactics.Hunt.RIFT: return
  var ahead:float=(x-e.x)*e.side
  var previous:float=t-dt/e.active
  if not Tactics.hunt_zone(e.move,ahead,y,t,previous):
   if y>0. and Tactics.hunt_zone(e.move,ahead,0.,t,previous): read.jumped=true
   return
  if e.move==Tactics.Hunt.GAZE:
   contact_lag=clampf((t-Tactics.beam_arrival(ahead))*e.active,0.,dt)
  elif e.move==Tactics.Hunt.HEART:
   contact_lag=clampf((t-Tactics.BLOOM_START)*e.active,0.,dt)
  elif e.move==Tactics.Hunt.RIFT:
   var entry:float=inverse_lerp(Tactics.rift_front(0.),Tactics.rift_front(1.),ahead-Tactics.RIFT_RADIUS)
   contact_lag=clampf((t-maxf(0.,entry))*e.active,0.,dt)
 elif Tactics.projectile(e.move):
  var flight:float=(e.clock-CLAW_START)/(CLAW_END-CLAW_START)
  contact_lag=Tactics.shot_contact(e,flight,previous_x if is_finite(previous_x) else x,x,0.,dt)
  if contact_lag>=0.:
   var height:float=local_height(x,e.origin,y) if e.move==Tactics.Move.BOLT else y
   if height>Tactics.SHAPE[e.move].y:
    if y>0.: read.jumped=true
    contact_lag=-1.
  if contact_lag<0.:
   if expired: impacts.add(e.move,id,Tactics.shot_x(e,1.),Tactics.shot_direction(e),.71,.36)
   return
  # El desvío cancela el reloj. Guardar la coordenada barrida antes de resolverlo.
  collision_x=Tactics.shot_x(e,flight-contact_lag/e.active)
 else:
  if e.clock>CLAW_END and melee_tail<0.: return
  var target_x:float=x
  # El jugador puede cruzar el borde antes o después del último instante activo.
  if melee_tail>=0.:
   contact_lag=melee_tail
   if is_finite(previous_x) and dt>0.:
    target_x=lerpf(x,previous_x,melee_tail/dt)
  # Incluir la punta del primer instante del golpe aunque la física haya
  # avanzado ya una fracción de la recogida al presentar este fotograma.
  var active:=maxf(0.,(e.clock-CLAW_START)/(CLAW_END-CLAW_START)-dt/e.active)
  if id==Tactics.ELDER_WOLF and e.move==Tactics.Move.SIGIL:
   active=(e.clock-CLAW_START)/(CLAW_END-CLAW_START)
  var height:float=height_above_foe(e) if Tactics.direct_strike(id,e.move,warden) else y
  if melee_tail>=0.: active=1.
  if not Tactics.in_arc(e,target_x,height,active):
   if y>0. and Tactics.in_arc(e,target_x,height-y,active): read.jumped=true
   return
 var roll_age:float=roll_duration(remaining("eva_dash")>0.0)-remaining("dash")-contact_lag
 var rolling:bool=remaining("dash")>0. and remaining("eva_dash")==0.
 if rolling or (remaining("eva_dash")>0. and roll_age>=0. and roll_age<=ROLL_INVULNERABILITY):
  consume_attack(e,id,collision_x)
  read.learn(Tactics.Outcome.ROLL,e.move)
  e.evaded=true
  if roll_age<0. or roll_age>PERFECT_ROLL_WINDOW: return
  counter_window(e,false)
  timers.perfect=Duel.REPLY_TIME
  if not rolling: timers.slow=0.22
  energy=minf(effect(4),energy+24)
  pulse(x,y+1,Color.AQUAMARINE,Feedback.EVADE)
  combat_sound.emit(&"evade",1.)
  return
 # Una interrupción anterior a la activación reservada no debe gastar energía.
 if queued_age+PARRY_EPSILON>=contact_lag: start_parry(queued_age)
 if try_deflect(e,contact_lag):
  read.learn(Tactics.Outcome.PARRY,e.move)
  consume_attack(e,id,collision_x)
  return
 if remaining("inv")<=0:
  consume_attack(e,id,collision_x)
  read.learn(Tactics.Outcome.HIT,e.move)
  var power:int=ENEMY_POWER[e.kind]
  if id==Tactics.SPINNER: power=25
  if id==Tactics.ORACLE: power+=4 if Tactics.marked(e.move) else 2
  if id==Tactics.WIDOW and Tactics.ranged(e.move): power+=3
  if Tactics.charged(e.move): power+=ceili(power*.4)
  var before_hit:int=fx.size()
  var origin:float=e.mark if Tactics.marked(e.move) else e.x
  var facing:float=signf(x-origin) if x!=origin else e.side
  var axis:=Vector2(facing,.22)
  match e.move:
   Tactics.Move.SLAM,Tactics.Move.CRUSH,Tactics.Move.DIVE: axis.y=1.65
   Tactics.Move.QUAKE,Tactics.Move.ERUPTION,Tactics.Move.SIGIL: axis.y=-2.4
   Tactics.Move.RISE: axis.y=-1.
   Tactics.Move.BOLT,Tactics.Move.WAVE: axis=Vector2(Tactics.shot_direction(e),0.)
  if id==Tactics.HOMUNCULUS:
   match e.move:
    Tactics.Hunt.RIFT: axis.y=-1.42
    Tactics.Hunt.HEART: axis=Vector2(1.55*facing,-.48)
    Tactics.Hunt.PIN: axis.y=1.65
  if Tactics.direct_strike(id,e.move,warden):
   if e.move==Tactics.Move.SWEEP: axis.y=-.6 if id==27 else .08
   if e.move in [Tactics.Move.LOW,Tactics.Move.FEINT]: axis.y=.05
   if e.move==Tactics.Move.CRUSH: axis.y=1.65
   if e.move==Tactics.Move.THRUST: axis.y=0.
   if id==Tactics.ELDER_WOLF and e.move==Tactics.Move.POUNCE: axis.y=1.65
  var heavy:bool=Tactics.heavy_contact(id,e.move)
  hurt(power,axis,heavy)
  if Tactics.impact_rhythm(id,warden) and fx.size()>before_hit and fx.back().kind==Feedback.HURT:
   var impact:Dictionary=fx.back()
   impact.strike_ms=Time.get_ticks_msec()
   impact.kick=4. if heavy else 2.5
   if id==Tactics.JAILER: impact.maul_source=e
   impact_source=e
   timers.freeze=maxf(remaining("freeze"),.082 if heavy else .045)
  if Tactics.projectile(e.move) and fx.size()>before_hit:
   fx.back().projectile=id
   var shot_x:float=x-Tactics.shot_direction(e)*Tactics.SHOT_RADIUS
   var shot_y:float=Tactics.shot_height(e)
   if e.move==Tactics.Move.BOLT: shot_y=local_height(e.origin,shot_x,shot_y)
   fx.back().contact=Vector2(shot_x,shot_y)

func consume_attack(e:Dictionary,id:int,collision_x:float)->void:
 e.spent=true
 if is_finite(collision_x): impacts.add(e.move,id,collision_x,Tactics.shot_direction(e),.8,.58)

func world_running()->bool:
 return panel not in ["pause","practice"] and (panel!="settings" or quick_settings)

func advance_rival(e:Dictionary,dt:float,queued_age:float,previous_x:float)->void:
 var foe_dt:float=dt
 if e.get("hit_hold",0.)>0.:
  var held:float=minf(e.hit_hold,dt)
  e.hit_hold-=held
  e.white_time=maxf(0.,e.get("white_time",0.)-dt)
  foe_dt-=held*(1.-CUT_HOLD_RATE)
  e.pose_delay=e.get("pose_delay",0.)+held*(1.-CUT_HOLD_RATE)
 update_enemy(e,foe_dt,queued_age,previous_x)

func _physics_process(dt:float)->void:
 if camp_rest: return
 if panel=="creator" and not typing and not get_viewport().gui_get_focus_owner() is LineEdit:
  var magnify:float=Input.get_axis(&"preview_out",&"preview_in")
  var shift:float=Input.get_axis(&"preview_down",&"preview_up")
  if magnify!=0. or shift!=0.: move_preview(exp(magnify*dt*1.35),380.,shift*dt*760.)
 if not world_running(): return
 if life<=0:
  death_time=death_time+dt if death_confirmed else minf(DEATH_WAIT,death_time+dt)
  for event:Dictionary in fx: event.age+=dt
  collect()
  impacts.advance(dt)
  if death_time<DEATH_SECONDS: return
  var leave:bool=death_focus==1
  if tile: realm.advance(self,dt)
  else: spawn()
  timers.death_reveal=.45
  if leave: return_to_title.call_deferred()
  return
 if realm.advance(self,dt): return
 var world_dt:float=dt
 var absorbing:bool=statue_flight()!=null
 running=camp_target.is_empty() and panel.is_empty() and Input.is_action_pressed(TOGGLE_GAIT)
 if remaining("freeze")>0:
  var pause:float=minf(dt,timers.freeze)
  if absorbing: advance_soul_flights(0.,pause)
  # Luz, partículas y cámara decaen mientras las poses siguen detenidas.
  for event:Dictionary in fx:
   if event.has("kick"): event.age+=pause
  timers.freeze-=pause
  if not impact_source.is_empty():
   elapsed+=pause
   if dev_minute>=0: day_offset-=pause/SECONDS_PER_WORLD_MINUTE
   impacts.advance(pause)
   impact_source.pose_delay=impact_source.get("pose_delay",0.)+pause
   for other:Dictionary in foes:
    if is_same(other,impact_source) or (tile and other.hp>0 and absf(other.x-x)>18.): continue
    advance_rival(other,pause,-1.,x)
   if timers.freeze<=0.: impact_source={}
  dt-=pause
  world_dt=dt
  if dt<=.000001: return
 if remaining("slow")>0: dt*=0.5
 elapsed+=dt
 if dev_minute>=0: day_offset-=dt/SECONDS_PER_WORLD_MINUTE
 impacts.advance(dt)
 if after_stand!=&"" and remaining("stand")<=0.0:
  var action: StringName = after_stand
  after_stand=&""
  if panel.is_empty(): perform_action(action)
  if not world_running(): return
 var jump_requested:bool=jump_pending
 jump_pending=jump_requested and remaining("mfu_crouch")>0.000001
 if jump_pending and (not grounded or remaining("flinch")+remaining("broken")>0.0):
  jump_pending=false
  jump_requested=false
  timers.buffer=0.0
 var attack_pending:bool=remaining("buffer")>0.
 var roll_pending:bool=remaining("roll_buffer")>0.0
 var jump_buffered:bool=remaining("jump_buffer")>0.
 # Un solo reloj de física para los dos cuerpos, también al pausar el juego.
 var hold:float=minf(dt,remaining("cut_hold"))
 var cut_dt:float=dt-(1.-CUT_HOLD_RATE)*hold
 if swing!=null and swing.is_attacking and not combo_attack(): swing.finish()
 if combo_attack():
  var before:float=duel.duration-remaining("attack")
  if swing!=null:
   swing.speed_scale=cut_dt/dt if dt>0. else 1.
   swing.advance(dt)
   if swing.impulse>0.:
    step_velocity=side*swing.impulse/100.
    swing.impulse=0.
  elif before+.000001<Combo.TIMES[duel.cut].x and before+cut_dt+.000001>=Combo.TIMES[duel.cut].x:
   step_velocity=side*1.5
 var parry_delay:float=remaining("parry_buffer")
 var sipping:=remaining("sip")>0
 var ending_dash: bool = remaining("eva_dash")>0.0 and remaining("eva_dash")<=dt and playing_beta()
 var ending_roll:bool=remaining("dash")>0.0 and remaining("dash")<=dt+0.000001 and remaining("eva_dash")==0.0 and playing_beta()
 var previous_side:int=side
 var ending_turn: bool = remaining("mfu_turn")>0.0 and remaining("mfu_turn")<=dt+0.000001
 held_step=advance_charge(dt)
 for k:String in timers.keys():
  if jump_pending and k=="buffer": continue
  var step_dt:float=dt
  if hold>0. and k in ["attack","attack_recovery","chain","buffer","beat","roll_buffer","jump_buffer","parry_buffer","armed"]: step_dt=cut_dt
  if held_step>0. and (k=="attack" or k=="attack_recovery" or k=="armed"):
   step_dt-=held_step
  timers[k]=maxf(0,timers[k]-step_dt)
 if swing!=null and remaining("attack")<=.000001 and swing.is_attacking: swing.finish()
 if remaining("attack")<=.000001: timers.attack=0.
 if roll_pending and grounded and remaining("dash_cd")==0.0:
  dodge_roll()
 if jump_buffered and grounded and combo_attack() and cancel_delay()<=.000001:
  timers.erase("jump_buffer")
  perform_action(&"jump")
  if jump_pending and remaining("mfu_crouch")<=.000001:
   jump_requested=true
   jump_pending=false
 if timers.has("landing_jump") and remaining("land")<=0.000001:
  timers.erase("landing_jump")
  timers.land=0.0
  if panel.is_empty() and action_ready():
   jump_requested=true
   second_jump_ready=jump_slot>=0
 if remaining("dash")>0.0 and remaining("dash")<0.000001 and playing_beta():
  timers.dash=0.0
  timers.eva_dash=0.0
 if ending_roll:
  timers.mfu_roll_rise=MFU_ROLL_RISE_SECONDS
 if timers.has("stand") and remaining("stand")<0.000001:
  timers.erase("stand")
 for o:Dictionary in fx: o.age+=dt
 collect()
 if not soul_flights.is_empty(): advance_soul_flights(dt,world_dt)
 if sipping and remaining("sip")==0:
  var healed:=mini(max_life-life,effect(3))
  _life+=healed
  timers.sip=0
  if healed>0:
   pulse(x,y+1,Color.AQUAMARINE,Feedback.HEAL,healed)
   combat_sound.emit(&"heal",1.)
 var queued_age:float=-1.
 if parry_delay>0. and remaining("parry_buffer")<=PARRY_EPSILON and not jump_requested:
  # Convertir la reserva del corte al instante real del contacto rival.
  var delay:float=parry_delay/CUT_HOLD_RATE if parry_delay<=hold*CUT_HOLD_RATE else parry_delay+dt-cut_dt
  queued_age=maxf(0.,dt-delay)
  timers.parry_buffer=0.
 # El enlace y el fin de la reserva pueden caer en el mismo paso.
 if attack_pending and not roll_pending and not jump_requested:
  var link:bool=not strong and combo<3 and phase()>=(.65 if duel.connected else .82)
  if combo_attack():
   link=duel.duration-remaining("attack")+.000001>=attack_link_time()
  var answering:bool=remaining("counter")>0. and not riposte_locked() and remaining("dash")<=0.
  if (remaining("attack")>0. and link) or answering or (action_ready(true) and remaining("attack_recovery")<=0.):
   var tail:=remaining("attack")
   var prior:float=phase() if combo_attack() and link else 0.
   if answering: timers.riposte=0.
   timers.attack=0
   timers.buffer=0
   attack(buffered_heavy)
   if remaining("attack")>0. and combo_attack() and combo>1:
    linked_phase=prior
    follow_attack=true
   duel.queued_beat=false
   if remaining("attack")==0: timers.attack=tail

 if remaining("attack")>0. and not duel.ranged:
  var in_chain:bool=combo_attack()
  var onset:float=Combo.TIMES[duel.cut].x if in_chain else Duel.impact(strong)*duel.duration
  var whoosh:float=onset*.5 if in_chain else onset-.083
  var age:float=duel.duration-remaining("attack")
  var prior_age:float=age-(cut_dt-held_step)
  if is_mfu() and not duel.aerial and age+.000001>=onset and prior_age+.000001<onset:
   duel.contact_phase=phase()
  if age>=whoosh and prior_age<whoosh:
   combat_sound.emit(&"swing",.88 if strong else 1.+(combo-1)*.045)
 guarding=remaining("parry")>0
 if remaining("rest_energy")+remaining("attack")+remaining("broken")<=0:
  energy=minf(effect(4),energy+dt*effect(2))
 moving=0 if charge_held or parrying() or remaining("broken")+remaining("heal")>0 else direction()
 if moving and rest_time>=MFU_REST_DELAY and playing_beta(): interrupt_rest()
 if remaining("stand")>0.0 or after_stand!=&"" or remaining("platform_drop")>0.: moving=0
 if remaining("down_tap")>0. and (not grounded or support_height()==0.): timers.erase("down_tap")
 if remaining("drop_recovery")>0. and (moving or jump_pending or (not action_ready() and remaining("land")==0.)): timers.erase("drop_recovery")
 if not absorbing: target_lock(dt)
 else: moving=0
 if playing_beta() and grounded and focus_enemy.is_empty() and action_ready() and not charge_held:
  var recent_turn:bool=remaining("mfu_turn_repeat")>0.
  if moving==0 and not test_mode and panel.is_empty() and (stride_visible() or recent_turn):
   if Input.is_action_pressed(&"move_left") and Input.is_action_pressed(&"move_right"):
    moving=int(Input.is_action_just_pressed(&"move_right"))-int(Input.is_action_just_pressed(&"move_left"))
    if moving==0 and recent_turn: moving=side
  if moving==0:
   # Margen para cruzar la zona muerta del mando.
   if stride_visible() or ending_dash:
    timers.turn_grace=0.075
    if (ending_dash or not mfu_wounded()) and remaining("mfu_turn")==0.0 and panel.is_empty() and not jump_requested:
     # Las dos poses en suspensión solo corresponden a la salida del sprint.
     mfu_brake_sprint=run_blend>=0.5
     timers.mfu_brake=MFU_SPRINT_BRAKE_SECONDS if mfu_brake_sprint else MFU_TROT_BRAKE_SECONDS
   # Al soltar entre dos pulsaciones, terminar el giro sin desplazar los pies.
   if ending_turn: timers.erase("mfu_turn")
  else:
   timers.erase("mfu_brake")
   if moving!=side and (gait>0.0 or remaining("turn_grace")>0.0 or recent_turn):
    # El atlas se refleja con el perfil. Conservar el ángulo al invertir en pleno giro.
    timers.mfu_turn=MFU_TURN_SECONDS-remaining("mfu_turn")
    timers.mfu_turn_repeat=MFU_TURN_REPEAT_SECONDS
   elif ending_turn and moving==side:
    timers.erase("mfu_turn")
    stride=(11.0 if run_blend>=0.5 else 13.0)/16.0
   timers.erase("turn_grace")
 else:
  timers.erase("mfu_brake")
  timers.erase("mfu_turn")
  timers.erase("mfu_turn_repeat")
  timers.erase("turn_grace")
 if moving and focus_enemy.is_empty() and remaining("attack")+remaining("dash")<=0 and (not grounded or guarding or pace*moving>=0): side=moving
 if jump_requested and action_ready():
  combat_sound.emit(&"jump",1.)
  timers.erase("run_tap")
  timers.erase("run_released")
  vy=MFU_JUMP_SPEED if playing_beta() else JUMP_SPEED
  if playing_beta():
   mfu_jump_rate=1.0
   if stride_visible() and moving*pace>0.0:
    mfu_jump_rate=lerpf(MFU_TROT_JUMP_RATE,MFU_SPRINT_JUMP_RATE,run_blend)
  if hero==1:
   eva_air_speed=pace*lerpf(WALK_SPEED,SPRINT_SPEED,run_blend) if stride_visible() else 0.0
  grounded=false
  jump_peak=0.0
  if remaining("buffer")>0.:
   timers.buffer=0.
   attack(buffered_heavy)
 # Separar los impulsos incluso si ambos toques llegaron durante la flexión.
 if not grounded and remaining("second_jump")>0.0 and air_time>=0.13:
  timers.erase("second_jump")
  if jump_slot>=0 and action_ready(false,true):
   vault_flash_pending=true
   for e:Dictionary in foes:
    if start_vault(e): break
   vy=MFU_JUMP_SPEED if playing_beta() else JUMP_SPEED
   if not vaulting(): combat_sound.emit(&"jump",1.)
 var space:float=free_distance(moving) if moving else INF
 if not camp_target.is_empty() and (space<absf(seat_x-x) or not grounded or remaining("flinch")>0.):
  camp_target=""
  moving=0
 if grounded and space<.012: moving=0
 if ending_dash and grounded and moving!=0 and moving==side and action_ready():
  # Continuar con la misma pierna adelantada en el primer paso tras el dash.
  gait=1.0
  pace=float(moving)
  stride=0.0
 var old_stride:=stride
 # El avance integra dos posiciones de la misma curva. Durante el impacto
 # solo ha transcurrido cut_dt desde la posición anterior del arma.
 var travel_dt:float=cut_dt if grounded and remaining("attack")>0. else dt
 var dx:float=0. if absorbing else travel_step(travel_dt)
 if remaining("dash")>0. or (remaining("flinch")>0. and remaining("cut_hold")==0.): step_velocity=0.
 if absf(step_velocity)>.001:
  var friction:float=16. if step_velocity*side<0. else 12.
  var next:float=step_velocity*exp(-friction*cut_dt)
  dx+=(step_velocity-next)/friction
  step_velocity=next
 if not absorbing and remaining("flinch")>0.:
  for event:Dictionary in fx:
   if not event.has("strike_ms"): continue
   # Retroceso tras la pausa, limitado por las mismas colisiones del paso.
   var age:float=.32-remaining("flinch")
   var force:float=.19 if event.heavy else .09
   dx+=event.axis.x*force*(exp(-22.*maxf(0.,age-dt))-exp(-22.*age))
 if vaulting() and remaining("dash")<=0.0: dx=0.0
 if remaining("mfu_dash_pose")>0.0 and remaining("dash")==0.0:
  if side!=previous_side or not action_ready(false,true) or charge_held or guarding or remaining("mfu_brake")>0.0:
   timers.erase("mfu_dash_pose")
 if dx!=0. and remaining("dash")<=0.:
  if dx*moving<=0.: space=free_distance(signf(dx))
  if is_finite(space):
   var step:float=signf(dx)*minf(absf(dx),approach_step(space,dt))
   if grounded and stride_visible():
    stride=fposmod(stride+(step-dx)*side/stride_length(),1.)
   dx=step
 var previous_x:float=x
 if not camp_target.is_empty() and absf(dx)>=absf(seat_x-x):
  finish_camp_walk()
 else:
  x=clampf(x+dx,realm.limits.x,realm.limits.y)
 realm.locate(self)
 update_stamina(dt,running and run_blend>0. and grounded and stride_visible() and x!=previous_x and remaining("dash")<=0.)
 if grounded and stride_visible() and floori(old_stride*2.)!=floori(stride*2.):
  combat_sound.emit(&"step",lerpf(.94,1.09,run_blend))

 var was:=grounded
 # El tablero solo sostiene al jugador si ya estaba a su altura o por encima.
 var floor_height:float=support_height()
 if remaining("platform_drop")>0. and remaining("platform_drop")<=1.: floor_height=0.
 # La caída empieza al completar el desplazamiento, aunque siga la pose del dash.
 var air_dash:bool=not grounded and remaining("eva_dash")>0.0
 var vertical_dt: float = 0.0 if air_dash else dt
 if not grounded and playing_beta():
  vertical_dt*=MFU_FALL_RATE if vy<0.0 else MFU_RISE_RATE
 if vaulting(): advance_vault()
 else:
  var gravity:float=FALL_GRAVITY if vy<0 else 23.0
  vy-=gravity*vertical_dt
  y+=vy*vertical_dt
 grounded=not air_dash and y<=floor_height
 if grounded:
  air_time=0
  if not was: contact_arc=clampf((9.9-vy)/19.8,0,1)
  y=floor_height
  vy=0
  if not was:
   if remaining("dash")==0.0: timers.erase("mfu_dash_pose")
   second_jump_ready=false
   timers.erase("second_jump")
   vault_flash_pending=false
   mfu_jump_rate=1.0
   combat_sound.emit(&"land",1.)
   if remaining("platform_drop")>0.:
    timers.erase("platform_drop")
    timers.drop_recovery=DROP_RECOVERY
   timers.land=MFU_LAND_SECONDS if playing_beta() else 0.18
   # Aprovechar la flexión del aterrizaje también al pulsar justo después.
   if playing_beta(): timers.landing_grace=MFU_LAND_SECONDS+0.10
   stride=0.0
   gait=absf(pace)
 else:
  air_time+=dt
  jump_peak=maxf(jump_peak,y)
 if duel.ranged and not duel.released and remaining("attack")>0.:
  var shot_age:float=phase()-Duel.impact(strong)
  if shot_age>=0.: release_shot()
  elif duel.aerial or duel.magic_flight(shot_age)>0.: aim_shot()
 var close:=false
 for e:Dictionary in foes:

  if tile and e.hp>0 and absf(e.x-x)>18.: continue
  advance_rival(e,dt,queued_age,previous_x)
  if not world_running(): return
  if vault_flash_pending: start_vault(e)
  if e.hp>0:
   if absf(e.x-x)<3.3: close=true
 if queued_age>=0. and remaining("parry_cd")<=PARRY_EPSILON: start_parry(queued_age)
 atlas.update_arrival(x,dt)
 var idle_now:=grounded and not moving and gait==0 and not guarding and focus_enemy.is_empty()
 if playing_beta():
  if (axe_out and combat_arm()==KATANA_ARM) or mfu_wounded() or moving or x!=previous_x or not action_ready() or guarding or charge_held or remaining("stand")>0.0:
   rest_time=0.0
  elif panel.is_empty():
   rest_time+=dt
   if absf(rest_time-MFU_REST_DELAY)<0.000001:
    rest_time=MFU_REST_DELAY
 elif idle_now and not close and remaining("attack")+remaining("dash")+remaining("flinch")+remaining("guard_raise")+remaining("heal")==0:
  rest_time+=dt
 else: rest_time=0.0
 var lead_target:float=side*0.65+(0.0 if close or (grounded and gait>0.0 and not stride_visible()) else lerpf(0.36,1.13,run_blend)*pace)
 camera_lead=lerpf(camera_lead,lead_target,1.0-exp(-6.5*dt))
 var framing:float=camera_lead if focus_enemy.is_empty() else (focus_enemy.x-x)*.42
 lock_offset=framing if focus_enemy.is_empty() else lerpf(lock_offset,framing,1.-exp(-12.*dt))
 var aim:float=x+lock_offset
 cam.x=lerpf(cam.x,aim if tile else clampf(aim,Atlas.FOREST_EDGE+3.,Atlas.REFUGE.limits.y),1-exp(-6.2*dt))
 # En el Valle y los bosques el camino sube y baja dentro del encuadre.
 var rise:float=0.
 if not fixed_horizon():
  rise=realm.elevation(x)+maxf(0.0,y-0.18)*0.37
  if not tile: rise+=maxf(0.0,y-PLATFORM_HEIGHT)*0.63
 cam.y=lerpf(cam.y,camera_height()+rise,1-exp(-4.4*dt))
 unit=REFUGE_UNIT

func verify_action_windows()->void:
 var jump_event:=InputEventAction.new()
 jump_event.action=&"jump"
 jump_event.pressed=true
 hero=0
 auto_move=0
 for hz:int in [30,60,120]:
  var dt:float=1./hz
  hero=1
  spawn()
  var tap: InputEventAction = InputEventAction.new()
  tap.action=TOGGLE_GAIT
  equipped_blessings.fill(-1)
  for pressed:bool in [true,false,true,false]:
   tap.pressed=pressed
   _unhandled_input(tap)
  dodge_roll(true)
  assert(remaining("dash")==0. and stamina==STAMINA_MAX)
  equipped_blessings[0]=Blessing.DASH
  tap.pressed=true
  _unhandled_input(tap)
  assert(running and remaining("dash")==0.0)
  tap.pressed=false
  _unhandled_input(tap)
  for tick: int in range(hz/2): _physics_process(dt)
  tap.pressed=true
  _unhandled_input(tap)
  assert(remaining("dash")==0.0)
  tap.pressed=false
  _unhandled_input(tap)
  _physics_process(dt)
  tap.pressed=true
  _unhandled_input(tap)
  assert(remaining("eva_dash")==ROLL_SECONDS and remaining("dash")==ROLL_SECONDS)
  assert(is_equal_approx(stamina,STAMINA_MAX*0.85))
  tap.pressed=false
  _unhandled_input(tap)
  spawn()
  stamina=EVA_DASH_COST-1.0
  dodge_roll(true)
  assert(remaining("dash")==0.0 and stamina==EVA_DASH_COST-1.0)
  stamina=EVA_DASH_COST
  dodge_roll(true)
  assert(remaining("eva_dash")==ROLL_SECONDS and stamina==0.0 and exhausted)
  for falling: bool in [false,true]:
   spawn()
   _unhandled_input(jump_event)
   _physics_process(dt)
   while falling and vy>0.0: _physics_process(dt)
   assert(not grounded)
   dodge_roll()
   assert(remaining("dash")==0.0)
   var before_vy: float = vy
   var before_air: float = air_time
   for pressed: bool in [true,false,true,false]:
    tap.pressed=pressed
    _unhandled_input(tap)
   assert(remaining("eva_dash")==0.0 and stamina==STAMINA_MAX)
   assert(vy==before_vy)
   _physics_process(dt)
   assert(air_time>before_air and vy<before_vy)
   while not grounded: _physics_process(dt)
   assert(y==0.0)
  var saved_profile: Dictionary = profile
  var saved_female: bool = female
  hero=0
  female=true
  var look: Array = BASE_LOOK.duplicate()
  look[0]=1
  profile={"look":look,"mfu_base":look.duplicate()}
  spawn()
  assert(rest_time==0.0)
  rest_time=MFU_REST_DELAY-dt-1e-10
  _physics_process(dt)
  assert(rest_time>=MFU_REST_DELAY)
  panel="inventory"
  _physics_process(dt)
  assert(is_equal_approx(rest_time,MFU_REST_DELAY))
  panel=""
  rest_time=MFU_REST_DELAY+7.5/24.
  interrupt_rest()
  assert(reversing_rest and is_equal_approx(remaining("stand"),MFU_STAND_SECONDS*.5))
  spawn()
  rest_time=MFU_REST_DELAY+1.0
  auto_move=-1
  _physics_process(dt)
  assert(not reversing_rest and remaining("stand")>0.0 and moving==0 and rest_time==0.0)
  auto_move=0
  spawn()
  rest_time=MFU_REST_DELAY+1.0
  var before_hit: int = life
  hurt(3)
  assert(life==before_hit-3 and remaining("stand")>0.0 and rest_time==0.0)
  spawn()
  rest_time=MFU_REST_DELAY+1.0
  _unhandled_input(jump_event)
  assert(rest_time==0.0 and after_stand==&"jump" and not jump_pending)
  for tick: int in range(ceili(MFU_STAND_SECONDS*hz)):
   _physics_process(dt)
  assert(remaining("stand")<0.000001)
  for tick: int in range(ceili(MFU_CROUCH_SECONDS*hz)):
   _physics_process(dt)
   assert(jump_pending and grounded and y==0.0 and vy==0.0)
  _physics_process(dt)
  assert(not grounded)
  var flight: float = dt
  var peak: float = y
  var rise: float = dt
  dodge_roll()
  assert(remaining("dash")==0.0 and stamina==STAMINA_MAX)
  while not grounded and flight<1.0:
   _physics_process(dt)
   flight+=dt
   if y>peak:
    peak=y
    rise=flight
  assert(grounded and absf(rise-MFU_JUMP_SPEED/23.0/1.2)<=dt)
  assert(is_equal_approx(remaining("land"),0.225))
  assert(absf(peak-JUMP_SPEED*JUMP_SPEED*0.90/46.0)<MFU_JUMP_SPEED*dt)
  assert(absf(flight-rise-sqrt(2.0*peak/FALL_GRAVITY)/1.265)<2.0*dt)
  _unhandled_input(jump_event)
  while remaining("land")>dt+0.000001:
   _physics_process(dt)
   assert(grounded and not jump_pending)
  _physics_process(dt)
  assert(not grounded and vy>0.0)
  while not grounded: _physics_process(dt)
  while remaining("land")>0.0: _physics_process(dt)
  assert(grounded)
  _unhandled_input(jump_event)
  _physics_process(dt)
  assert(not grounded and vy>0.0)
  for double_jump:bool in [false,true]:
   spawn()
   equipped_blessings[1]=Blessing.DOUBLE_JUMP if double_jump else -1
   perform_action(&"jump")
   for tick:int in range(ceili((MFU_CROUCH_SECONDS+0.20)*hz)): _physics_process(dt)
   if double_jump:
    perform_action(&"jump")
    _physics_process(dt)
    assert(vy>MFU_JUMP_SPEED*0.8)
   var dash_height:float=y
   var dash_start:float=x
   for pressed:bool in [true,false,true,false]:
    tap.pressed=pressed
    _unhandled_input(tap)
   assert(remaining("eva_dash")==MFU_DASH_SECONDS and stamina==STAMINA_MAX*0.70)
   while remaining("eva_dash")>dt:
    _physics_process(dt)
    assert(y==dash_height and vy==0.0 and not grounded)
   assert(is_equal_approx(absf(x-dash_start),ROLL_DISTANCE*travel_factor()))
   _physics_process(dt)
   assert(y<dash_height and vy<0.0)
  equipped_blessings[1]=-1
  spawn()
  perform_action(&"jump")
  while grounded or vy>0.0: _physics_process(dt)
  stamina=MFU_AIR_DASH_COST-1.0
  dodge_roll(true)
  assert(remaining("dash")==0.0 and stamina==MFU_AIR_DASH_COST-1.0)
  stamina=MFU_AIR_DASH_COST
  dodge_roll(true)
  assert(remaining("eva_dash")==MFU_DASH_SECONDS and exhausted and stamina==0.0)
  var release:=InputEventAction.new()
  release.action=&"jump"
  for delay:float in [0.0,0.06,0.40,0.55]:
   equipped_blessings[1]=-1 if delay==0. else Blessing.DOUBLE_JUMP
   spawn()
   _unhandled_input(jump_event)
   if delay<0.5: _unhandled_input(release)
   var impulses:int=0
   var second_start:float=0.0
   var second_height:float=0.0
   for tick:int in range(2*hz):
    if tick==ceili(delay*hz) or (delay<0.5 and tick==ceili(0.45*hz)):
     if delay>0.5: _unhandled_input(release)
     _unhandled_input(jump_event)
     _unhandled_input(release)
    var previous_vy:float=vy
    var previous_y:float=y
    _physics_process(dt)
    if not grounded and vy>previous_vy:
     impulses+=1
     if impulses==2: second_start=previous_y
    if impulses==2: second_height=maxf(second_height,y-second_start)
    if grounded and not jump_pending: break
   assert(grounded and impulses==(2 if jump_slot>=0 else 1))
   if impulses==2: assert(is_equal_approx(second_height,peak))
  # La caída admite el doble salto solo antes de perder el 30 % de la altura, y una única vez.
  for late:bool in [false,true]:
   spawn()
   _unhandled_input(jump_event)
   var drop_limit:float=SECOND_JUMP_FALL_LIMIT if late else SECOND_JUMP_FALL_LIMIT*0.5
   while jump_pending or vy>0.0 or jump_peak-y<jump_peak*drop_limit: _physics_process(dt)
   assert(not grounded and (jump_peak-y>=jump_peak*SECOND_JUMP_FALL_LIMIT)==late)
   _unhandled_input(jump_event)
   _physics_process(dt)
   assert((vy>0.0)!=late)
   while vy>0.0: _physics_process(dt)
   _unhandled_input(jump_event)
   _physics_process(dt)
   assert(vy<=0.0)
  equipped_blessings[1]=-1
  # Soltar durante la flexión o la subida conserva la altura del salto completo.
  for hold:float in [-MFU_CROUCH_SECONDS,0.0,0.12]:
   spawn()
   _unhandled_input(jump_event)
   for tick:int in range(ceili((MFU_CROUCH_SECONDS+hold)*hz)):
    _physics_process(dt)
   _unhandled_input(release)
   var released_peak: float = y
   for tick:int in range(hz):
    _physics_process(dt)
    released_peak=maxf(released_peak,y)
    if grounded and not jump_pending: break
   assert(grounded and is_equal_approx(released_peak,peak))
  for sprint:bool in [false,true]:
   spawn()
   auto_move=1
   if sprint: Input.action_press(TOGGLE_GAIT)
   for tick:int in range(hz/3): _physics_process(dt)
   _unhandled_input(jump_event)
   for tick:int in range(ceili(MFU_CROUCH_SECONDS*hz)+1): _physics_process(dt)
   if sprint: Input.action_release(TOGGLE_GAIT)
   assert(not grounded and is_equal_approx(mfu_jump_rate,1.30 if sprint else 1.10))
  auto_move=0
  spawn()
  for axis: int in [-1,0,1]:
   grounded=false
   moving=axis
   pace=float(axis)
   air_time=0.0
   assert(is_equal_approx(travel_step(dt),travel_factor()*axis*RUN_SPEED*0.8*dt))
   air_time=0.45
   assert(is_equal_approx(travel_step(dt),travel_factor()*axis*4.85*0.8*dt))
  spawn()
  _unhandled_input(jump_event)
  request_attack(false)
  for tick: int in range(ceili(MFU_CROUCH_SECONDS*hz)+1):
   _physics_process(dt)
  assert(not grounded and duel.aerial and remaining("attack")>0.0)
  var roll_key:InputEventKey=InputMap.action_get_events(&"dodge_roll")[0].duplicate()
  roll_key.pressed=true
  for delay:String in ["land","dash_cd","flinch"]:
   spawn()
   timers[delay]=MFU_LAND_SECONDS if delay=="land" else .08
   _unhandled_input(roll_key)
   assert(remaining("dash")==0.0)
   for tick:int in range(ceili(remaining(delay)/dt)+1):
    _physics_process(dt)
    if remaining("dash")>0.0: break
   assert(remaining("dash")==MFU_ROLL_SECONDS and stamina==STAMINA_MAX-ROLL_COST)
  spawn()
  _unhandled_input(roll_key)
  assert(remaining("dash")==MFU_ROLL_SECONDS and roll_progress()==0.0)
  timers.dash=MFU_ROLL_SECONDS*0.5
  assert(is_equal_approx(roll_progress(),0.5))
  for axis: int in [-1,1]:
   spawn()
   var blocker: Dictionary = foes[0]
   blocker.arrival=0.0
   blocker.x=x+axis*creature_gap(blocker)
   auto_move=axis
   assert(not stride_visible() and is_zero_approx(free_distance(axis)))
   for pressed: bool in [true,false,true,false]:
    tap.pressed=pressed
    _unhandled_input(tap)
   assert(remaining("eva_dash")==MFU_DASH_SECONDS and side==axis)
   assert(is_inf(free_distance(axis)) and stamina==STAMINA_MAX-EVA_DASH_COST)
  auto_move=0
  spawn()
  dodge_roll(true)
  assert(remaining("dash")==0.0 and stamina==STAMINA_MAX)
  auto_move=1
  pace=1.0
  gait=1.0
  run_blend=1.0
  dodge_roll(true)
  assert(remaining("dash")==0.0 and stamina==STAMINA_MAX)
  run_blend=0.0
  dodge_roll(true)
  assert(remaining("dash")==MFU_DASH_SECONDS and remaining("eva_dash")==MFU_DASH_SECONDS and roll_progress()==0.0)
  assert(is_equal_approx(remaining("dash_cd"),ROLL_SECONDS+.12) and stamina==STAMINA_MAX-EVA_DASH_COST)
  auto_move=0
  for dash: bool in [false,true]:
   var duration: float = roll_duration(dash)
   var distance: float = 0.0
   for tick: int in range(1,ceili(duration*hz)):
    timers.dash=duration-tick*dt
    timers.eva_dash=timers.dash if dash else 0.0
    distance+=travel_step(dt)
   assert(is_equal_approx(absf(distance),travel_factor()*(3.2 if dash else 4.16)))
  auto_move=side
  var exit_x: float = x
  _physics_process(dt)
  assert(remaining("dash")==0.0 and stride_visible() and (x-exit_x)*side>0.0)
  assert(remaining("mfu_dash_pose")>0.0 and action_ready())
  assert(stride<1.0/24.0)
  auto_move=-side
  _physics_process(dt)
  assert(side==auto_move and remaining("mfu_turn")==MFU_TURN_SECONDS)
  assert(remaining("mfu_dash_pose")==0.0)
  for tick:int in range(ceili(MFU_TURN_SECONDS*hz)): _physics_process(dt)
  assert(remaining("mfu_turn")==0.0 and stride_visible() and side==auto_move)
  auto_move=0
  var stopped_x:float=x
  _physics_process(dt)
  assert(remaining("mfu_brake")==MFU_TROT_BRAKE_SECONDS and x==stopped_x and not stride_visible())
  auto_move=side
  _physics_process(dt)
  assert(remaining("mfu_brake")==0.0)
  auto_move=-side
  _physics_process(dt)
  assert(side==auto_move and remaining("mfu_turn")==MFU_TURN_SECONDS)
  auto_move=0
  var pivot_x:float=x
  _physics_process(dt)
  assert(x==pivot_x and remaining("mfu_turn")>0.)
  auto_move=-side
  _physics_process(dt)
  assert(side==auto_move and is_equal_approx(remaining("mfu_turn"),2.*dt))
  auto_move=0
  settle()
  profile=saved_profile
  female=saved_female
  hero=1
  var walk_distance: float = 0.0
  for direction_input: int in [0,-1,1,-1,1]:
   spawn()
   auto_move=direction_input
   var sprinting: bool = walk_distance>0.0
   run_blend=float(sprinting)
   gait=absf(float(direction_input))
   pace=float(direction_input)
   var start_x: float = x
   _unhandled_input(jump_event)
   _physics_process(dt)
   assert(not grounded)
   if sprinting:
    assert(is_equal_approx(eva_air_speed,direction_input*SPRINT_SPEED))
    auto_move=0
   while not grounded:
    _physics_process(dt)
   var distance: float = absf(x-start_x)
   assert(signf(x-start_x)==direction_input)
   if sprinting:
    assert(distance>walk_distance)
   elif direction_input==1:
    walk_distance=distance
  run_blend=0.0
  hero=0
  auto_move=0
  spawn()
  var spam:=InputEventAction.new()
  spam.pressed=true
  var previous:int=serial
  for tick:int in range(2*hz):
   spam.action=COMBAT_INPUTS[1+tick%5]
   _unhandled_input(spam)
   _physics_process(dt)
  assert(serial==previous+1 and drinks==3 and remaining("buffer")==0.)
  assert(remaining("dash_cd")+remaining("parry_cd")==0.)
  for tick:int in range(ceili(RAPID_PRESS_GAP*hz)): _physics_process(dt)
  spam.action=&"light_attack"
  _unhandled_input(spam)
  assert(serial==previous+2)
  for attacking:bool in [false,true]:
   spawn()
   x=-13.
   var attacker:Dictionary=foes[0]
   attacker.x=x+1.6
   attacker.arrival=0.
   attacker.clock=CLAW_START-.04
   if attacking: attack(false)
   timers.burst=RAPID_PRESS_GAP
   _unhandled_input(roll_key)
   if attacking:
    assert(remaining("dash")==0. and remaining("roll_buffer")>0.)
    assert(remaining("attack")>0. and stamina==STAMINA_MAX)
   else: assert(remaining("dash")>0. and remaining("attack")==0. and stamina==STAMINA_MAX-ROLL_COST)
  spawn()
  for hit:int in range(1,4):
   attack(false)
   assert(combo==hit)
   while remaining("attack")>.13: _physics_process(dt)
   if hit==3:
    energy=effect(4)
    request_attack(false)
    assert(remaining("buffer")>0.)
    for tick:int in range(ceili(.14*hz)+1):
     _physics_process(dt)
     if combo==1: break
   else:
    while remaining("attack")>0.: _physics_process(dt)
  assert(combo==1 and remaining("attack")>0.)
  spawn()
  for tick:int in range(hz*3): update_stamina(dt,true)
  assert(absf(stamina-16.)<.001)
  for tick:int in range(hz): update_stamina(dt,true)
  assert(exhausted and stamina==0.)
  dodge_roll()
  assert(remaining("dash")==0.)
  auto_move=0
  for tick:int in range(hz*4): _physics_process(dt)
  assert(not exhausted and stamina==STAMINA_MAX)
  spawn()
  var initial:float=energy
  _unhandled_input(jump_event)
  dodge_roll()
  assert(jump_pending and energy==initial)
  _physics_process(dt)
  assert(not grounded)
  request_attack(false)
  if female:
   assert(duel.aerial and remaining("attack")>0.)
   initial-=attack_cost(false)
  assert(energy==initial)
  while not grounded:
   var before_input:float=energy
   dodge_roll()
   start_parry()
   drink()
   assert(energy==before_input and drinks==3 and not parrying() and remaining("dash")==0.)
   _physics_process(dt)
  while remaining("land")>0.:
   dodge_roll()
   _unhandled_input(jump_event)
   assert(not jump_pending and remaining("dash")==0.)
   _physics_process(dt)
  dodge_roll()
  assert(remaining("dash")==ROLL_SECONDS)
  while remaining("dash")>0.:
   _unhandled_input(jump_event)
   request_attack(true)
   start_parry()
   assert(not jump_pending and not parrying() and remaining("attack")==0.)
   _physics_process(dt)
  assert(grounded)
  spawn()
  attack(false)
  var first:int=serial
  request_attack(true)
  assert(remaining("buffer")==0.)
  dodge_roll()
  start_parry()
  _unhandled_input(jump_event)
  assert(not jump_pending and not parrying() and remaining("dash")==0.)
  while remaining("attack")>.14: _physics_process(dt)
  request_attack(false)
  request_attack(true)
  for tick:int in range(hz): _physics_process(dt)
  assert(serial==first+1 and not strong and remaining("buffer")==0.)
  spawn()
  start_parry()
  assert(parrying())
  while parrying():
   request_attack(false)
   dodge_roll()
   _unhandled_input(jump_event)
   assert(not jump_pending and remaining("attack")+remaining("dash")==0.)
   _physics_process(dt)
  assert(remaining("parry_cd")>0.)
  attack(true)
  assert(strong and remaining("attack")>0.)

 equipped_blessings.fill(-1)

func verify()->void:
 assert(tile==0 and is_mfu() and life==max_life and max_life==BASE_LIFE)
 var original_time:float=elapsed
 var original_panel:String=panel
 for minute:int in [300,480,720,900,1200]:
  elapsed=(minute-DAY_START+DAY_LENGTH)*SECONDS_PER_WORLD_MINUTE
  assert(is_zero_approx(phase_progress(day_phase())))
  assert(day_phase()==[300,480,720,900,1200].find(minute))
 elapsed=(DAY_LENGTH-DAY_START)*SECONDS_PER_WORLD_MINUTE
 panel="map"
 assert(is_equal_approx(phase_progress(day_phase()),4.0/9.0))
 assert(day_minutes()==0.0 and day_phase()==4)
 _physics_process(1.0)
 assert(day_minutes()==1.0/SECONDS_PER_WORLD_MINUTE and day_phase()==4)
 panel=original_panel
 elapsed=original_time
 seated=true
 camp_menu()
 for i:int in range(DAY_PHASES.size()):
  choose(2)
  assert(panel=="day_phase" and focus==day_phase())
  choose(i)
  assert(panel=="camp" and day_phase()==i and elapsed==original_time)
 choose(2)
 close_pause_panel()
 assert(panel=="camp" and focus==2 and day_phase()==4)
 close_pause_panel()
 day_offset=0.0
 panel=original_panel
 var toggle:=InputEventKey.new()
 toggle.keycode=KEY_SHIFT
 toggle.pressed=true
 toggle.shift_pressed=true
 assert(not running and run_blend==0.0)
 _unhandled_input(toggle)
 assert(running and run_blend==1.0)
 toggle.echo=true
 _unhandled_input(toggle)
 assert(running)
 toggle.echo=false
 toggle.pressed=false
 _unhandled_input(toggle)
 assert(not running and run_blend==0.0)
 var motion_stage:Node=get_node("Stage")
 for hz:int in [60,120]:
  settle()
  moving=1
  for tick:int in range(hz): travel_step(1.0/hz)
  assert(motion_stage.player_frame()==28)
  var start_phase:float=stride
  var distance:float=0.0
  for tick:int in range(hz): distance+=travel_step(1.0/hz)
  assert(is_equal_approx(distance,WALK_SPEED*travel_factor()))
  assert(absf(stride-fposmod(start_phase+distance/CYCLE,1.0))<0.0001)
  moving=0
  var stopped:float=travel_step(1.0/hz)
  assert(stopped==0.0 and pace==0.0 and gait==0.0 and stride==0.0)
  for tap:int in range(36):
   moving=-1 if tap<12 else (1 if tap<24 or tap%2==0 else -1)
   for tick:int in range((1+tap%4)*int(hz/60.0)):
    var adjustment:float=travel_step(1.0/hz)
    assert(adjustment==0.0 and motion_stage.player_frame()==0)
   assert(gait>0.0 and stride==0.0)
   moving=0
   stopped=travel_step(1.0/hz)
   assert(motion_stage.player_frame()==0)
   assert(stopped==0.0 and pace==0.0 and gait==0.0 and stride==0.0 and push_time==0.0)
 var stick:=InputEventJoypadButton.new()
 stick.button_index=JOY_BUTTON_LEFT_STICK
 stick.pressed=true
 _unhandled_input(stick)
 assert(running)
 moving=1
 for tick:int in range(120): travel_step(1.0/120.0)
 assert(is_equal_approx(travel_step(1.0/120.0)*120.0,SPRINT_SPEED*travel_factor()))
 stick.pressed=false
 _unhandled_input(stick)
 assert(not running)
 for tick:int in range(30): travel_step(1.0/120.0)
 assert(is_equal_approx(travel_step(1.0/120.0)*120.0,WALK_SPEED*travel_factor()))
 var prior_profile: Dictionary = profile
 var prior_actor: int = hero
 var prior_female: bool = female
 hero=0
 female=true
 var beta_look: Array = BASE_LOOK.duplicate()
 beta_look[0]=1
 profile={"look":beta_look,"mfu_base":beta_look.duplicate()}
 var beta_start: float = stride
 var beta_distance: float = 0.0
 for tick: int in range(120): beta_distance+=travel_step(1.0/120.0)
 assert(is_equal_approx(beta_distance,WALK_SPEED*travel_factor()))
 assert(absf(stride-fposmod(beta_start+beta_distance*0.60/CYCLE,1.0))<0.0001)
 running=true
 for tick: int in range(30): travel_step(1.0/120.0)
 beta_start=stride
 beta_distance=0.0
 for tick: int in range(120): beta_distance+=travel_step(1.0/120.0)
 var full_speed_distance: float = SPRINT_SPEED*travel_factor()
 assert(is_equal_approx(beta_distance,full_speed_distance*0.85))
 assert(absf(stride-fposmod(beta_start+full_speed_distance*0.60/RUN_CYCLE,1.0))<0.0001)
 running=false
 run_blend=0.0
 profile=prior_profile
 hero=prior_actor
 female=prior_female
 moving=0
 settle()
 var key:=InputEventKey.new()
 key.pressed=true
 key.keycode=KEY_F6
 _input(key)
 assert(vitals.demo==0)
 for i:int in range(420):
  vitals.advance(1.0/60,1,1)
  if i==70: assert(vitals.hit>0 and vitals.trail>vitals.hp)
  if i==155: assert(vitals.hp<0.2 and vitals.stamina<0.15)
  if i==259: assert(vitals.heal>0 and vitals.hp>0.5)
 assert(vitals.demo<0 and vitals.hp>0.99 and life==max_life and energy==BASE_ENERGY)
 hurt(3)
 assert(life==max_life-3)
 hurt(life-1)
 assert(life==1)
 for tick:int in range(120):
  _physics_process(1./60.)
  vitals.advance(1./60.,float(life)/max_life,1.)
 assert(life==1 and is_equal_approx(vitals.hp,1.0/max_life) and vitals.heal==0.)
 var flask_event:=InputEventAction.new()
 flask_event.action=&"use_flask"
 flask_event.pressed=true
 _unhandled_input(flask_event)
 drink()
 assert(drinks==2 and life==1)
 for tick:int in range(60): _physics_process(1./60.)
 assert(life==mini(max_life,1+effect(3)))
 drink()
 for tick:int in range(60): _physics_process(1./60.)
 assert(life==max_life and drinks==1)
 _unhandled_input(flask_event)
 assert(drinks==0 and remaining("heal")>0 and remaining("sip")>0)
 for tick:int in range(60): _physics_process(1./60.)
 drink()
 assert(life==max_life and drinks==0 and remaining("heal")==0)
 drinks=3
 _input(key)
 _input(key)
 assert(vitals.demo<0)
 print("PASS HUD animado, daño persistente, frascos y F6")
 key.keycode=KEY_M
 _input(key)
 assert(panel=="map" and life==max_life)
 await get_tree().process_frame
 var click:=InputEventMouseButton.new()
 var eva_x: float = PEOPLE[EVA_SLOT]
 assert(not atlas.targets.values().has(MERCHANT))
 click.position=Vector2(atlas.screen_x(eva_x),430)+atlas_offset()
 click.button_index=MOUSE_BUTTON_LEFT
 click.pressed=true
 _input(click)
 click.pressed=false
 _input(click)
 assert(is_equal_approx(atlas.pins[atlas.region],eva_x))
 await get_tree().process_frame
 var eva_icon:Vector2=atlas.targets.find_key(eva_x)
 click.position=eva_icon+Vector2(16,0)+atlas_offset()
 click.pressed=true
 _input(click)
 click.pressed=false
 _input(click)
 assert(atlas.pins[atlas.region]==eva_x)
 atlas.magnify(4,800)
 atlas.pan(MERCHANT)
 assert(is_equal_approx(atlas.world_x(Atlas.PLAN.end.x),atlas.bounds().y))
 await get_tree().process_frame
 atlas.pan(atlas.bounds().x)
 assert(is_equal_approx(atlas.world_x(Atlas.PLAN.position.x),atlas.bounds().x))
 await get_tree().process_frame
 atlas.magnify(0.25,800)
 _input(key)
 assert(panel=="")
 atlas.update_arrival(x,0.01)
 assert(atlas.arrival_time==0)
 atlas.update_arrival(eva_x,0.01)
 assert(atlas.arrival_time==Atlas.MESSAGE_DURATION and not atlas.pins.has(atlas.region))
 atlas.update_arrival(eva_x,3.0)
 assert(atlas.arrival_time==0)
 atlas.update_arrival(x,0.01)
 atlas.update_arrival(eva_x,0.01)
 assert(atlas.arrival_time==0)
 await get_tree().process_frame
 _input(key)
 click.pressed=true
 _input(click)
 click.pressed=false
 _input(click)
 assert(atlas.pins.has(atlas.region))
 click.button_index=MOUSE_BUTTON_RIGHT
 click.pressed=true
 _input(click)
 assert(atlas.pins.is_empty() and atlas.arrival_time==0)
 print("PASS Aviso de llegada")
 _input(key)
 print("PASS Atlas, zoom, límites, destino y HUD")
 transform_into(1)
 shop(0)
 var store_click:=InputEventMouseButton.new()
 store_click.button_index=MOUSE_BUTTON_LEFT
 store_click.pressed=true
 var store_balance:int=souls
 for page:int in range(4):
  await get_tree().process_frame
  await get_tree().process_frame
  assert(focus==page*SHOP_ROWS and boxes.size()==equipment_ids.size())
  for i:int in range(boxes.size()):
   assert(boxes[i].has_area()==(i/SHOP_ROWS==page))
   if boxes[i].has_area(): assert(Rect2(54,225,465,410).encloses(boxes[i]))
  store_click.position=store_pager(1).get_center()
  _input(store_click)
 for category:int in [2,5,0]:
  store_click.position=store_tab(category).get_center()
  _input(store_click)
  assert(slot==category and panel=="shop" and souls==store_balance)
 for direction:int in [-1,1]:
  for category:int in range(SLOTS.size()):
   assert(not bag_key(direction).intersects(store_tab(category)))
  store_click.position=bag_key(direction).get_center()
  get_viewport().push_input(store_click,true)
  assert(slot==(SLOTS.size()-1 if direction<0 else 0) and panel=="shop" and souls==store_balance)
 print("PASS Armería, páginas y categorías sin compra accidental")
 choose(3)
 shop(0,true)
 var inventory_time:float=elapsed
 var saved_move:int=auto_move
 auto_move=1
 _physics_process(1.0/60.0)
 auto_move=saved_move
 assert(elapsed>inventory_time and moving==0 and panel=="inventory")
 assert(equipment_ids.size()==7 and focus==0 and equipment_ids[0]==3)
 await get_tree().process_frame
 await get_tree().process_frame
 assert(boxes.size()==equipment_ids.size())
 for i:int in range(boxes.size()):
  var area:=Rect2(54,100,465,706)
  assert(boxes[i].has_area() and area.encloses(boxes[i]))
  for j:int in range(i):
   assert(not boxes[i].intersects(boxes[j]))
 var tab_click:=InputEventMouseButton.new()
 tab_click.pressed=true
 tab_click.button_index=MOUSE_BUTTON_LEFT
 for target_page:int in range(PAGES_BAG.size()-1,-1,-1):
  assert(not bag_tab(target_page).intersects(bag_key(1)))
  tab_click.position=bag_tab(target_page).get_center()
  _input(tab_click)
  assert(bag_page==target_page)
 print("PASS Inventario, zonas de selección y clic en pestañas")
 key.keycode=KEY_DOWN
 _input(key)
 assert(focus==4 and item_hint)
 key.keycode=KEY_RIGHT
 _input(key)
 _input(key)
 assert(focus==6 and inventory_slots[6]==0 and equipment_ids[6]==0)
 key.keycode=KEY_X
 _input(key)
 assert(bag_filter==1 and bag_indices.size()==2 and focus==6)
 key.keycode=KEY_Z
 _input(key)
 assert(bag_filter==0 and bag_indices.size()==7)
 key.keycode=KEY_E
 _input(key)
 assert(bag_page==BagPage.PASSIVES and item(1,0)==3)
 key.keycode=KEY_Q
 _input(key)
 assert(bag_page==0 and focus==6)
 key.keycode=KEY_ENTER
 _input(key)
 assert(item(1,0)==0 and equipment_ids[6]==3 and focus==0)
 var shop_pad:=InputEventJoypadButton.new()
 shop_pad.pressed=true
 shop_pad.button_index=JOY_BUTTON_DPAD_RIGHT
 _unhandled_input(shop_pad)
 assert(focus==1 and inventory_slots[focus]==1)
 shop_pad.button_index=JOY_BUTTON_DPAD_DOWN
 _unhandled_input(shop_pad)
 _unhandled_input(shop_pad)
 _unhandled_input(shop_pad)
 assert(focus==6 and item(1,0)==0)
 shop_pad.button_index=JOY_BUTTON_A
 _unhandled_input(shop_pad)
 assert(item(1,0)==3 and focus==0)
 panel=""
 print("PASS Equipo, pestañas y variantes filtradas")
 shop(0,true)
 var wallet:int=souls
 shop_pad.button_index=JOY_BUTTON_RIGHT_SHOULDER
 _input(shop_pad)
 assert(bag_page==BagPage.PASSIVES)
 _input(shop_pad)
 assert(bag_page==BagPage.BLESSINGS and BLESSING_SLOTS.size()==3)
 var old_gears:=ConfigFile.new()
 old_gears.set_value(SaveSlot.SECTION,"dash_slot",5)
 old_gears.set_value(SaveSlot.SECTION,"jump_slot",0)
 restore_blessings(old_gears)
 assert(dash_slot==1 and jump_slot==0)
 restore_blessings(ConfigFile.new())
 for i:int in BLESSING_COUNT:
  tab_click.position=blessing_card(i).get_center()
  _input(tab_click)
  assert(selected_blessing==i)
  if i not in UNLOCKED_BLESSINGS:
   toggle_blessing()
   assert(equipped_blessings.count(-1)==3)
 await get_tree().process_frame
 shop_pad.button_index=JOY_BUTTON_DPAD_RIGHT
 _input(shop_pad)
 assert(selected_blessing==Blessing.DASH)
 shop_pad.button_index=JOY_BUTTON_A
 _input(shop_pad)
 assert(item(1,0)==3 and souls==wallet and dash_slot==0)
 tab_click.position=blessing_slot(2).get_center()
 _input(tab_click)
 tab_click.position=blessing_card(Blessing.DOUBLE_JUMP).get_center()
 _input(tab_click)
 tab_click.position=BLESSING_ACTION.get_center()
 _input(tab_click)
 assert(jump_slot==2 and dash_slot==0)
 await get_tree().process_frame
 shop_pad.button_index=JOY_BUTTON_Y
 _input(shop_pad)
 assert(blessing_cursor==0)
 shop_pad.button_index=JOY_BUTTON_A
 _input(shop_pad)
 assert(jump_slot==0 and dash_slot==2)
 _input(shop_pad)
 assert(jump_slot==-1 and dash_slot==2)
 equipped_blessings.fill(-1)
 selected_blessing=Blessing.DASH
 tab_click.position=bag_tab(BagPage.PASSIVES).get_center()
 _input(tab_click)
 assert(bag_page==BagPage.PASSIVES)
 tab_click.position=passive_row(4).get_center()
 _input(tab_click)
 assert(passive_cursor==4 and blessing_cursor==0)
 await get_tree().process_frame
 shop_pad.button_index=JOY_BUTTON_LEFT_SHOULDER
 _input(shop_pad)
 assert(bag_page==BagPage.INVENTORY)
 _input(shop_pad)
 assert(bag_page==BagPage.ATTRIBUTES)
 await get_tree().process_frame
 var price:int=level_price()
 var plus:=InputEventMouseButton.new()
 plus.pressed=true
 plus.button_index=MOUSE_BUTTON_LEFT
 plus.position=stat_step(0,1).get_center()
 _input(plus)
 shop_pad.button_index=JOY_BUTTON_DPAD_RIGHT
 _input(shop_pad)
 shop_pad.button_index=JOY_BUTTON_A
 _input(shop_pad)
 key.keycode=KEY_RIGHT
 _input(key)
 preview_rank(0,1)
 confirm_level()
 assert(effect(4)==BASE_ENERGY and effect(4,1)==BASE_ENERGY+2)
 assert(level()==1 and souls==wallet and preview_cost==0 and preview_steps==0)
 await get_tree().process_frame
 set_bag_page(BagPage.ATTRIBUTES)
 assert(preview_steps==0 and preview_cost==0)
 seated=true
 panel="camp_stats"
 confirm_level()
 assert(level()==1 and souls==wallet)
 preview_rank(0,1)
 shop_pad.button_index=JOY_BUTTON_A
 _input(shop_pad)
 assert(level()==2 and max_life==BASE_LIFE+4 and souls==wallet-price and level_price()>price)
 var record:=ConfigFile.new()
 record.set_value(SaveSlot.SECTION,"ranks",ranks.duplicate())
 var decoded:=ConfigFile.new()
 assert(decoded.parse(record.encode_to_text())==OK)
 ranks.fill(0)
 restore_ranks(decoded)
 assert(level()==2 and max_life==BASE_LIFE+4)
 ranks.fill(STAT_CAP)
 confirm_level()
 assert(souls==wallet-price)
 restore_ranks(record)
 preview_rank(0,1)
 var cancel_event:=InputEventJoypadButton.new()
 cancel_event.pressed=true
 cancel_event.button_index=JOY_BUTTON_B
 _input(cancel_event)
 assert(souls==wallet-price and panel=="camp" and preview_steps==0)
 choose(1)
 souls=0
 preview_rank(0,1)
 confirm_level()
 assert(level()==2)
 restore_ranks(record)
 assert(souls==0 and level()==2)
 restore_ranks(ConfigFile.new())
 assert(souls==START_SOULS and level()==1)
 seated=false
 souls=wallet
 life=max_life
 set_bag_page(0)
 panel=""
 print("PASS Progresión, saldo y migración")
 for id:int in range(5):
  transform_into(id)
  await get_tree().process_frame
  for category:int in range(6):
   shop(category)
   assert(panel=="shop")
   choose(1)
   await get_tree().process_frame
   shop(category,true)
   assert(panel=="inventory" and item(id,category)==1)
   await get_tree().process_frame
  panel=""
  var before_roll:float=energy
  for facing:int in [-1,1]:
   auto_move=facing
   energy=50.
   refill_stamina()
   timers.dash_cd=0.
   timers.rapid_press=0.
   timers.burst=0.
   var dodge_event:InputEvent=InputMap.action_get_events(&"dodge_roll")[0 if facing<0 else 1].duplicate()
   if dodge_event is InputEventKey: dodge_event.pressed=true
   elif dodge_event is InputEventJoypadButton: dodge_event.pressed=true
   _unhandled_input(dodge_event)
   assert(side==facing and energy==50. and stamina==25. and remaining("inv")>=ROLL_INVULNERABILITY)
   _unhandled_input(dodge_event)
   assert(energy==50. and stamina==25. and roll_progress()==0.)
   for progress:float in [.08,.32,.5,.75,.93]:
    timers.dash=ROLL_SECONDS*(1.-progress)
    await get_tree().process_frame
   timers.dash=0.
  refill_stamina()
  energy=before_roll
  auto_move=1
  _physics_process(0.05)
  await get_tree().process_frame
  auto_move=0
  attack(false)
  await get_tree().process_frame
  panel=""
 spawn()
 for direction:int in [-1,1]:
  var reach:float=Realm.CAMP_LEFT_REACH if direction<0 else CAMP_REACH
  x=CAMP_X+direction*(reach+.01)
  assert(not near_fire())
  x=CAMP_X-CAMP_REACH if direction<0 else CAMP_X+.4
  interact()
  assert(not seated and panel.is_empty())
  for tick:int in 240:
   _physics_process(1./60.)
   if seated: break
  assert(seated and panel=="camp" and side==-1)
  assert(is_equal_approx(x,CAMP_X+Realm.WOOD_OFFSET+Realm.SEAT_DISTANCE))
  assert(near_fire() and realm.nearest(x).is_empty())
  close_pause_panel()
 x=CAMP_X-CAMP_REACH
 assert(near_fire())
 if hero!=1:
  x=PEOPLE[1]-0.5
  assert(not near_fire() and person()!=0)
 x=CAMP_X
 life=1
 drinks=0
 interact()
 for tick:int in 60:
  _physics_process(1./60.)
  if seated: break
 assert(seated and panel=="camp" and world_running())
 await get_tree().process_frame
 day_offset=22.0*60.0-DAY_START-elapsed/SECONDS_PER_WORLD_MINUTE
 choose(0)
 choose(0)
 choose(3)
 assert(camp_rest and seated and life==1)
 await camp_rest.finished
 assert(not camp_rest and is_equal_approx(day_minutes(),4.0*60.0))
 hurt(10)
 assert(life==max_life and drinks==3)
 choose(1)
 assert(panel=="camp_stats" and bag_page==BagPage.ATTRIBUTES and world_running())
 await get_tree().process_frame
 shop_pad.button_index=JOY_BUTTON_RIGHT_SHOULDER
 _input(shop_pad)
 assert(bag_page==BagPage.ATTRIBUTES)
 var total_price:int=0
 for n:int in range(12):
  total_price+=level_price(n)
  preview_rank(0 if n<3 else 2,1)
 assert(pending_ranks[0]==3 and pending_ranks[2]==9 and preview_cost==total_price)
 preview_rank(0,-1)
 assert(preview_steps==11 and pending_ranks[2]==9 and preview_cost==total_price-level_price(11))
 preview_rank(0,1)
 var before_level:int=level()
 var before_souls:int=souls
 var before_ranks:PackedInt32Array=ranks.duplicate()
 var upgrade_event:=InputEventAction.new()
 upgrade_event.action=&"equipment_confirm"
 upgrade_event.pressed=true
 _input(upgrade_event)
 _input(upgrade_event)
 assert(bag_page==BagPage.ATTRIBUTES)
 assert(level()==before_level+12 and souls==before_souls-total_price)
 assert(ranks[0]==before_ranks[0]+3 and ranks[2]==before_ranks[2]+9 and preview_steps==0)
 ranks=before_ranks
 souls=before_souls
 max_life=effect(0)
 life=max_life
 close_pause_panel()
 choose(2)
 await get_tree().process_frame
 await get_tree().process_frame
 assert(panel=="day_phase" and boxes.size()==DAY_PHASES.size())
 choose(0)
 assert(day_minutes()==360.0)
 choose(2)
 var night_jump:=InputEventAction.new()
 night_jump.action=&"wait_until_night"
 night_jump.pressed=true
 _unhandled_input(night_jump)
 assert(day_minutes()==1320.0)
 assert(day_phase()==4 and panel=="camp")
 choose(3)
 assert(not seated and world_running())
 day_offset=0.
 print("PASS Hoguera, descanso, atributos y espera")
 spawn()
 x=PEOPLE[CAYN_SLOT]
 assert(person()==CAYN_SPEAKER and realm.nearest(x).is_empty())
 x=PEOPLE[EVA_SLOT]
 if resident_visible(EVA_SLOT): assert(person()==FORMS[EVA_SLOT])
 for i:int in range(5):
  if not resident_visible(i): continue
  x=PEOPLE[i]
  if person():
   await get_tree().process_frame
   assert(hint().is_empty())
   interact()
   await get_tree().process_frame
   assert(panel=="chat")
   choose(0)
   choose(0)
   assert(panel=="answer")
   choose(1)
 x=MERCHANT
 await get_tree().process_frame
 interact()
 assert(panel.is_empty())
 spawn()
 assert(foes.size()==1 and creature_id(foes[0])==Tactics.THIEF)
 for i:int in range(120): _physics_process(1.0/120)
 var before_practice:float=x
 var body:Dictionary=foes[0].duplicate()
 body.arrival=0.
 body.x=-13.
 for kind:int in range(ENEMY.size()):
  body.kind=kind
  var gap:float=body_gap(kind)
  assert(gap<FOE_REACH)
  for approach_side:int in [-1,1]:
   x=body.x+approach_side*(gap+.1)
   var start:float=body.x
   body.x=x+approach_side*.25
   separate_foe(body,start,1./60.)
   assert(is_equal_approx((x-body.x)*approach_side,gap))
   body.x=start
 x=foes[0].x+body_gap(foes[0].kind)
 assert(is_zero_approx(free_distance(-1.)) and is_inf(free_distance(1.)))
 for hz:int in [30,60,120]:
  var space_left:float=.32
  var previous_step:float=space_left
  for tick:int in range(hz):
   var step:float=approach_step(space_left,1./hz)
   assert(step>0. and step<previous_step and step<space_left)
   previous_step=step
   space_left-=step
  assert(space_left<.001)
 timers.dash=.2
 assert(is_inf(free_distance(-1.)))
 timers.dash=0.
 body.hp=0
 assert(not solid_foe(body))
 print("PASS Separación de cuerpos, embestidas y esquiva")
 x=CAMERA_WEST
 cam.x=CAMERA_WEST
 assert(foes[0].x==PRACTICE_WEST)
 select_target()
 var cycle_rival:=InputEventAction.new()
 cycle_rival.action=&"practice_next"
 cycle_rival.pressed=true
 for rival:int in range(ENEMY.size()):
  _unhandled_input(cycle_rival)
  assert(panel=="practice" and not world_running())
  var expected_id:int=((rival+1)%ENEMY.size())*3
  for step:int in practice_groups.size():
   practice_move(1)
   if practice_groups[focus].has(expected_id): break
  assert(practice_groups[focus].has(expected_id))
  practice_switch()
  practice_form=practice_groups[focus].find(expected_id)
  practice_apply()
  assert(foes.size()==1 and foes[0].kind==(rival+1)%ENEMY.size())
  assert(is_same(focus_enemy,foes[0]))
  for form:int in ([1,0] if foes[0].kind==Tactics.SENTINEL/3 else [1,2,0]):
   next_rival(true)
   assert(foes[0].form==form and foes[0].kind==(rival+1)%ENEMY.size())
   if form!=0:
    update_enemy(foes[0],ARRIVAL_SECONDS*.5)
    await get_tree().process_frame
    update_enemy(foes[0],ARRIVAL_SECONDS*.5)
    for phase:float in [0.,.4,.75]:
     foes[0].clock=phase
     await get_tree().process_frame
    focus_enemy=foes[0]
    defeat_rival()
    await get_tree().process_frame
  lock_blend=1.
  assert(foes[0].arrival==ARRIVAL_SECONDS)
  for i:int in range(6):
   update_enemy(foes[0],ARRIVAL_SECONDS/6.)
   await get_tree().process_frame
  assert(foes[0].arrival==0.)
  for t:float in [0.0,0.1,0.42,0.75,0.86,1.05]:
   foes[0].clock=t
   await get_tree().process_frame
  var fallen:Dictionary=foes[0]
  var finish:=InputEventAction.new()
  finish.action=&"practice_kill"
  finish.pressed=true
  focus_enemy=fallen
  _unhandled_input(finish)
  assert(fallen.hp==0 and fallen.fade==ash_duration(fallen)+RESPAWN_DELAY)
  for progress:float in [.02,.18,.36,.59,.88,1.]:
   fallen.fade=ash_duration(fallen)*(1.-progress)+RESPAWN_DELAY
   await get_tree().process_frame
  update_enemy(fallen,RESPAWN_DELAY+.01)
  assert(fallen.hp==fallen.max and fallen.arrival==ARRIVAL_SECONDS)
  focus_enemy=fallen
 x=before_practice
 cam.x=13
 await get_tree().process_frame
 var weather_stage:=get_node("Stage")
 for i:int in range(CLIMATES.size()):
  menu("weather","El cielo del refugio","",CLIMATES.duplicate())
  focus=i
  weather_stage.advance_weather(5.)
  assert(weather_stage.climate()==i and weather_stage.weather_strength==0.)
  if i!=0:
   weather_stage.advance_weather(.5)
   var partial:float=weather_stage.weather_strength
   assert(partial>0. and partial<1.)
   focus=0
   weather_stage.advance_weather(.1)
   assert(weather_stage.weather_strength>0. and weather_stage.weather_strength<partial)
   focus=i
   weather_stage.advance_weather(5.)
   assert(weather_stage.weather_strength==1.)
  await get_tree().process_frame
  choose(i)
  assert(weather==i)
 pause_game()
 await get_tree().process_frame
 await get_tree().process_frame
 assert(boxes.size()==3 and line.is_empty())
 assert(not boxes[0].intersects(boxes[1]))
 open_wheel()
 choose(2)
 assert(panel=="bestiary")
 var nav:=InputEventAction.new()
 nav.pressed=true
 nav.action=&"ui_right"
 folio=0
 for i:int in range(CREATURES.size()):
  var motion:=InputEventMouseMotion.new()
  motion.position=creature_slot(i).get_center()
  _input(motion)
  assert(folio==i and not creature_slot(i).intersects(BESTIARY_BACK))
  await get_tree().process_frame
  _unhandled_input(nav)
  assert(folio==mini(i+1,CREATURES.size()-1))
 nav.action=&"ui_up"
 _unhandled_input(nav)
 assert(folio==CREATURES.size()-1-BOOK_COLUMNS)
 nav.action=&"ui_down"
 _unhandled_input(nav)
 assert(folio==CREATURES.size()-1)
 _unhandled_input(nav)
 assert(folio==CREATURES.size()-1)
 nav.action=&"ui_cancel"
 _unhandled_input(nav)
 assert(panel=="wheel" and focus==2)
 close_pause_panel()
 pause_game()
 assert(options==[tr("Continuar"),tr("Ajustes"),tr("Volver a la pantalla de título")])
 choose(1)
 assert(panel=="settings" and options==[Settings.sound_label()])
 var initial_sound:String=options[0]
 choose(0)
 assert(options[0]!=initial_sound)
 choose(0)
 assert(options[0]==initial_sound)
 _unhandled_input(nav)
 assert(panel=="pause" and focus==1)
 open_wheel()
 var muted_before:bool=AudioServer.is_bus_mute(0)
 assert(options[3]==(tr("Activar sonido") if muted_before else tr("Desactivar sonido")))
 var sound_label:String=options[3]
 choose(3)
 assert(panel=="wheel" and AudioServer.is_bus_mute(0)!=muted_before and options[3]!=sound_label)
 choose(3)
 assert(AudioServer.is_bus_mute(0)==muted_before and options[3]==sound_label)
 close_pause_panel()
 assert(panel.is_empty())
 open_wheel()
 choose(1)
 assert(panel=="creator")
 var saved_look:Array=draft.look.duplicate()
 draft.look[0]=1
 apply_design(2,false)
 assert(draft.look[7]==4 and draft.look[1]==1 and draft.look[4]==3 and draft.look[5]==7)
 assert(draft.look[33]==1 and draft.look[34]==1 and draft.look[25]==100)
 var bruma:Array=design_look(0,draft.look)
 assert(bruma[5]==BRUMA_ORANGE and bruma[33]==7 and bruma[34]==0 and bruma[25]==0)
 assert(complexion(bruma)==Color(SKIN_SWATCHES[1]))
 assert(design_look(4,bruma)[5]==8)
 var stage:=get_node("Stage")
 var cuts:Dictionary={}
 for cut:int in range(VALUES[4].size()):
  draft.look[4]=cut
  for hood:int in range(2):
   var face:Array=stage.face_layer(Vector3i(1,hood,0),draft.look)
   assert(face[1].size.x>40 and face[1].size.y>120)
   if hood==0: cuts[hash(face[0].get_image().get_data())]=true
 assert(cuts.size()==VALUES[4].size())
 var blue:Array=upgrade(draft.look.slice(0,33))
 assert(blue[33]==AUTO_STREAK)
 blue[4]=5
 blue[5]=8
 blue[25]=100
 var key_streak:=Vector3i(1,0,0)
 var plain:int=hash(stage.face_layer(key_streak,blue)[0].get_image().get_data())
 blue[33]=1
 assert(hash(stage.face_layer(key_streak,blue)[0].get_image().get_data())!=plain)
 stage.front.present(blue,true,VALUES)
 assert(stage.front.ink.get_shader_parameter("streak")==Color(HAIR[1]))
 assert(upgrade(blue.slice(0,34))[34]==0)
 var streak_hash:int=hash(stage.face_layer(key_streak,blue)[0].get_image().get_data())
 blue[34]=1
 assert(hash(stage.face_layer(key_streak,blue)[0].get_image().get_data())!=streak_hash)
 stage.front.present(blue,true,VALUES)
 assert(stage.front.ink.get_shader_parameter("roots"))
 for preset:int in range(DESIGNS.size()):
  apply_design(preset,false)
  stage.front_details(draft.look,stage.front)
  stage.front.present(draft.look,true,VALUES)
  assert(stage.front.ink.get_shader_parameter("eye_origin")==stage.front.EYES[draft.look[4]])
  var portrait:Array=stage.face_layer(Vector3i(1,0,0),draft.look)
  assert(portrait[2]==complexion(draft.look))
 for armored:bool in [false,true]:
  stage.bind_skin(true,armored)
  for piece:int in [2,3,5,6,7,8,9,10,11,14]:
   assert(stage.skins.has(Vector3i(1,int(armored),piece)))
  var boot:Rect2=stage.skins[Vector3i(1,int(armored),8)][1]
  assert(boot.has_point(Vector2(219,1635)) and absf(boot.end.y-1790)<=5)
  var fist:Rect2=stage.skins[Vector3i(1,int(armored),14)][1]
  assert(fist.has_point(Vector2(356,918)))
 assert(creator_tabs()==[0,6,5,1,3,2,8,7])
 select_page(0)
 assert(closeup and creator_fields()==[0,CLOTHING,4])
 assert(feature_rect(0,1).end.y<gallery(0,true).position.y)
 assert(gallery(0,true).end.y<NEXT_BUTTON.position.y)
 row=creator_fields().find(4)
 for next_style:int in [0,1,2,3,4,5]:
  adjust_feature(1)
  assert(selected_design()==next_style and draft.mfu_hair==MFU_STYLES[next_style])
 select_page(1)
 assert(not closeup and bare_preview and 13 in creator_fields() and 1 in creator_fields())
 var saved_height:int=draft.look[13]
 ruler_value(RULER.position.y)
 assert(draft.look[13]==200)
 ruler_value(RULER.end.y)
 assert(draft.look[13]==148)
 draft.look[13]=saved_height
 var wheel_event:=InputEventMouseButton.new()
 wheel_event.position=Vector2(350,400)
 wheel_event.button_index=MOUSE_BUTTON_WHEEL_UP
 wheel_event.pressed=true
 creator_input(wheel_event)
 assert(preview_scale>1. and is_equal_approx(preview_foot,400.+338.*preview_scale))
 wheel_event.button_index=MOUSE_BUTTON_LEFT
 creator_input(wheel_event)
 var motion:=InputEventMouseMotion.new()
 motion.relative=Vector2(0,-24)
 motion.button_mask=MOUSE_BUTTON_MASK_LEFT
 var start_foot:float=preview_foot
 creator_input(motion)
 assert(is_equal_approx(preview_foot,start_foot-24.))
 wheel_event.position=Vector2(1100,450)
 wheel_event.pressed=false
 creator_input(wheel_event)
 assert(not preview_drag)
 move_preview(1.,0.,-5000.)
 assert(preview_foot<=738.)
 move_preview(.01,400.,0.)
 assert(preview_scale<=MIN_PREVIEW_SCALE)
 move_preview(MIN_PREVIEW_SCALE/preview_scale,400.,0.)
 move_preview(1.14,400.,0.)
 for tick:int in range(3):
  move_preview(1.14,400.,0.)
  assert(ruler_visible())
 move_preview(1.14,400.,0.)
 assert(not ruler_visible())
 move_preview(MIN_PREVIEW_SCALE/preview_scale,400.,0.)
 for factor:float in [1.,100.]:
  move_preview(factor,400.,0.)
  var scale_before:float=preview_scale
  var foot_before:float=preview_foot
  wheel_event.position=Vector2(103,738.-PREVIEW_HEIGHT)
  wheel_event.pressed=true
  creator_input(wheel_event)
  if factor==1.:
   assert(ruler_visible() and ruler_drag and not preview_drag and draft.look[13]==175)
  else:
   assert(not ruler_visible() and preview_drag and not ruler_drag and draft.look[13]==saved_height)
  assert(preview_scale==scale_before and preview_foot==foot_before)
  wheel_event.pressed=false
  creator_input(wheel_event)
  assert(not ruler_drag and not preview_drag)
  draft.look[13]=saved_height
 select_page(1)
 assert(not custom_view())
 var style_click:=InputEventMouseButton.new()
 style_click.button_index=MOUSE_BUTTON_LEFT
 style_click.pressed=true
 style_click.position=VIEW_BUTTON.get_center()
 creator_input(style_click)
 assert(closeup and bare_preview)
 creator_input(style_click)
 assert(not closeup and bare_preview)
 select_page(0)
 assert(not bare_preview)
 assert(RANDOM_BUTTON.position.x>RESET_BUTTON.end.x)
 var before_beta: Dictionary = draft.duplicate(true)
 remember()
 draft.mfu_hair=0
 assert(draft.label==before_beta.label and draft.look[0]==1 and draft.mfu_hair==0)
 assert(beta_model(draft))
 draft.look[0]=0
 assert(not beta_model(draft))
 draft.look[0]=1
 assert(draft.look[INITIAL_WEAPON_INDEX]==before_beta.look[INITIAL_WEAPON_INDEX])
 draft.look[INITIAL_WEAPON_INDEX]=0
 draft.label="MFU"
 await get_tree().process_frame
 await get_tree().process_frame
 assert(beta_model(draft) and can_save_profile() and not stage.front.visible)
 select_page(2)
 style_click.position=gallery_cell(2,14,true,true).get_center()
 creator_input(style_click)
 assert(draft.mfu_hair==14 and beta_model(draft))
 adjust_feature(1)
 assert(draft.mfu_hair==15)
 draft=previous_looks.pop_back()
 draft.look[5]=-1-0x277b51
 select_page(1)
 assert(creator_fields()==FIELDS[1])
 adjust_feature(1)
 slide_value(15,959.)
 slide_value(13,1373.)
 slide_value(14,959.)
 assert(beta_model(draft) and draft.look[13]==200 and draft.look[14]==0)
 slide_value(14,1373.)
 var hair_save:=ConfigFile.new()
 hair_save.set_value(SaveSlot.SECTION,"profile",draft)
 var hair_load:=ConfigFile.new()
 assert(hair_load.parse(hair_save.encode_to_text())==OK)
 var restored_hair: Dictionary=hair_load.get_value(SaveSlot.SECTION,"profile")
 assert(beta_model(restored_hair) and restored_hair.mfu_hair==14 and restored_hair.look[5]==draft.look[5])
 assert(restored_hair.look.slice(13,16)==[200,100,0] and restored_hair.look[1]==draft.look[1])
 draft=previous_looks.pop_back()
 await get_tree().process_frame
 await get_tree().process_frame
 draft=previous_looks.pop_back()
 select_page(0)
 style_click.position=UNDO_BUTTON.get_center()
 creator_input(style_click)
 assert(draft==before_beta)
 assert(ROTATE_BUTTON.position.x>OUTFIT_BUTTON.end.x)
 for i:int in range(DESIGN_NAMES.size()):
  style_click.position=gallery_cell(0,i,true).get_center()
  creator_input(style_click)
  assert(selected_design()==i and row==2)
 style_click.position=NEXT_BUTTON.get_center()
 creator_input(style_click)
 assert(page==6)
 style_click.position=PREVIOUS_BUTTON.get_center()
 creator_input(style_click)
 assert(page==0 and selected_design()==5)
 assert(skin_chip(5).has_point(Vector2(1325,feature_rect(5,0).get_center().y)))
 for tab:int in MALE_TABS:
  assert(feature_rect(tab,0).position.y==CREATOR_CONTENT_TOP)
  assert(feature_rect(tab,0).position.y>step_rect(0,MALE_TABS.size()).end.y)
 for step:int in [6,5,1,3,2,8,7]:
  creator_step(1)
  assert(page==step and not typing)
 creator_step(-1)
 assert(page==8)
 draft.look[0]=0
 select_page(4)
 assert(page==4 and creator_tabs().size()==9)
 draft.look[0]=1
 restore_visible_page()
 assert(page==2)
 for tab:int in [0,2,4]:
  for index:int in range(gallery_count(tab)):
   var icon:Texture2D=stage.anime_icon(tab,index)
   assert(icon==stage.anime_icon(tab,index) and icon.get_width()==160)
  select_page(tab)
  await get_tree().process_frame
 apply_design(2,false)
 closeup=true
 await get_tree().process_frame
 await get_tree().process_frame
 assert(beta_model(draft) and not stage.front.visible and closeup)
 closeup=false
 await get_tree().process_frame
 await get_tree().process_frame
 assert(not stage.front.visible and not closeup)
 var previous_arm:int=draft.look[17]
 for view:int in [0,1,-1]:
  for amount:int in [0,50,100]:
   draft.look[17]=amount
   stage.front.present(draft.look,false,VALUES,view)
   var limbs:Vector3=stage.front.ink.get_shader_parameter("limbs")
   assert(is_equal_approx(limbs.x,(amount-50)*.005))
 draft.look[17]=previous_arm
 stage.front.present(draft.look,false,VALUES)
 assert(upgrade(draft.look.slice(0,35))[35]==0)
 var legacy_clothes:Array=upgrade(draft.look.slice(0,CLOTHING))
 assert(legacy_clothes[CLOTHING]==4 and choice_count(CLOTHING)==5)
 for style:int in range(4):
  legacy_clothes[CLOTHING]=style
  stage.front.present(legacy_clothes,false,VALUES)
  assert(stage.front.ink.get_shader_parameter("garb")==style)
  assert(stage.front.texture==preload("res://art/BaseSaten.png"))
  assert(stage.front.ink.get_shader_parameter("travel")==preload("res://scripts/travel_clothes.gd").sheet(style))
 stage.front.present(draft.look,false,VALUES)
 draft.look[9]=2
 var face_key:=Vector3i(1,0,0)
 var marked:Texture2D=stage.face_layer(face_key,draft.look,1)[0]
 var clear_face:Texture2D=stage.face_layer(face_key,draft.look,-1)[0]
 assert(hash(marked.get_image().get_data())!=hash(clear_face.get_image().get_data()))
 draft.look[35]=1
 assert(stage.face_layer(face_key,draft.look,-1)[0]==marked)
 assert(stage.face_layer(face_key,draft.look,1)[0]==clear_face)
 for direction:int in [1,-1,0]:
  rotate_preview()
  stage._process(0.)
  assert(stage.preview_side==direction)
  assert(not stage.front.visible and beta_model(draft))
  var original_look:Array=draft.look.duplicate()
  Input.action_press(TOGGLE_GAIT)
  stage._process(0.1)
  Input.action_release(TOGGLE_GAIT)
  assert(stage.preview_side==direction and not stage.front.visible and draft.look==original_look)
 rotate_preview()
 rotate_preview()
 stage._process(0.)
 assert(stage.preview_side==-1)
 rotate_preview()
 stage._process(0.)
 assert(stage.preview_side==0)
 draft.look=saved_look
 for i:int in range(PAGES.size()):
  select_page(i)
  await get_tree().process_frame
 select_page(7)
 assert(upgrade(BASE_LOOK.slice(0,32))[32]==1)
 draft.look[0]=1
 assert(stage.ARM_GUIDE.size()==ARMS.size())
 assert(ARM_ORDER.size()==ARMS.size() and ARM_ORDER[0]==9)
 for i:int in range(ARMS.size()):
  var arm:int=ARM_ORDER[i]
  assert(ARM_ORDER.find(arm)==i)
  var points:Vector4i=ARM_POINTS[arm]
  assert(points.x+points.y+points.z+points.w==3)
  draft.look[32]=ARM_ORDER[i-1]
  adjust_feature(1)
  apply_design(2,false)
  assert(draft.look[32]==arm and draft.look[4]==3)
  roll_look()
  assert(draft.look[32]==arm)
  draft=previous_looks.pop_back()
  assert(Rect2(Vector2.ZERO,stage.ORIGIN_ARMS.get_size()).encloses(stage.ARM_REGIONS[arm]))
  await get_tree().process_frame
 select_page(0)
 stage.open_skin_dialog()
 await get_tree().process_frame
 assert(Rect2(700,0,900,900).encloses(stage.skin_dialog.get_rect()))
 var prior_skin:Color=complexion(draft.look)
 var prior_side:int=preview_direction
 var prior_zoom:bool=closeup
 var prior_outfit:bool=bare_preview
 stage.skin_hex.text_changed.emit("#47B6E9")
 for control:Rect2 in [VIEW_BUTTON,OUTFIT_BUTTON,ROTATE_BUTTON]:
  style_click.position=control.get_center()
  creator_input(style_click)
  assert(stage.skin_dialog and stage.dialog_color().to_html(false)=="47b6e9")
 assert(closeup!=prior_zoom and bare_preview!=prior_outfit and preview_direction!=prior_side)
 closeup=prior_zoom
 bare_preview=prior_outfit
 preview_direction=prior_side
 stage.close_skin_dialog(false)
 assert(complexion(draft.look)==prior_skin)
 for field:int in CUSTOM_DYES:
  var previous:int=draft.look[field]
  stage.open_skin_dialog(field)
  stage.skin_hex.text_changed.emit("#47B6E9")
  assert(stage.dialog_color().to_html(false)=="47b6e9")
  stage.close_skin_dialog(false)
  assert(draft.look[field]==previous)
  stage.open_skin_dialog(field)
  stage.skin_hex.text_changed.emit("#000000")
  stage.close_skin_dialog(true)
  assert(draft.look[field]==-1)
  var saved:=ConfigFile.new()
  saved.set_value(SaveSlot.SECTION,"profile",draft)
  var loaded:=ConfigFile.new()
  assert(loaded.parse(saved.encode_to_text())==OK)
  assert(upgrade(loaded.get_value(SaveSlot.SECTION,"profile").look)[field]==-1)
  draft=previous_looks.pop_back()
  assert(draft.look[field]==previous)
 draft.look[0]=1
 apply_design(2,false)
 draft.look[INITIAL_WEAPON_INDEX]=-1
 draft.label=" "
 var count:int=creator_tabs().size()
 style_click.position=step_rect(count,count).get_center()
 creator_input(style_click)
 assert(page==0 and not typing)
 select_page(7)
 roll_look()
 assert(not arm_ready())
 draft=previous_looks.pop_back()
 creator_input(style_click)
 creator_step(1,true)
 assert(page==7 and not typing and not arm_ready())
 await get_tree().process_frame
 adjust_feature(-1)
 assert(draft.look[32]==ARM_ORDER.back())
 draft=previous_looks.pop_back()
 assert(not arm_ready())
 adjust_feature(1)
 assert(draft.look[32]==ARM_ORDER.front())
 creator_input(style_click)
 assert(typing and arm_ready() and not can_save_profile())
 draft.label="Aurora"
 var steps:Array=creator_tabs()
 for i:int in range(steps.size()):
  style_click.position=step_rect(i,steps.size()).get_center()+Vector2(0,19)
  if typing: name_input(style_click)
  else: creator_input(style_click)
  assert(not typing and page==steps[i] and draft.label=="Aurora")
 style_click.position=step_rect(steps.size(),steps.size()).get_center()
 creator_input(style_click)
 assert(typing and draft.label=="Aurora")
 draft.label=" "
 var hidden_click:=InputEventMouseButton.new()
 hidden_click.button_index=MOUSE_BUTTON_LEFT
 hidden_click.pressed=true
 hidden_click.position=NAME_SAVE.get_center()
 name_input(hidden_click)
 assert(typing and not missing_name)
 await get_tree().process_frame
 commit_profile()
 assert(typing and missing_name and panel=="creator")
 var back:=InputEventAction.new()
 back.action=&"ui_cancel"
 back.pressed=true
 name_input(back)
 assert(not typing and panel=="creator" and page==7 and arm_ready())
 draft.label=DESIGN_NAMES[2]
 outfit.clear()
 var enter:=InputEventKey.new()
 enter.keycode=KEY_ENTER
 enter.pressed=true
 get_viewport().push_input(enter)
 assert(typing and panel=="creator" and can_save_profile())
 await get_tree().process_frame
 var submit:=InputEventAction.new()
 submit.action=&"ui_text_submit"
 submit.pressed=true
 name_input(submit)
 assert(not typing and profile.label==DESIGN_NAMES[2])
 assert(is_mfu())
 for inventory:bool in [true,false]:
  shop(0,inventory)
  await get_tree().process_frame
  await get_tree().process_frame
  assert(playing_beta() and not stage.fitting_front.visible)
 panel=""
 await get_tree().process_frame
 stage._process(stage.CLOSE_SECONDS+.01)
 assert(not stage.menu_layer.visible and not stage.fitting_front.visible)
 var saved_arm:int=profile.look[32]
 profile.look[32]=5
 assert(arm_points().y==3 and attack_cost(false)==13 and attack_cost(true)==34)
 profile.look[32]=9
 assert(attack_cost(false)==14 and attack_cost(true)==32)
 profile.look[32]=saved_arm
 auto_move=1
 for tick:int in range(12): _physics_process(1.0/120.0)
 assert(gait>0)
 await get_tree().process_frame
 auto_move=0
 attack(false)
 await get_tree().process_frame
 assert(profile.look[0]==1)
 assert(not stage.hud_face.visible and stage.current_mfu_portrait()!=null)
 profile.look[4]=1
 await get_tree().process_frame
 print("PASS Pausa, clima, editor y selector de piel")
 verify_action_windows()
 print("PASS Refugio")
 get_tree().quit()

var weather:=0
var owned:Dictionary={}
var outfit:Dictionary={}
var slot:=0
const CLIMATES:=["Natural","Lluvia","Brisa","Vendaval","Nieve","Ascuas","Hielo","Galaxia"]
const SLOTS:=["Arma","Capucha","Coraza","Pantalón","Guantes","Botas"]
const WEAPONS:=["Hacha","Espadón","Cetro lunar","Báculo","Vara de hueso"]
const BOONS:=["Potencia de ataque","Energía al beber","Aguante al desviar","Recuperación de energía","Daño del tercer golpe","Inmunidad tras recibir daño"]

# Kilograms by weapon, garment slot and equipment variant.
const ARM_KG := [0.6,9.0,12.0,0.8,3.2,2.1,1.4,8.0,2.6,2.4,0.5,0.7]
const HERO_ARM_KG := [9.0,12.0,2.2,3.0,1.8]
const SLOT_KG := [0.0,1.0,6.0,3.0,1.0,2.0]
const VARIANT_MASS := [1.0,1.25,0.8,1.65]
const LOAD_NAMES := ["Ligera","Media","Pesada","Sobrecarga"]
var weight_keys:Array[String]=[]
var weight_owner:int=-1

func piece_weight(category:int,variant:int,preview_arm:int=-1,owner:int=hero)->float:
 var kg:float=SLOT_KG[category]
 if category==0:
  kg=HERO_ARM_KG[owner]
  if owner==0 and (preview_arm>=0 or not profile.is_empty() or outfit.has("0/arm")):
   var weapon:int=preview_arm if preview_arm>=0 else current_arm_entry()-ARM_ENTRY
   if weapon>=0 and weapon<ARM_KG.size(): kg=ARM_KG[weapon]
 return snappedf(kg*VARIANT_MASS[clampi(variant,0,3)],.1)

func equipped_weight(owner:int=hero)->float:
 if weight_owner!=owner:
  weight_owner=owner
  weight_keys.clear()
  for category:int in range(SLOTS.size()):
   weight_keys.append("%d/%d"%[owner,category])
 var total:float=0.
 for category:int in range(SLOTS.size()):
  total+=piece_weight(category,int(outfit.get(weight_keys[category],0)),-1,owner)
 return snappedf(total,.1)

func load_capacity()->float:
 return 30.+.6*ranks[4]

static func load_band(ratio:float)->int:
 if ratio>=1.: return 3
 if ratio>=.7: return 2
 return 1 if ratio>=.3 else 0

static func mobility(ratio:float)->float:
 return 1./(1.+.12*ratio+.48*ratio*ratio*ratio)

func travel_factor()->float:
 return mobility(equipped_weight()/load_capacity())

func item(id:int,s:int)->int:
 return int(outfit.get(str(id)+"/"+str(s),0))

func weapon_damage()->int:
 return maxi(0,item(hero,0)-1)

func stock(n:int)->String:
 if n>=ARM_ENTRY: return "0/0/%d"%n
 return "%d/%d/%d"%[hero,slot,n]

# Los identificadores 0–3 siguen siendo los acabados de las partidas anteriores.
const ARM_ENTRY:=4
const ARM_PRICE:=95
const SHOP_ROWS:=4

func current_arm_entry()->int:
 var look:Array=profile.look if profile else default_look
 return ARM_ENTRY+look[INITIAL_WEAPON_INDEX]

func shop_hero()->int:
 return 0 if panel=="shop" and equipment_ids[focus]>=ARM_ENTRY else hero

func equip_entry(entry:int)->void:
 if entry<ARM_ENTRY:
  outfit[str(hero)+"/"+str(slot)]=entry
  return
 owned[stock(current_arm_entry())]=true
 var arm:int=entry-ARM_ENTRY
 if profile:
  profile.look[INITIAL_WEAPON_INDEX]=arm
 else:
  outfit["0/arm"]=arm
  default_look[INITIAL_WEAPON_INDEX]=arm
  if not night_look.is_empty(): night_look[INITIAL_WEAPON_INDEX]=arm

func cost(n:int)->int:
 if owned.has(stock(n)): return 0
 if n>=ARM_ENTRY: return 0 if n==current_arm_entry() else ARM_PRICE
 return [0,0,45,95][n]

var equipment_ids:Array[int]=[]
const BAG_COLUMNS:=4
const BAG_ROWS:=6
const BAG_CAPACITY:=BAG_COLUMNS*BAG_ROWS
var inventory_slots:Array[int]=[]

func last_bag_scroll()->int:
 return maxi(0,ceili(float(bag_indices.size())/BAG_COLUMNS)-BAG_ROWS)

func filter_bag(which:int)->void:
 bag_filter=posmod(which,BAG_FILTERS.size())
 bag_indices.clear()
 for i:int in range(inventory_slots.size()):
  var weapon:bool=inventory_slots[i]==0
  if bag_filter==0 or (bag_filter==1)==weapon: bag_indices.append(i)
 # Every category contains at least one equipped piece.
 if not bag_indices.has(focus): focus=bag_indices[0]
 bag_scroll=clampi(bag_indices.find(focus)/BAG_COLUMNS-BAG_ROWS+1,0,last_bag_scroll())
 boxes.clear()

func move_equipment(dx:int,dy:int)->void:
 if panel=="shop":
  if dx: shop(posmod(slot+dx,SLOTS.size()))
  else: focus=posmod(focus+dy,options.size())
  return
 item_hint=true
 var index:int=bag_indices.find(focus)
 if dx: index=posmod(index+dx,bag_indices.size())
 else: index=clampi(index+dy*BAG_COLUMNS,0,bag_indices.size()-1)
 focus=bag_indices[index]
 var row:int=index/BAG_COLUMNS
 bag_scroll=clampi(bag_scroll,row-BAG_ROWS+1,row)

func shop(s:int,inventory:bool=false)->void:
 slot=s
 var choices:Array[String]=[]
 equipment_ids.clear()
 inventory_slots.clear()
 if inventory:
  set_bag_page(0)
  for category:int in range(SLOTS.size()):
   inventory_slots.append(category)
   equipment_ids.append(item(hero,category))
   choices.append(tr(SLOTS[category]))
  for category:int in range(SLOTS.size()):
   for variant:int in range(4):
    if variant==item(hero,category): continue
    if variant!=0 and not owned.has("%d/%d/%d"%[hero,category,variant]): continue
    inventory_slots.append(category)
    equipment_ids.append(variant)
    choices.append(tr(SLOTS[category]))
  if hero==0:
   for arm:int in ARM_ORDER:
    var entry:int=ARM_ENTRY+arm
    if entry==current_arm_entry() or not owned.has(stock(entry)): continue
    inventory_slots.append(0)
    equipment_ids.append(entry)
    choices.append(tr(ARMS[arm]))
  if panel!="inventory": bag_filter=0
  menu("inventory",tr("Inventario"),"",choices)
  focus=s
  filter_bag(bag_filter)
  return
 for i:int in range(4):
  equipment_ids.append(i)
  var label:String=["Original","Carmesí","Escarcha","Amatista"][i]
  var state:="Equipado" if item(hero,s)==i else (str(cost(i)) if cost(i)>0 else "Equipar")
  choices.append(label+"     ·     "+state)
 if s==0:
  for arm:int in ARM_ORDER:
   equipment_ids.append(ARM_ENTRY+arm)
   choices.append(tr(ARMS[arm]))
 menu("shop","Osario","¿Qué buscas? Mi espalda agradecerá cualquier venta.",choices)
 focus=equipment_ids.find(current_arm_entry() if hero==0 and s==0 else item(hero,s))

# One appearance slot. Indices correspond to the selectors below.
# Presentation order is independent of the IDs stored in look[32].
const KATANA_ARM:=9
const ARM_ORDER:=[KATANA_ARM,2,5,7,4,10,3,1,11,8,6,0]
# Strength, dexterity, intelligence, endurance. Indexed by saved weapon ID.
const ARM_POINTS:=[
 Vector4i(1,0,0,2),Vector4i(3,0,0,0),Vector4i(2,0,0,1),Vector4i(0,2,1,0),
 Vector4i(1,1,0,1),Vector4i(0,3,0,0),Vector4i(0,0,3,0),Vector4i(0,0,0,3),
 Vector4i(0,1,2,0),Vector4i(1,2,0,0),Vector4i(0,0,2,1),Vector4i(1,0,2,0)]
const ARM_ATTRIBUTES:=["FUE","DEX","INT","RES"]

func arm_points()->Vector4i:
 if hero!=0 or (profile.is_empty() and not outfit.has("0/arm")): return Vector4i.ZERO
 return ARM_POINTS[combat_arm()]

func attack_cost(big:bool)->int:
 var points:Vector4i=arm_points()
 return 34-2*points.x if big else 16-points.y

const ARMS:=["Puños con guantes","Hacha a dos manos","Espadón gigante","Daga a una mano","Espada a una mano","Arco","Libro de hechicería","Espada y escudo","Revólver y daga","Katana","Magia oscura","Hechicería de sangre"]
const PAGES:=["Estilo inicial","Cuerpo","Cabello","Rostro","Barba","Piel","Linaje","Arma principal","Color de cabello"]
const CLOTHING:=36
const MFU_FACE_FIELDS: Array[int] = [6,7,8,22,21,37,20,38]

func creator_fields()->Array:
 if beta_model(draft):
  match page:
   0: return [0,CLOTHING,4]
   8: return [5,34,33,25,43,12] if draft.look[34] else FIELDS[8]
   3: return MFU_FACE_FIELDS
   5: return [3,9,23,24,35,39,40]
   6: return [26,30,31,41,42] if draft.look[31]!=0 else [26,30,31,41]
 return FIELDS[page]

const FIELDS:=[[0,4],[1,13,14,15,16,17,18,19],[4],[6,7,8,20,21,22],[10,11],[3,9,23,24,35],[26,30,31],[32],[5,34,33,25,12]]
const LABELS:=["Sexo","Complexión","Estatura","Piel","Peinado","Color del pelo","Ojos","Iris","Cejas","Marcas","Estilo","Color","Color de cejas","Altura","Pecho","Cintura","Glúteos","Brazos","Muslos","Definición","Mandíbula","Nariz","Tamaño de ojos","Pigmento","Intensidad","Intensidad","Linaje","","","","Orejas","Cuernos","Arma principal","Color de mechas","Distribución","Lado","Ropa inicial","Mejillas","Ancho de boca","Altura de marca","Tamaño de marca","Tamaño de orejas","Tamaño de cuernos","Extensión de raíz"]
const HAIR:=["802222","201c24","51332b","99502b","dca65e","f3dfb2","b9bdcc","e0edfa","364877","683a74","32615b"]
const AUTO_STREAK:=11
const CUSTOM_DYES:=[5,33,12,7,23]
const DYE_START:=951.
const DYE_STEP:=39.

static func dye_button(y:float)->Rect2:
 return Rect2(1406,y-21,87,42)

const VALUES:=[
 ["Masculino","Femenino"],["Atlética","Esbelta","Media","Robusta"],["Media","Baja","Alta"],
 ["fffefa","ffe5ce","efc39d","d29470","ac7154","805345","5c3933"],
 ["Ondas","Degradado","Coleta","Melena","Recogido","Coleta larga","Ondas largas","Corte alto","Calvo","Rapado","Cresta"],HAIR,
 ["Naturales","Almendrados","Abiertos"],["614332","7caeee","5ecca1","ffbf53","a492fa","e54b43","cceaff","82cdd0"],
 ["Naturales","Rectas","Angulares","Pobladas"],["Ninguna","Ceja","Mejilla","Doble","Banda de guerra","Ceniza","Pecas","Lunares","Cruz","Lágrimas","Constelación","Media luna","Diamante","Garras","Eclipse","Tríada","Rayo"],
 ["Sin barba","Perilla","Bigote","Recortada","Larga","Bigote y perilla","Barba media","Barba tupida","Sombra","Candado","Patillas","Punta"],HAIR,HAIR,
 [],[],[],[],[],[],[],[],[],[],["752825","c3423d","282535","ebdab9","456a94","749688","87517f","e39845"],[],[],["Humano","Elfo","Goblin","Demonio","Elfo lunar","Orco"],[],[],[],["Humanas","Élficas","Goblin","Infernales","Largas","Orcas"],["Ninguno","Curvos","Estriados","Marfil"],ARMS,HAIR,["Mechas","Raíces"],["Izquierda","Derecha"],["Rastreadora","Curtidora","Caminante","Vigía","Original"]]
const MIN_HEIGHT_CM:=148
const MAX_HEIGHT_CM:=200
const LIMITS:={43:[0,100],37:[0,100],38:[0,100],39:[0,100],40:[0,100],41:[0,100],42:[0,100],13:[MIN_HEIGHT_CM,MAX_HEIGHT_CM],14:[0,100],15:[0,100],16:[0,100],17:[0,100],18:[0,100],19:[0,100],20:[0,100],21:[0,100],22:[0,100],24:[0,100],25:[0,100],27:[0,255],28:[0,255],29:[0,255]}
const PALETTES:=[3,5,7,11,12,23,33]
var profile:Dictionary={}
const BASE_LOOK:=[0,0,0,0,0,2,0,2,0,0,0,2,2,175,50,50,50,50,50,50,50,50,50,0,80,0,0,255,209,171,0,0,1,AUTO_STREAK,0,0,4,50,50,50,50,50,50,28]
var draft:Dictionary={}
const DESIGN_NAMES:=["Bruma","Ascua","Noche","Alba","Umbral","Acero"]
# Hair, dye, iris, marking, height, chest, waist, hip, arms, thighs, definition.
const BRUMA_ORANGE:=-1-0xd57638
const FEMALE_DYES:=[BRUMA_ORANGE,0,7,5,8,6]
const STYLE_LINEAGE:=[4,3,0,0,1,5]
const DESIGNS:=[
 [2,7,5,4,190,84,48,57,88,68,95],
 [0,0,3,3,178,65,41,58,66,74,78],
 [3,1,4,9,167,42,37,41,24,36,37],
 [5,5,1,6,171,61,42,63,38,53,52],
 [6,9,6,10,183,47,38,54,49,56,61],
 [1,6,2,2,196,74,69,67,81,76,88]]
var preview_direction:int=0

func rotate_preview()->void:
 if draft.look[0]==1 and draft.look[10]==0:
  preview_direction=1 if preview_direction==0 else (-1 if preview_direction==1 else 0)
 else:
  preview_direction=-1 if preview_direction>=0 else 1

func choice_count(k:int)->int:
 if k==CLOTHING: return VALUES[CLOTHING].size()
 if k==33: return AUTO_STREAK+1
 return VALUES[k].size()-int(k==7 and draft.look[0]==0)

const ICON_LOOK:=[1,1,0,0,3,1,0,7,0,0,0,1,1,171,61,37,58,24,52,37,50,50,50,4,80,15,0,255,209,171,0,0,1,AUTO_STREAK,0,0,4,50,50,50,50,50,50,28]

func apply_design(i:int,record:bool=true)->void:
 if record: remember()
 draft.look=design_look(i,draft.look)
 if beta_model(draft):
  draft.mfu_hair=MFU_STYLES[i]
  if i==0: draft.look[9]=0
  if i==2: set_skin(draft.look,MFU_SKIN)
 else:
  draft.erase("mfu_hair")
  draft.erase("mfu_base")

static func design_look(i:int,base:Array)->Array:
 var look:=base.duplicate()
 for k:int in range(37,mini(BASE_LOOK.size(),look.size())): look[k]=BASE_LOOK[k]
 var ids:=[4,5,7,9,13,14,15,16,17,18,19]
 for j:int in range(ids.size()): look[ids[j]]=DESIGNS[i][j]
 look[1]=[0,0,1,2,2,3][i]
 look[10]=0 if look[0] else [4,1,0,0,2,3][i]
 look[11]=look[5]
 if look[0]==1:
  look[5]=FEMALE_DYES[i]
  look[33]=AUTO_STREAK
  look[34]=0
  if i==2:
   look[9]=0
   look[33]=1
   look[34]=1
  elif i==0:
   look[3]=1
   look[33]=7
 look[12]=1 if i==0 else look[5]
 look[23]=[1,0,4,0,3,2][i]
 look[24]=80
 look[25]=100 if i==2 and look[0]==1 else 15
 look[26]=STYLE_LINEAGE[i]
 apply_lineage(look)
 if i==0 and look[0]==1: set_skin(look,SKIN_SWATCHES[1])
 # Silhouette, facial structure and hair highlights for each portrait.
 var variants:Array=[
  [[186,72,48,53,75,64,78,66,56,46,24],[180,61,36,64,36,57,39,57,51,48,0]],
  [[179,62,43,51,66,64,75,57,53,49,21],[172,54,41,57,53,59,69,48,46,53,24]],
  [],[],
  [[181,50,43,48,45,48,49,44,52,54,32],[178,56,34,62,31,54,34,42,49,56,30]],
  [[193,74,63,59,81,73,83,72,59,45,18],[184,65,56,62,72,70,80,61,55,47,19]]]
 if variants[i]:
  var values:Array=variants[i][look[0]]
  for j:int in range(10): look[13+j]=values[j]
  look[25]=values[10]
  look[8]=[3,2,0,0,1,2][i]
  look[6]=[0,1,0,0,2,1][i]
 else:
  for k:int in [6,8,20,21,22]: look[k]=BASE_LOOK[k]
  if i==3 and look[0]==1:
   look[15]=34
   look[16]=66
   look[17]=30
   look[19]=32
 return look

const PREVIEW_HEIGHT:float=preload("res://scripts/creator_front.gd").PREVIEW_HEIGHT
const MFU_HEIGHT:=2.45
const MIN_PREVIEW_SCALE:=0.9
const RULER_MAX_SCALE:=1.6
const RULER:=Rect2(24,32,184,706)
var ruler_drag:=false

func ruler_visible()->bool:
 if closeup and not custom_view(): return false
 return preview_scale>=MIN_PREVIEW_SCALE-.001 and preview_scale<=RULER_MAX_SCALE

func ruler_value(y_pos:float)->void:
 draft.look[13]=clampi(roundi((738-y_pos)*175/PREVIEW_HEIGHT),MIN_HEIGHT_CM,MAX_HEIGHT_CM)

var dragging:=-1
var bare_preview:=false
var baseline:Array=[]
var baseline_hair:int=0
var previous_looks:Array=[]

const MFU_SKIN:String="faebd4"
const SKIN_SWATCHES:=["ffd1ab","f4b994","d59370","ad6a4b","855039","573426","392220"]
static func set_skin(a:Array,hex:String)->void:
 var c:=Color(hex)
 a[27]=c.r8
 a[28]=c.g8
 a[29]=c.b8

static func complexion(a:Array)->Color:
 return Color8(a[27],a[28],a[29])

func lineage_changed()->void:
 apply_lineage(draft.look)

static func apply_lineage(a:Array)->void:
 var id:int=a[26]
 a[30]=[0,1,2,3,4,5][id]
 a[31]=1 if id==3 else 0
 set_skin(a,[SKIN_SWATCHES[a[3]],"eab996","84af5b","bc4842","9599d5","66856c"][id])

static func upgrade(a:Array)->Array:
 var legacy:=a.size()<32
 if a.size()==12: a.append(a[5])
 if a.size()==13: a.append([175,165,182][a[2]])
 while a.size()<BASE_LOOK.size(): a.append(BASE_LOOK[a.size()])
 if a[CLOTHING]<0 or a[CLOTHING]>4: a[CLOTHING]=4
 if a[4]==11: a[4]=2 # Retired half ponytail.
 if legacy: set_skin(a,SKIN_SWATCHES[a[3]])
 return a

func remember()->void:
 if previous_looks.size()>0 and previous_looks.back()==draft: return
 previous_looks.append(draft.duplicate(true))
 if previous_looks.size()>64: previous_looks.pop_front()

const CREATOR_CONTENT_TOP:=222
const ARROW_LEFT_X:=965.
const ARROW_RIGHT_X:=1445.
const ARROW_HALF_SIZE:=Vector2(12,15)

static func style_arrow(field:Rect2,direction:int)->Rect2:
 return Rect2(field.get_center()+Vector2(102+direction*240,0)-Vector2(28,26),Vector2(56,52))

func creator_rect(i:int)->Rect2:
 return feature_rect(page,i,beta_model(draft))

static func feature_rect(tab:int,i:int,mfu:bool=false)->Rect2:
 if tab==0 and i<2:
  return Rect2(713,CREATOR_CONTENT_TOP+i*62,780,58)
 if tab==6 and mfu and i>=3: return Rect2(713,570+(i-3)*75,780,70)
 if tab==2: return gallery(tab,mfu)
 if tab==8: return Rect2(713,249+i*88,780,80)
 var spacing:int=65 if tab==1 or (mfu and tab==3) else 75
 return Rect2(713,CREATOR_CONTENT_TOP+i*spacing,780,spacing-5)

func slide_value(k:int,x_pos:float)->void:
 var lim:Array=LIMITS[k]
 draft.look[k]=roundi(lerpf(lim[0],lim[1],clampf((x_pos-959)/414,0,1)))

const INITIAL_WEAPON_INDEX:=32

func roll_look()->void:
 remember()
 if beta_model(draft):
  var outfit_id:int=randi_range(0,4)
  apply_design(randi_range(0,DESIGN_NAMES.size()-1),false)
  draft.mfu_hair=randi_range(1,MFU_HAIR_COUNT-1)
  draft.look[CLOTHING]=outfit_id
  draft.look[5]=[0,1,2,3,4,5,6,7,8,BRUMA_ORANGE].pick_random()
  draft.look[7]=randi_range(0,VALUES[7].size()-1)
  draft.look[13]=clampi(draft.look[13]+randi_range(-6,6),MIN_HEIGHT_CM,MAX_HEIGHT_CM)
  draft.look[9]=[0,0,0,2,6,7,9,11].pick_random()
  draft.look[24]=randi_range(35,75)
  for k:int in [16,17,18,19,20,21,22,37,38]: draft.look[k]=randi_range(22,78)
  draft.look[6]=randi_range(0,2)
  draft.look[8]=randi_range(0,3)
  draft.look[12]=draft.look[5]
  draft.look[34]=randi_range(0,1)
  draft.look[25]=randi_range(0,65)
  if randi_range(0,5)==0:
   draft.look[26]=2
   lineage_changed()
  bare_preview=false
  restore_visible_page()
  dragging=-1
  return
 for k:int in range(VALUES.size()):
  if k==INITIAL_WEAPON_INDEX or k==0: continue
  if LIMITS.has(k):
   draft.look[k]=randi_range(LIMITS[k][0],LIMITS[k][1])
  else: draft.look[k]=randi_range(0,choice_count(k)-1)
 lineage_changed()
 draft.look[12]=draft.look[5]
 restore_visible_page()
 dragging=-1

var page:=0
var row:=0
var typing:=false
var select_name:=false
const PREVIEW_AREA:=Rect2(0,0,700,770)
var preview_scale:float=1.
var preview_foot:float=738.
var preview_drag:bool=false
var closeup:=false:
 set(value):
  closeup=value
  preview_scale=1.
  preview_foot=738.
  preview_drag=false

func custom_view()->bool:
 return preview_scale!=1. or preview_foot!=738.

func move_preview(factor:float,anchor:float,shift:float)->void:
 var height:float=PREVIEW_HEIGHT*draft.look[13]/175.
 var mfu:bool=beta_model(draft)
 var limit:float=(2700. if mfu else 2250.)/height
 var minimum:float=MFU_HEIGHT*unit/PREVIEW_HEIGHT if mfu else MIN_PREVIEW_SCALE
 if closeup and not custom_view():
  preview_scale=2250./height
  preview_foot=2250.+(129. if draft.look[31] else 100.)
 var previous:float=preview_scale
 preview_scale=clampf(previous*factor,minimum,limit)
 var span:float=height*preview_scale
 var target:float=anchor+(preview_foot-anchor)*preview_scale/previous+shift
 preview_foot=clampf(target,minf(738.,span+90.),maxf(738.,span+170.))
 if closeup and not custom_view(): closeup=false
 if ruler_drag and not ruler_visible():
  ruler_drag=false
  dragging=-1

func preview_mouse(event:InputEvent)->bool:
 if event is InputEventMouseMotion and preview_drag:
  preview_drag=bool(event.button_mask&MOUSE_BUTTON_MASK_LEFT)
  if preview_drag: move_preview(1.,0.,event.relative.y)
  return true
 if not event is InputEventMouseButton: return false
 if event.button_index==MOUSE_BUTTON_LEFT: preview_drag=false
 if not event.pressed or not PREVIEW_AREA.has_point(event.position): return false
 if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
  var steps:float=event.factor if event.factor>0 else 1.
  move_preview(pow(1.14,steps if event.button_index==MOUSE_BUTTON_WHEEL_UP else -steps),event.position.y,0.)
  return true
 if event.button_index==MOUSE_BUTTON_LEFT and (not ruler_visible() or not RULER.has_point(event.position)):
  preview_drag=true
  return true
 return false
var missing_name:=false

func hero_name(id:int)->String:
 if id==0 and female and profile.is_empty(): return tr(DESIGN_NAMES[2])
 return profile.label if id==0 and not profile.is_empty() else NAMES[FORMS[id]]

func edit_profile()->void:
 draft=profile.duplicate(true) if profile else {"label":"","look":BASE_LOOK.duplicate()}
 upgrade(draft.look)
 draft.look[13]=clampi(draft.look[13],MIN_HEIGHT_CM,MAX_HEIGHT_CM)
 if not profile:
  draft.look[CLOTHING]=4
  draft.look[0]=1
  draft.look[INITIAL_WEAPON_INDEX]=-1
  apply_design(2)
 prepare_female(draft)
 baseline=draft.look.duplicate()
 baseline_hair=int(draft.get("mfu_hair",0))
 previous_looks.clear()
 bare_preview=false
 preview_direction=0
 dragging=-1
 panel="creator"
 boxes.clear()
 page=0
 row=0
 typing=false
 missing_name=false
 closeup=true

const NAME_BACK:=Rect2(815,500,220,56)
const NAME_SAVE:=Rect2(1100,500,300,56)
const NAME_CHARS:="ABCDEFGHIJKLMNOPQRSTUVWXYZÑÁÉÍÓÚabcdefghijklmnopqrstuvwxyzñáéíóú0123456789 "
var name_index:int=-1

const UNDO_BUTTON:=Rect2(1080,48,125,56)
const RESET_BUTTON:=Rect2(1217,48,154,56)
const RANDOM_BUTTON:=Rect2(1383,48,120,56)
const VIEW_BUTTON:=Rect2(85,817,150,56)
const OUTFIT_BUTTON:=Rect2(245,817,170,56)
const ROTATE_BUTTON:=Rect2(425,817,200,56)
const PREVIOUS_BUTTON:=Rect2(704,815,208,60)
const NEXT_BUTTON:=Rect2(1148,815,355,60)

func arm_ready()->bool:
 var arm:int=draft.look[INITIAL_WEAPON_INDEX]
 return arm>=0 and arm<ARMS.size()

func can_save_profile()->bool:
 return arm_ready() and not draft.label.strip_edges().is_empty()

func begin_name(pad:bool=false)->void:
 if not arm_ready(): return
 if page==1: bare_preview=false
 typing=true
 dragging=-1
 ruler_drag=false
 missing_name=false
 select_name=not draft.label.is_empty()
 name_index=0 if pad else -1

func name_input(event:InputEvent)->void:
 var click:bool=event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT
 if click and navigate_creator(event.position): return
 var pad:=event is InputEventJoypadButton
 if event.is_action_pressed(&"ui_cancel") or (click and NAME_BACK.has_point(event.position)):
  typing=false
  if page==1: bare_preview=true
  missing_name=false
  select_name=false
  return
 if event.is_action_pressed(&"ui_text_submit") or (pad and event.is_action_pressed(&"ui_accept")) or (click and NAME_SAVE.has_point(event.position) and can_save_profile()):
  commit_profile()
  return
 var letter:String=""
 var erase:=event.is_action_pressed(&"ui_text_backspace",true)
 if pad and event.pressed:
  name_index=maxi(name_index,0)
  if event.is_action_pressed(&"ui_up") or event.is_action_pressed(&"ui_down"):
   name_index=posmod(name_index+(1 if event.is_action_pressed(&"ui_down") else -1),NAME_CHARS.length())
  elif event.is_action_pressed(&"ui_right"): letter=NAME_CHARS[name_index]
  elif event.is_action_pressed(&"ui_left"): erase=true
 elif event is InputEventKey and event.pressed:
  name_index=-1
  if event.is_action_pressed(&"ui_text_select_all"): select_name=true
  elif event.unicode>=32 and not event.ctrl_pressed and not event.meta_pressed and not event.echo:
   letter=String.chr(event.unicode)
 if erase or not letter.is_empty():
  if select_name: draft.label=""
  select_name=false
  if erase: draft.label=draft.label.left(-1)
  elif draft.label.length()<20: draft.label+=letter
  missing_name=false

func commit_profile()->void:
 if not typing or not arm_ready(): return
 draft.label=draft.label.strip_edges()
 if draft.label.is_empty():
  typing=true
  missing_name=true
  return
 typing=false
 select_name=false
 profile=draft.duplicate(true)
 female=profile.look[0]==1
 if hero!=0:
  hero=0
  axe_out=false
 panel=""
 notify("Perfil guardado  ·  "+profile.label)

const FEMALE_TABS:=[0,6,5,1,3,2,8,7]
const MALE_TABS:=[0,6,5,1,3,2,8,4,7]

func creator_tabs()->Array:
 return FEMALE_TABS if draft.look[0]==1 else MALE_TABS

func restore_visible_page()->void:
 if page not in creator_tabs(): select_page(2)
 row=mini(row,creator_fields().size()-1)

const STEP_LABELS:=["Estilo","Cuerpo","Cabello","Rostro","Barba","Piel","Linaje","Arma","Color"]

static func step_rect(index:int,count:int)->Rect2:
 var spacing:float=780./count
 return Rect2(713.+(index-.5)*spacing,137.,spacing,76.)

func navigate_creator(point:Vector2)->bool:
 var steps:Array=creator_tabs()
 for i:int in range(steps.size()+1):
  if not step_rect(i,steps.size()).has_point(point): continue
  if i==steps.size():
   if not typing: begin_name()
  elif typing or page!=steps[i]:
   missing_name=false
   select_name=false
   select_page(steps[i])
  return true
 return false

func creator_step(delta:int,pad:bool=false)->void:
 var steps:Array=creator_tabs()
 var next:int=steps.find(page)+delta
 if next<0:
  open_wheel(1)
 elif next>=steps.size():
  begin_name(pad)
 else:
  select_page(steps[next])

func select_page(j:int)->void:
 var target:=posmod(j,PAGES.size())
 if target not in creator_tabs(): target=2
 if target==1 and (page!=1 or typing): bare_preview=true
 elif page==1 and target!=1: bare_preview=false
 page=target
 row=0
 dragging=-1
 closeup=page not in [1,7]
 typing=false

func selected_design()->int:
 for i:int in range(DESIGN_NAMES.size()):
  var dye:int=FEMALE_DYES[i] if draft.look[0]==1 else DESIGNS[i][1]
  if beta_model(draft) and draft.get("mfu_hair",0)!=MFU_STYLES[i]: continue
  if draft.look[4]==DESIGNS[i][0] and draft.look[5]==dye and draft.look[26]==STYLE_LINEAGE[i]:
   return i
 return -1

const HAIR_COLUMNS:=6

func move_creator_row(step:int)->void:
 if page!=2:
  row=posmod(row+step,creator_fields().size())
  return
 var beta:bool=beta_model(draft)
 var cut:int=int(draft.get("mfu_hair",0)) if beta else int(draft.look[4])
 var column:int=cut%HAIR_COLUMNS
 var rows:int=ceili(float(gallery_count(2,beta)-column)/HAIR_COLUMNS)
 var target:int=column+HAIR_COLUMNS*posmod(floori(float(cut)/HAIR_COLUMNS)+step,rows)
 if target!=cut: adjust_feature(target-cut)

func adjust_feature(step:int)->void:
 if page==0 and creator_fields()[row]==4:
  apply_design(posmod(maxi(0,selected_design())+step,DESIGN_NAMES.size()))
  return
 var k:int=creator_fields()[row]
 remember()
 if k==4 and page==2 and beta_model(draft):
  draft.mfu_hair=posmod(int(draft.get("mfu_hair",0))+step,MFU_HAIR_COUNT)
  return
 if LIMITS.has(k):
  draft.look[k]=clampi(draft.look[k]+step,LIMITS[k][0],LIMITS[k][1])
  return
 if k==INITIAL_WEAPON_INDEX:
  var position:int=ARM_ORDER.find(draft.look[k])
  if position<0 and step<0: position=0
  draft.look[k]=ARM_ORDER[posmod(position+step,ARM_ORDER.size())]
  return
 if k in CUSTOM_DYES and draft.look[k]<0:
  draft.look[k]=0 if step>0 else choice_count(k)-1
  return
 draft.look[k]=posmod(draft.look[k]+step,choice_count(k))
 if k==CLOTHING:
  bare_preview=false
  closeup=false
 if k==0:
  apply_design(2,false)
 if k==26: lineage_changed()
 if k==3: set_skin(draft.look,SKIN_SWATCHES[draft.look[3]])

static func gallery(tab:int,with_clothing:bool=false)->Rect2:
 if tab==2: return Rect2(713,259,780,500) if with_clothing else Rect2(713,294,780,420)
 if tab==0: return Rect2(713,354 if with_clothing else 300,780,450)
 return Rect2(713,CREATOR_CONTENT_TOP+186,780,266) if tab==4 else Rect2(713,572,780,150)

const MFU_HAIR_COUNT:=preload("res://scripts/mfu_hair.gd").COUNT

static func gallery_count(tab:int,beta:bool=false)->int:
 if tab==2 and beta: return MFU_HAIR_COUNT
 return DESIGN_NAMES.size() if tab==0 else VALUES[4 if tab==2 else 10].size()

static func gallery_cell(tab:int,i:int,with_clothing:bool=false,beta:bool=false)->Rect2:
 var area:=gallery(tab,with_clothing)
 if tab==2 and beta:
  var span:float=area.size.x/HAIR_COLUMNS
  return Rect2(area.position+Vector2(span*(i%HAIR_COLUMNS),125*(i/HAIR_COLUMNS)),Vector2(span-4,120))
 if tab==0: return Rect2(area.position+Vector2(260*(i%3),225*(i/3)),Vector2(256,218))
 var h:=area.size.y/2
 var w:=area.size.x/mini(6,gallery_count(tab)-6*(i/6))
 return Rect2(area.position+Vector2(w*(i%6),h*(i/6)),Vector2(w-4,h-5))

static func skin_chip(tab:int)->Rect2:
 if tab==5: return Rect2(1300,feature_rect(tab,0).position.y,191,70)
 return Rect2()

func creator_input(event:InputEvent)->void:
 if dragging<0 and preview_mouse(event):
  get_viewport().set_input_as_handled()
  return
 var stage:=get_node("Stage")
 if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and not typing:
  var point:Vector2=event.position
  if VIEW_BUTTON.has_point(point) or OUTFIT_BUTTON.has_point(point) or ROTATE_BUTTON.has_point(point):
   dragging=-1
   ruler_drag=false
   if VIEW_BUTTON.has_point(point): closeup=not closeup
   elif OUTFIT_BUTTON.has_point(point): bare_preview=not bare_preview
   else: rotate_preview()
   get_viewport().set_input_as_handled()
   return
 if stage.skin_dialog:
  if event.is_action_pressed(&"ui_cancel"):
   stage.close_skin_dialog(false)
   get_viewport().set_input_as_handled()
  elif stage.color_navigation(event):
   get_viewport().set_input_as_handled()
  return
 if event.is_action_pressed(&"creator_view",false,true):
  closeup=not closeup
  get_viewport().set_input_as_handled()
  return
 if page in [2,8] and event.is_action_pressed(&"creator_hair_view"):
  select_page(8 if page==2 else 2)
  dragging=-1
  get_viewport().set_input_as_handled()
  return
 if event.is_action_pressed(&"creator_previous") or event.is_action_pressed(&"creator_next"):
  creator_step(-1 if event.is_action_pressed(&"creator_previous") else 1,event is InputEventJoypadButton)
  get_viewport().set_input_as_handled()
  return
 if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
  var steps:Array=creator_tabs()
  if step_rect(0,steps.size()).merge(step_rect(steps.size(),steps.size())).has_point(event.position):
   var direction:int=-1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1
   var target:int=clampi(steps.find(page)+direction,0,steps.size()-1)
   if steps[target]!=page: select_page(steps[target])
   get_viewport().set_input_as_handled()
  return
 if event.is_action_pressed(&"creator_color") and creator_fields()[row] in CUSTOM_DYES:
  stage.open_skin_dialog(creator_fields()[row])
  get_viewport().set_input_as_handled()
  return
 upgrade(draft.look)
 if event is InputEventMouseMotion and dragging>=0:
  if event.button_mask&MOUSE_BUTTON_MASK_LEFT:
   var pointer:=get_viewport().get_mouse_position()
   if ruler_drag: ruler_value(pointer.y)
   else: slide_value(dragging,pointer.x)
  else: dragging=-1
  return
 if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
  dragging=-1
  ruler_drag=false
  if not event.pressed: return
  var p:Vector2=event.position
  if navigate_creator(p): return
  if skin_chip(page).has_point(p):
   typing=false
   select_name=false
   stage.open_skin_dialog()
   get_viewport().set_input_as_handled()
   return
  if ruler_visible() and RULER.has_point(p):
   remember()
   dragging=13
   ruler_drag=true
   ruler_value(p.y)
   return
  if page in [0,2,4] and gallery(page,draft.look[0]==1).has_point(p):
   var beta_hair:bool=page==2 and beta_model(draft)
   for i:int in range(gallery_count(page,beta_hair)):
    if not gallery_cell(page,i,draft.look[0]==1,beta_hair).has_point(p): continue
    if page!=0: row=0
    if page==0:
     row=creator_fields().find(4)
     apply_design(i)
    elif beta_hair:
     remember()
     draft.mfu_hair=i
    else:
     remember()
     draft.look[4 if page==2 else 10]=i
    return
   return
  if PREVIOUS_BUTTON.has_point(p):
   creator_step(-1)
   return
  if RANDOM_BUTTON.has_point(p): roll_look()
  if UNDO_BUTTON.has_point(p):
   if previous_looks: draft=previous_looks.pop_back()
   restore_visible_page()
  if NEXT_BUTTON.has_point(p):
   creator_step(1)
   return
  if RESET_BUTTON.has_point(p):
   remember()
   draft.look=baseline.duplicate()
   if beta_model(draft): draft.mfu_hair=baseline_hair
   else: draft.erase("mfu_hair")
   restore_visible_page()
  for i:int in range(creator_fields().size()):
   if page==0 and creator_fields()[i]==4: continue
   var field:=creator_rect(i)
   if field.has_point(p):
    var k:int=creator_fields()[i]
    if k not in PALETTES and not LIMITS.has(k):
     var center_y:float=field.get_center().y
     for direction:int in [-1,1]:
      var center:=Vector2(ARROW_LEFT_X if direction<0 else ARROW_RIGHT_X,center_y)
      var arrow:=style_arrow(field,direction) if page==0 else Rect2(center-ARROW_HALF_SIZE,ARROW_HALF_SIZE*2.)
      if arrow.has_point(p):
       row=i
       adjust_feature(direction)
       return
     return
    row=i
    if k in PALETTES:
     if k in CUSTOM_DYES and dye_button(creator_rect(i).get_center().y).has_point(p):
      stage.open_skin_dialog(k)
      get_viewport().set_input_as_handled()
      return
     var j:=roundi((p.x-DYE_START)/DYE_STEP) if k in CUSTOM_DYES else roundi((p.x-965)/48)
     if j>=0 and j<choice_count(k):
      remember()
      draft.look[k]=j
      if k==3: set_skin(draft.look,SKIN_SWATCHES[j])
    elif LIMITS.has(k):
     if p.x>=935:
      remember()
      dragging=k
      slide_value(k,p.x)
  return
 if not event is InputEventKey or not event.pressed: return
 if event.is_action_pressed(&"ui_up") or event.is_action_pressed(&"ui_down"):
  move_creator_row(-1 if event.is_action_pressed(&"ui_up") else 1)
  return
 var key:int=event.keycode
 if event.echo and key not in [KEY_BACKSPACE,KEY_LEFT,KEY_RIGHT]: return
 match key:
  KEY_ESCAPE: open_wheel(1)
  KEY_TAB: creator_step(1)
  KEY_A,KEY_LEFT: adjust_feature(-1)
  KEY_D,KEY_RIGHT: adjust_feature(1)
  KEY_Z:
   if event.ctrl_pressed or event.meta_pressed:
    if previous_looks: draft=previous_looks.pop_back()
    restore_visible_page()
  KEY_ENTER,KEY_KP_ENTER: creator_step(1)
