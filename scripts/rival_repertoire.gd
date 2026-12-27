extends RefCounted

# Coreografía de los primeros cazadores de la cripta. Como en el Homúnculo,
# cada golpe se arma con todo el cuerpo y cada criatura tiene los suyos: el
# Ratero pincha y se encoge, el Roedor cierra los incisivos, el Vigía cumple
# su instrucción, el Lobo se abalanza y el Murciélago se deja caer.
# El dibujo, los huesos, los daños y el instante del contacto no cambian.
const Tactics=preload("res://scripts/rival_tactics.gd")
const Homunculus=preload("res://scripts/homunculus_motion.gd")
const Move=Tactics.Move
const FRAMES:=48
const THIEF:=0
const RODENT:=1
const WATCHMAN:=2
const SENTINEL:=54
const WOLF:=4
const BAT:=5

# Guardia en grados de elevación: brazo, antebrazo, arma y mano libre. En el
# Lobo, uñas y zarpa del fondo. Se miden contra el suelo, no contra el pecho.
const GUARD:={SENTINEL:Vector4(5,36,29,13),
 THIEF:Vector4(6,26,20,10),RODENT:Vector4.ZERO,WATCHMAN:Vector4(2,44,40,16),
 WOLF:Vector4(0,11,7,8),BAT:Vector4.ZERO}
# Giro del tronco sobre la cadera (radianes), avance y descenso (alturas) y
# corrección del cuello.
const CROUCH:={SENTINEL:Vector4(-.048,0,.006,.042),
 THIEF:Vector4(.07,.0,.022,-.05),RODENT:Vector4(.05,.0,.028,-.04),WATCHMAN:Vector4(-.022,.0,.008,.018),
 WOLF:Vector4(.085,.0,.034,-.075),BAT:Vector4(.03,.0,.0,-.03)}

# Duración de la descarga en segundos. Una daga vuela, una cuchilla pesa.
const SNAP:={SENTINEL:.225,THIEF:.13,RODENT:.17,WATCHMAN:.245,WOLF:.145,BAT:.16}
const COILED:=14.2

# Claves en el reloj del ataque: 13 es la carga completa, 23 el contacto y
# 32 el final de la ventana activa. Brazos y después tronco. La guardia abre
# y cierra cada golpe, por eso no se repite en la tabla.
const KEYS:={
 THIEF:{
  # Tajo rápido por encima del hombro. Se encoge detrás de la hoja.
  Move.CUT:[
   [3.,Vector4(0,20,30,14),Vector4(.12,-.01,.045,-.09)],
   [13.,Vector4(40,150,150,-34),Vector4(-.16,-.045,.005,.12)],
   [23.,Vector4(98,104,62,30),Vector4(.13,.06,.04,-.17)],
   [28.,Vector4(92,66,10,44),Vector4(.2,.07,.06,-.22)],
   [34.,Vector4(60,40,-6,36),Vector4(.14,.05,.05,-.16)],[44.]],
  # Desjarreta: se agacha del todo y siega las corvas.
  Move.LOW:[
   [7.,Vector4(-8,14,30,-20),Vector4(.14,-.03,.07,-.16)],
   [13.,Vector4(-18,10,64,-38),Vector4(.16,-.07,.1,-.2)],
   [23.,Vector4(78,70,30,24),Vector4(.2,.07,.05,-.24)],
   [28.,Vector4(104,84,20,34),Vector4(.2,.085,.045,-.24)],
   [33.,Vector4(100,88,36,30),Vector4(.13,.05,.048,-.16)],[44.]],
  # Puñalada: esconde la daga junto a la costilla y se estira entero.
  Move.THRUST:[
   [6.,Vector4(0,50,26,20),Vector4(.02,-.03,.04,-.02)],
   [13.,Vector4(-14,78,24,46),Vector4(-.07,-.085,.05,.05)],
   [23.,Vector4(134,104,30,-30),Vector4(.17,.1,.05,-.2)],
   [28.,Vector4(138,108,30,-44),Vector4(.19,.115,.055,-.22)],
   [33.,Vector4(96,84,26,-24),Vector4(.12,.06,.04,-.14)],[44.]],
  # Salto con la daga en alto, cae de rodillas sobre ella.
  Move.POUNCE:[
   [3.,Vector4(-4,22,30,-16),Vector4(.2,-.03,.1,-.22)],
   [13.,Vector4(62,164,140,52),Vector4(-.16,-.01,-.02,.14)],
   [23.,Vector4(100,98,48,-14),Vector4(.16,.05,.03,-.2)],
   [28.,Vector4(96,58,4,-30),Vector4(.26,.06,.09,-.3)],
   [35.,Vector4(60,40,0,-20),Vector4(.2,.03,.1,-.24)],[45.]],
  # Destripa de abajo arriba y acaba de puntillas.
  Move.RISE:[
   [6.,Vector4(-10,6,-6,10),Vector4(.17,-.03,.08,-.18)],
   [13.,Vector4(-24,-4,-20,30),Vector4(.24,-.055,.115,-.28)],
   [23.,Vector4(92,104,84,-10),Vector4(-.02,.06,.0,-.04)],
   [29.,Vector4(128,150,128,-26),Vector4(-.2,.055,-.03,.14)],
   [34.,Vector4(122,142,124,-22),Vector4(-.17,.045,-.02,.12)],
   [40.,Vector4(60,84,76,-6),Vector4(-.04,.02,.0,.02)],[46.]]},
 # Roedor V16. Hocico en centésimas de altura, inclinación en grados,
 # apertura de mandíbula y repliegue de oreja. Las patas llevan su propio ciclo.
 RODENT:{
  # Rasante: esconde el mentón entre las patas, estira el lomo.
  Move.LOW:[
   [8.,Vector4(-6,3,-4,8),Vector4(.12,-.03,.04,0)],
   [14.,Vector4(-9,-7,15,22),Vector4(.19,-.06,.06,0)],
   [20.,Vector4(8,-3,22,24),Vector4(.08,.02,.02,0)],
   [23.,Vector4(9,0,-14,18),Vector4(.05,.06,.02,0)],
   [32.,Vector4(8,0,-14,12),Vector4(.08,.04,.04,0)],
   [39.,Vector4(2,-4,-7,4),Vector4(-.05,.01,.0,0)],[46.]],
  # Chasquido corto: apunta con el hocico, cierra desde abajo y retira la nuca.
  Move.CUT:[
   [9.,Vector4(-4,-6,6,-9),Vector4(-.03,-.01,0,0)],
   [15.,Vector4(-10,-13,19,4),Vector4(-.09,-.05,-.02,0)],
   [20.,Vector4(7,-6,25,20),Vector4(.07,.01,0,0)],
   [23.,Vector4(8,-5,-14,26),Vector4(.12,.05,.01,0)],
   [32.,Vector4(7,-6,-14,12),Vector4(.05,.03,.02,0)],
   [37.,Vector4(-4,-11,-6,3),Vector4(-.08,-.02,0,0)],[45.]],
  # Mordida ascendente: parte del suelo y se sostiene sobre las ancas.
  Move.SWEEP:[
   [8.,Vector4(-5,5,-4,7),Vector4(.16,-.02,.04,0)],
   [14.,Vector4(-10,1,12,22),Vector4(.22,-.06,.06,0)],
   [20.,Vector4(5,-15,25,27),Vector4(-.09,0,-.08,0)],
   [23.,Vector4(6,-17,-14,24),Vector4(-.23,.04,-.14,0)],
   [32.,Vector4(6,-15,-14,16),Vector4(-.20,.04,-.12,0)],
   [38.,Vector4(1,1,-1,4),Vector4(.1,.02,.03,0)],[46.]],
  # Salto: compresión, vuelo, caída con los dientes por delante.
  Move.POUNCE:[
   [4.,Vector4(-3,-8,2,2),Vector4(-.08,-.01,-.02,0)],
   [9.,Vector4(-13,3,-6,26),Vector4(.19,-.09,.07,0)],
   [10.5,Vector4(-13,2,-5,30),Vector4(.2,-.09,.07,0)],
   [12.,Vector4(-3,-12,6,34),Vector4(-.05,0,-.015,0)],
   [14.5,Vector4(6,-18,11,32),Vector4(-.16,.04,-.045,0)],
   [17.5,Vector4(9,-9,18,29),Vector4(-.06,.04,-.02,0)],
   [21.,Vector4(11,0,25,26),Vector4(.1,.06,.01,0)],
   [23.,Vector4(12,0,-14,24),Vector4(.17,.08,.04,0)],
   [28.,Vector4(11,0,-14,15),Vector4(.2,.06,.065,0)],
   [32.,Vector4(10,0,-13,13),Vector4(.11,.04,.03,0)],
   [36.,Vector4(-3,-12,3,5),Vector4(-.08,-.02,-.01,0)],
   [41.,Vector4(-2,1,-3,0),Vector4(.03,0,.01,0)],[46.]],
  # Persecución: apunta, galopa con la boca abierta y clava las patas.
  Move.RUSH:[
   [6.,Vector4(-5,1,-2,14),Vector4(.09,-.04,.04,0)],
   [12.,Vector4(1,-3,8,24),Vector4(.15,.02,.02,0)],
   [20.,Vector4(13,-3,22,30),Vector4(.1,.04,.01,0)],
   [23.,Vector4(15,-2,-14,27),Vector4(.16,.09,.03,0)],
   [32.,Vector4(14,-2,-14,15),Vector4(.09,.07,.02,0)],
   [39.,Vector4(-3,-8,3,7),Vector4(-.09,0,0,0)],[46.]]},
 WATCHMAN:{
  # Estocada de manual: retira el codo, fondo largo, vuelve a la línea.
  Move.THRUST:[
   [6.,Vector4(-4,64,34,28),Vector4(-.05,-.04,.02,.05)],
   [13.,Vector4(-16,84,26,44),Vector4(-.046,-.06,.049,.07)],
   [23.,Vector4(118,92,27,-29),Vector4(.16,.11,.055,-.17)],
   [29.,Vector4(125,97,26,-32),Vector4(.18,.13,.065,-.19)],
   [34.,Vector4(90,88,32,-26),Vector4(.1,.07,.04,-.11)],[44.]],
  # Tajo de parada: la hoja sube recta y baja por la misma línea.
  Move.CUT:[
   [5.,Vector4(6,70,70,10),Vector4(-.04,-.02,.0,.04)],
   [13.,Vector4(93,165,146,-24),Vector4(-.11,-.051,.028,.11)],
   [16.,Vector4(107,163,137,-21),Vector4(-.054,-.02,.022,.068)],
   [23.,Vector4(98,95,37,26),Vector4(.1,.06,.03,-.13)],
   [28.,Vector4(104,74,18,38),Vector4(.17,.08,.055,-.2)],
   [34.,Vector4(74,56,16,28),Vector4(.11,.05,.045,-.13)],[44.]],
  # Rodilla a tierra y corte a ras de losa.
  Move.LOW:[
   [6.,Vector4(-4,50,60,-8),Vector4(.05,-.03,.04,-.04)],
   [13.,Vector4(-18,40,96,-26),Vector4(.13,-.055,.083,-.085)],
   [23.,Vector4(82,66,14,20),Vector4(.17,.07,.045,-.2)],
   [28.,Vector4(108,82,22,32),Vector4(.18,.09,.05,-.21)],
   [33.,Vector4(98,82,32,26),Vector4(.12,.05,.045,-.14)],[44.]],
  # Levanta la guardia ajena y remata mirando a la punta.
  Move.RISE:[
   [6.,Vector4(-8,16,10,10),Vector4(.1,-.03,.06,-.1)],
   [13.,Vector4(-26,-4,-16,28),Vector4(.23,-.032,.094,-.19)],
   [23.,Vector4(89,96,39,-8),Vector4(-.03,.06,.0,-.01)],
   [29.,Vector4(148,173,149,-32),Vector4(-.2,.06,-.03,.16)],
   [34.,Vector4(126,146,128,-18),Vector4(-.17,.05,-.02,.13)],
   [40.,Vector4(62,94,86,.0),Vector4(-.05,.02,.0,.04)],[46.]],
  # Tras prometer el tajo alto deja caer la hoja y entra por debajo.
  Move.FEINT:[
   [6.,Vector4(52,137,121,-8),Vector4(-.08,-.03,.0,.07)],
   [13.,Vector4(-4,60,70,-20),Vector4(.125,-.036,.068,-.076)],
   [23.,Vector4(96,76,15,24),Vector4(.17,.08,.038,-.19)],
   [28.,Vector4(118,88,22,30),Vector4(.18,.1,.041,-.2)],
   [34.,Vector4(86,72,28,22),Vector4(.11,.05,.06,-.13)],[44.]]},
 SENTINEL:{
  # Paso de ruptura. Recoge la punta a la cadera y extiende el codo al plantar.
  Move.RUSH:[
   [6.,Vector4(-12,46,9,24),Vector4(.04,-.045,.05,-.05)],
   [12.,Vector4(-34,66,21,55),Vector4(.08,-.095,.09,-.08)],
   [17.,Vector4(22,82,28,12),Vector4(.17,.015,.07,-.15)],
   [23.,Vector4(122,98,31,-48),Vector4(.19,.12,.064,-.18)],
   [27.,Vector4(135,104,35,-52),Vector4(.2,.133,.067,-.2)],
   [35.,Vector4(78,74,16,-14),Vector4(.09,.07,.045,-.1)],[45.]],
  # Salto de ejecución. Comprime las piernas, recoge la hoja y amortigua la caída.
  Move.POUNCE:[
   [5.,Vector4(2,38,19,32),Vector4(.13,-.04,.09,-.12)],
   [10.,Vector4(42,112,89,54),Vector4(.06,-.07,.11,-.06)],
   [15.,Vector4(111,171,166,19),Vector4(-.18,.01,-.02,.16)],
   [18.,Vector4(145,182,154,-9),Vector4(-.09,.04,-.01,.07)],
   [23.,Vector4(110,94,23,29),Vector4(.19,.093,.069,-.17)],
   [27.,Vector4(92,59,5,45),Vector4(.3,.11,.115,-.25)],
   [32.,Vector4(84,62,7,36),Vector4(.24,.09,.093,-.21)],
   [41.,Vector4(24,56,36,22),Vector4(.03,.01,.031,-.04)],[47.]],
  # Revés de réplica. Cruza la guarda y abre la línea a la altura de las costillas.
  Move.SWEEP:[
   [6.,Vector4(48,109,91,-12),Vector4(-.04,-.016,.03,.04)],
   [13.,Vector4(67,154,122,38),Vector4(-.08,-.06,.042,.08)],
   [18.,Vector4(72,118,76,15),Vector4(.025,.01,.05,-.03)],
   [23.,Vector4(107,88,26,-32),Vector4(.14,.08,.048,-.13)],
   [29.,Vector4(132,106,13,-46),Vector4(.18,.1,.066,-.15)],
   [36.,Vector4(74,80,40,0),Vector4(.065,.04,.03,-.05)],[45.]],
  # Estocada de manual: retira el codo, fondo largo, vuelve a la línea.
  Move.THRUST:[
   [6.,Vector4(-4,64,34,28),Vector4(-.05,-.04,.02,.05)],
   [13.,Vector4(-16,84,26,44),Vector4(-.1,-.1,.04,.09)],
   [23.,Vector4(127,99,29,-34),Vector4(.16,.11,.055,-.17)],
   [29.,Vector4(134,108,32,-46),Vector4(.18,.13,.065,-.19)],
   [34.,Vector4(90,88,32,-26),Vector4(.1,.07,.04,-.11)],[44.]],
  # Tajo de parada: la hoja sube recta y baja por la misma línea.
  Move.CUT:[
   [5.,Vector4(6,70,70,10),Vector4(-.04,-.02,.0,.04)],
   [13.,Vector4(109,177,154,-30),Vector4(-.17,-.069,-.014,.14)],
   [16.,Vector4(128,176,145,-31),Vector4(-.09,-.02,.004,.09)],
   [23.,Vector4(104,99,37,26),Vector4(.1,.06,.03,-.13)],
   [28.,Vector4(104,74,18,38),Vector4(.17,.08,.055,-.2)],
   [34.,Vector4(74,56,16,28),Vector4(.11,.05,.045,-.13)],[44.]],
  # Rodilla a tierra y corte a ras de losa.
  Move.LOW:[
   [6.,Vector4(-4,50,60,-8),Vector4(.05,-.03,.04,-.04)],
   [13.,Vector4(-18,40,96,-26),Vector4(.07,-.08,.085,-.06)],
   [23.,Vector4(84,70,9,20),Vector4(.17,.07,.045,-.2)],
   [28.,Vector4(108,82,8,32),Vector4(.18,.09,.05,-.21)],
   [33.,Vector4(98,82,32,26),Vector4(.12,.05,.045,-.14)],[44.]],
  # Levanta la guardia ajena y remata mirando a la punta.
  Move.RISE:[
   [6.,Vector4(-8,16,10,10),Vector4(.1,-.03,.06,-.1)],
   [13.,Vector4(-26,-4,-16,28),Vector4(.18,-.06,.1,-.2)],
   [23.,Vector4(94,94,34,-8),Vector4(-.03,.06,.0,-.01)],
   [29.,Vector4(156,182,154,-39),Vector4(-.2,.06,-.03,.16)],
   [34.,Vector4(126,146,128,-18),Vector4(-.17,.05,-.02,.13)],
   [40.,Vector4(62,94,86,.0),Vector4(-.05,.02,.0,.04)],[46.]],
  # Tras prometer el tajo alto deja caer la hoja y entra por debajo.
  Move.FEINT:[
   [6.,Vector4(10,110,110,10),Vector4(-.08,-.03,.0,.07)],
   [13.,Vector4(-4,60,70,-20),Vector4(.08,-.07,.045,-.06)],
   [23.,Vector4(100,80,14,24),Vector4(.17,.08,.038,-.19)],
   [28.,Vector4(118,88,22,30),Vector4(.18,.1,.041,-.2)],
   [34.,Vector4(86,72,28,22),Vector4(.11,.05,.06,-.13)],[44.]],
  # Suspende el filo sobre la nuca, planta el pie y hunde el hombro.
  Move.CRUSH:[
   [7.,Vector4(38,106,95,-5),Vector4(-.06,-.04,.04,.06)],
   [13.,Vector4(124,186,174,-24),Vector4(-.21,-.06,-.018,.2)],
   [17.,Vector4(146,191,165,-28),Vector4(-.11,.02,.01,.11)],
   [23.,Vector4(108,92,18,26),Vector4(.22,.105,.07,-.2)],
   [27.,Vector4(92,62,4,36),Vector4(.31,.1,.104,-.26)],
   [34.,Vector4(86,61,6,28),Vector4(.28,.08,.089,-.24)],
   [41.,Vector4(30,46,19,15),Vector4(.08,.02,.04,-.07)],[47.]]},
 WOLF:{
  # Se aplasta, se abre en el aire y cae con las dos zarpas al cuello.
  Move.POUNCE:[
   [3.,Vector4(2,26,20,2),Vector4(.22,-.06,.11,-.24)],
   [13.5,Vector4(112,148,146,100),Vector4(-.22,.0,-.035,.19)],
   [23.,Vector4(70,102,84,72),Vector4(.08,-.05,.01,-.12)],
   [28.,Vector4(40,74,42,30),Vector4(.24,.0,.085,-.31)],
   [36.,Vector4(8,38,10,10),Vector4(.21,.02,.09,-.27)],[46.]],
  # Prueba las patas: el hombro toca casi el suelo antes de arañar.
  Move.LOW:[
   [6.,Vector4(-16,18,20,6),Vector4(.14,-.06,.06,-.14)],
   [13.,Vector4(26,96,108,14),Vector4(.12,-.11,.09,-.12)],
   [23.,Vector4(66,82,74,84),Vector4(.2,-.028,.085,-.24)],
   [28.,Vector4(76,72,54,34),Vector4(.24,.035,.095,-.29)],
   [35.,Vector4(34,46,30,8),Vector4(.17,.04,.07,-.2)],[45.]],
  # Zarpazo desde la cresta, con todo el lomo detrás.
  Move.CUT:[
   [3.,Vector4(6,34,28,12),Vector4(.145,-.03,.06,-.145)],
   [13.,Vector4(117,146,144,34),Vector4(-.175,-.065,-.012,.155)],
   [23.,Vector4(64,110,90,88),Vector4(.1,-.052,.03,-.15)],
   [28.,Vector4(22,80,40,36),Vector4(.24,.02,.08,-.3)],
   [36.,Vector4(-2,42,12,8),Vector4(.18,.03,.07,-.22)],[46.]],
  # Galopa con el hocico bajo y engancha al alcanzar a la presa.
  Move.RUSH:[
   [6.,Vector4(-20,8,-6,34),Vector4(.22,-.05,.085,-.24)],
   [13.,Vector4(30,96,112,-8),Vector4(.2,-.05,.08,-.25)],
   [23.,Vector4(66,94,84,86),Vector4(.17,-.029,.04,-.23)],
   [28.,Vector4(72,82,50,36),Vector4(.23,.03,.06,-.29)],
   [35.,Vector4(46,70,50,30),Vector4(.13,.04,.045,-.17)],[46.]],
  # Las uñas salen de la losa y el lobo se alza sobre las patas.
  Move.RISE:[
   [6.,Vector4(-18,6,-6,22),Vector4(.2,-.04,.09,-.24)],
   [13.,Vector4(-26,12,-4,40),Vector4(.27,-.08,.12,-.34)],
   [23.,Vector4(90,92,94,46),Vector4(.0,-.011,.0,-.06)],
   [29.,Vector4(126,118,126,74),Vector4(-.24,.01,-.044,.185)],
   [34.,Vector4(122,116,124,70),Vector4(-.23,.04,-.04,.18)],
   [40.,Vector4(50,70,64,16),Vector4(-.04,.02,.0,.02)],[46.]],
  # Amaga con una zarpa y entra con la otra.
  Move.FEINT:[
   [6.,Vector4(42,84,88,6),Vector4(-.1,-.05,.0,.08)],
   [13.,Vector4(18,74,96,40),Vector4(.15,-.1,.08,-.15)],
   [23.,Vector4(68,84,78,78),Vector4(.18,-.018,.075,-.22)],
   [28.,Vector4(78,74,52,40),Vector4(.23,.04,.09,-.28)],
   [34.,Vector4(38,52,40,42),Vector4(.12,.04,.055,-.15)],[45.]]},
 # El Murciélago no blande nada: su primera columna reparte la intención
 # entre mordisco, chillido, batida ascendente y pasada rasante. El cuerpo
 # entero cabecea en el aire como el de un ave de presa.
 BAT:{
  # Trepa, se cuelga un instante y se deja caer de cabeza.
  Move.DIVE:[
   [4.,Vector4(.4,0,0,0),Vector4(.16,-.02,.06,-.16)],
   [13.,Vector4(1,0,0,0),Vector4(-.3,-.05,-.06,.24)],
   [23.,Vector4(1,0,0,0),Vector4(.3,.06,.03,-.3)],
   [28.,Vector4(1,0,0,0),Vector4(.38,.07,.06,-.36)],
   [34.,Vector4(.6,0,0,0),Vector4(.16,.03,.05,-.16)],
   [40.,Vector4.ZERO,Vector4(-.1,.0,.0,.1)],[47.]],
  # Salto corto con la boca por delante.
  Move.POUNCE:[
   [4.,Vector4(.4,0,0,0),Vector4(.18,-.04,.08,-.17)],
   [13.,Vector4(1,0,0,0),Vector4(-.2,-.02,-.02,.17)],
   [23.,Vector4(1,0,0,0),Vector4(.2,.06,.02,-.22)],
   [28.,Vector4(1,0,0,0),Vector4(.26,.07,.06,-.28)],
   [35.,Vector4(.5,0,0,0),Vector4(.14,.03,.05,-.15)],
   [41.,Vector4.ZERO,Vector4(.0,.01,.01,.0)],[46.]],
  # Zarpazo al paso, colgado del ala.
  Move.CUT:[
   [5.,Vector4.ZERO,Vector4(.08,-.02,.03,-.08)],
   [13.,Vector4.ZERO,Vector4(-.16,-.06,.0,.14)],
   [23.,Vector4.ZERO,Vector4(.13,.06,.03,-.16)],
   [28.,Vector4.ZERO,Vector4(.2,.08,.05,-.23)],
   [35.,Vector4.ZERO,Vector4(.12,.04,.04,-.14)],[45.]],
  # Pasada rasante, con el pecho casi en la losa.
  Move.LOW:[
   [6.,Vector4(0,0,0,.6),Vector4(.12,-.04,.05,-.12)],
   [13.,Vector4(0,0,0,1),Vector4(.14,-.08,.07,-.14)],
   [23.,Vector4(0,0,0,1),Vector4(.24,.06,.08,-.27)],
   [28.,Vector4(0,0,0,1),Vector4(.26,.08,.09,-.28)],
   [34.,Vector4(0,0,0,.6),Vector4(.15,.04,.06,-.17)],
   [41.,Vector4.ZERO,Vector4(.05,.01,.01,-.05)],[46.]],
  # Se encoge y sube de un aletazo, con el pecho abierto.
  Move.RISE:[
   [6.,Vector4(0,0,.6,0),Vector4(.16,-.03,.06,-.18)],
   [13.,Vector4(0,0,1,0),Vector4(.26,-.05,.1,-.3)],
   [23.,Vector4(0,0,1,0),Vector4(-.04,.05,-.02,.0)],
   [29.,Vector4(0,0,1,0),Vector4(-.28,.04,-.07,.24)],
   [34.,Vector4(0,0,.6,0),Vector4(-.24,.03,-.05,.2)],
   [41.,Vector4.ZERO,Vector4(-.05,.01,.0,.03)],[46.]],
  # Llena el pecho y vacía los pulmones en un chillido sostenido.
  Move.BOLT:[
   [6.,Vector4(0,.5,0,0),Vector4(-.06,-.03,.0,.06)],
   [13.,Vector4(0,1,0,0),Vector4(-.24,-.06,-.02,.24)],
   [23.,Vector4(0,1,0,0),Vector4(.12,.05,.02,-.1)],
   [30.,Vector4(0,1,0,0),Vector4(.1,.04,.02,-.09)],
   [40.,Vector4.ZERO,Vector4(.05,.01,.01,-.04)],[46.]]}}

# Golpe que promete el amago. El Vigía enseña el tajo y el Lobo el zarpazo.
const PROMISE:=Move.CUT
# El amago no llega a armar el golpe entero: así vuelve a tiempo a la guardia.
# El Lobo sólo insinúa la zarpa: su brazo es largo y amaga muy deprisa.
static func sham(id:int)->float:
 return .62 if id==WOLF else .74

static var tracks:Dictionary[int,Homunculus.Track]={}

static func has(id:int)->bool:
 return KEYS.has(id)

static func track(id:int,move:int)->Homunculus.Track:
 var key:int=id*32+move
 var found:Homunculus.Track=tracks.get(key)
 if found!=null: return found
 found=Homunculus.Track.new()
 var rest:Array=[GUARD[id],CROUCH[id]]
 var keys:Array=[[0.]+rest]
 for row:Array in KEYS[id].get(move,KEYS[id][Move.CUT]): keys.append(row if row.size()>1 else row+rest)
 if keys[-1][0]<FRAMES-1.: keys.append([FRAMES-1.]+rest)
 var lag:Vector4=Vector4.ZERO if id in [BAT,RODENT] else Homunculus.LAG
 found.arms=smooth(Homunculus.chain(Homunculus.curve(keys,1),lag))
 found.trunk=smooth(Homunculus.chain(Homunculus.curve(keys,2),-Homunculus.LEAD*Vector4.ONE))
 tracks[key]=found
 return found

static func smooth(points:PackedVector4Array)->PackedVector4Array:
 return Homunculus.soften(Homunculus.soften(points))

static func arms(id:int,move:int,frame:float)->Vector4:
 return Homunculus.sample(track(id,move).arms,frame)

static func trunk(id:int,move:int,frame:float)->Vector4:
 return Homunculus.sample(track(id,move).trunk,frame)

# Se arma deprisa, aguanta y descarga. El contacto no cambia de instante.
static func windup_frame(id:int,left:float,wind:float)->float:
 var snap:float=minf(SNAP[id],.6*wind)
 if left<=snap: return COILED+(Homunculus.CONTACT-COILED)*pow(1.-maxf(0.,left)/snap,1.4)
 var t:float=(wind-left)/(wind-snap)
 return COILED*(.45*smoothstep(0.,.9,t)+.55*t)

static func follow_frame(t:float)->float:
 return Homunculus.CONTACT+(Homunculus.RELEASE-Homunculus.CONTACT)*(1.-pow(1.-clampf(t,0.,1.),1.8))

# Con el golpe armado tiemblan el brazo y la hoja.
static func strain(id:int,frame:float,seconds:float)->Vector4:
 if id==BAT: return Vector4.ZERO
 var held:float=smoothstep(7.,12.,frame)*(1.-smoothstep(13.5,16.,frame))
 return held*Vector4(.4,.7,1.5,.9)*(1.4 if id==WOLF else 1.)*sin((43. if id!=WATCHMAN else 61.)*seconds)

# Cuánto cae el cuerpo al soltar el aire después de una serie.
static func sigh(id:int,t:float)->Vector4:
 return Vector4(.045,-.004,.018,-.03)*(1.25 if id==RODENT or id==WOLF else .8)*Homunculus.exhale(t)

# Parte de la animación común que conservan en reposo y en marcha.
const ECHO:={THIEF:Vector2(.2,.2),RODENT:Vector2(1.,.45),WOLF:Vector2(.35,.2)}
# Aliento, vaivén, ritmo del vaivén y periodo de sus manías.
const HABIT:={SENTINEL:Vector4(.006,.011,.64,5.1),
 THIEF:Vector4(.022,.012,.9,7.4),RODENT:Vector4(.030,.010,1.1,4.3),WATCHMAN:Vector4(.008,.018,.7,6.7),
 WOLF:Vector4(.040,.020,1.05,5.2),BAT:Vector4(.024,.012,1.3,4.7)}
# Al andar: inclinación, caída en cada apoyo, contoneo y flexión.
const STEP:={SENTINEL:Vector4(.034,.009,.019,.014),
 THIEF:Vector4(.09,.008,.016,.034),RODENT:Vector4(.07,.034,.020,.030),WATCHMAN:Vector4(.012,.012,.032,.012),
 WOLF:Vector4(.085,.014,.08,.045),BAT:Vector4(.05,.0,.0,.0)}
# Al correr, inclinación añadida, y brazos: hombro, codo, arma y mano libre.
const SPRINT:={SENTINEL:.086,THIEF:.12,RODENT:.14,WATCHMAN:.07,WOLF:.15,BAT:.16}
const CHASE:={SENTINEL:Vector4(-3,6,9,5),
 THIEF:Vector4(-4,-8,-14,-8),RODENT:Vector4(5,1,6,9),WATCHMAN:Vector4(-4,8,14,6),
 WOLF:Vector4.ZERO,BAT:Vector4.ZERO}
const RETREAT:={SENTINEL:Vector4(2,10,12,8),
 THIEF:Vector4(8,30,34,20),RODENT:Vector4(-8,-4,4,12),WATCHMAN:Vector4(6,26,30,14),
 WOLF:Vector4(10,20,16,14),BAT:Vector4.ZERO}

# Amenaza del Lobo mientras te mide: gruñido largo y dentellada seca.
static func growl(seconds:float)->float:
 return Homunculus.pulse(seconds,HABIT[WOLF].w,.12,.46)

static func snap(seconds:float)->float:
 return Homunculus.pulse(seconds,HABIT[WOLF].w,.62,.12)

# El Lobo trota sobre las cuatro patas: cada zarpa pisa a la vez que la pata
# trasera del lado contrario, tira de la losa hacia atrás y vuelve recogida.
# Hombro, antebrazo y uñas de la cercana; la del fondo va en una pieza.
static func paws(gait:float,run:float)->Vector4:
 var near:Vector2=reach(gait-.35)
 var far:Vector2=reach(gait+PI-.35)
 var drive:float=.72+.28*run
 return Vector4(-6.+36.*near.x+12.*near.y,8.+20.*near.x+52.*near.y,4.+36.*near.x+8.*near.y,9.+30.*far.x+44.*far.y)*drive

# Avance de la zarpa y altura al recogerla. Sólo se levanta cuando va hacia delante.
static func reach(phase:float)->Vector2:
 var lift:float=maxf(0.,-sin(phase))
 return Vector2(cos(phase),lift*lift)

static func still(weight:float)->float:
 return 1.-.75*weight

# Brazos en reposo y en marcha. El balanceo del paso ya lo pone el
# esqueleto; aquí van la guardia y lo que cada uno hace cuando espera.
static func poise(id:int,alert:float,vital:Vector4,seconds:float,weight:float,run:float,retreat:float)->Vector4:
 if id==BAT: return Vector4.ZERO
 var pose:Vector4=GUARD[id]*alert+(CHASE[id]*run+RETREAT[id]*retreat)*weight
 var every:float=HABIT[id].w
 var calm:float=still(weight)
 match id:
  THIEF:
   # Hace girar la daga entre los dedos y se frota la mano libre.
   var flip:float=Homunculus.pulse(seconds,every,.18,.27)
   pose+=(Vector4(1,4,14,0)*flip+Vector4(0,0,0,14)*Homunculus.pulse(seconds,every*1.3,.55,.2))*calm
  RODENT:
   # Ráfagas de olfato y escucha independiente de las orejas.
   pose+=Vector4(5,3,7,0)*Homunculus.pulse(seconds,every*1.4,.4,.22)*calm
   pose.w+=11.*Homunculus.pulse(seconds,every,.05,.16)*calm
  SENTINEL:
   # Se cuadra: la hoja vuelve a la vertical y baja a la línea.
   pose+=Vector4(1,15,26,-9)*Homunculus.pulse(seconds,every*1.2,.3,.2)*alert*calm
  WOLF:
   # Escarba la losa con una zarpa y luego con la otra. Al gruñir se le
   # crispan las uñas y en la dentellada las abre las dos.
   pose+=Vector4(-13,6,-20,0)*Homunculus.pulse(seconds,every*.8,.08,.2)*calm
   pose.w+=22.*Homunculus.pulse(seconds,every*.8,.5,.18)*calm
   pose+=Vector4(0,2.+.8*sin(29.*seconds),8.+2.*sin(29.*seconds-.8),6.)*growl(seconds)*alert*calm
   pose+=Vector4(8,15,19,17)*snap(seconds)*alert*calm
 pose+=Vector4(.6*vital.x,1.1*vital.y,2.*vital.y,3.*vital.y)*calm*HABIT[id].x/.03
 return pose

static func carriage(id:int,alert:float,vital:Vector4,seconds:float,gait:float,weight:float,run:float,retreat:float)->Vector4:
 var habit:Vector4=HABIT[id]
 var calm:float=still(weight)
 var shift:float=sin(habit.z*seconds)
 var pose:Vector4=CROUCH[id]*alert
 pose+=Vector4(-habit.x*vital.x+habit.y*shift,habit.y*shift,-.24*habit.x*vital.x,.9*habit.x*vital.y-habit.y*shift)*calm
 var every:float=habit.w
 match id:
  THIEF:
   # Mira de reojo por encima del hombro, encogido.
   var glance:float=Homunculus.pulse(seconds,every*1.2,.62,.2)
   pose+=Vector4(.03,.0,.012,.12)*glance*calm
  RODENT:
   # Husmea: el hocico baja y tiembla en ráfagas cortas.
   var sniff:float=Homunculus.pulse(seconds,every,.2,.3)
   pose+=Vector4(.045,.0,.016,.05+.035*sin(19.*seconds))*sniff*calm
  SENTINEL:
   pose.w-=.05*Homunculus.pulse(seconds,every,.26,.24)*calm
  WATCHMAN:
   # Se le vence el cráneo y lo recoloca de golpe. No respira: cruje.
   var nod:float=smoothstep(.5,.72,fposmod(seconds/every,1.))*(1.-smoothstep(.74,.77,fposmod(seconds/every,1.)))
   pose+=Vector4(.02,.0,.006,.13)*nod*calm
  WOLF:
   # Gruñe pegado al suelo, con el lomo temblando, y de pronto tira una
   # dentellada al aire. Tranquilo, sólo sigue un rastro.
   var scent:float=Homunculus.pulse(seconds,every,.25,.32)*(1.-alert)
   pose+=Vector4(.05,.01,.02,.09+.02*sin(13.*seconds))*scent*calm
   pose+=Vector4(.055,-.018,.026,-.03+.010*sin(29.*seconds))*growl(seconds)*alert*calm
   pose+=Vector4(.10,.055,.012,-.16)*snap(seconds)*alert*calm
  BAT:
   # Sacude el lomo y estira el cuello hacia el ruido.
   var ruffle:float=Homunculus.pulse(seconds,every,.4,.2)
   pose+=Vector4(-.05,.0,-.006,.10)*ruffle*calm
 # El cuerpo cae al pisar y se eleva al pasar sobre el pie. El cuello
 # compensa y la mirada avanza siempre a la misma altura.
 var step:Vector4=STEP[id]
 # Al correr, el Ratero se hunde a mitad del apoyo y flota entre pisadas.
 var fall:float=cos(2.*gait-(lerpf(.75,2.3,run) if id==THIEF else .75))
 var twist:float=sin(gait-.35)
 pose+=Vector4(step.x+step.y*fall+step.z*twist,.010*sin(2.*gait-.2)*signf(step.y),step.w*(.6+.4*fall),-.75*step.x-.85*(step.y*fall+step.z*twist))*weight
 var rush:float=SPRINT[id]
 pose+=Vector4(rush+.06*rush*fall*signf(step.y),.018,.022,-.85*rush)*run*weight
 return pose+Vector4(-.11,-.018,.008,.08)*retreat*weight
