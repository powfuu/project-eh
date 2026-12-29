extends RefCounted

# Concepto de cada rival. Una sola fila une su forma de pensar y su forma de
# moverse, para que el cuerpo cuente lo mismo que decide la mente. El dibujo,
# el repertorio y los daños no dependen de esta tabla.
const Tactics=preload("res://scripts/rival_tactics.gd")
const Move=Tactics.Move

# Manera de medir la distancia entre dos series.
# SWAY se mece en el borde, PRESS nunca cede terreno, DART entra y sale,
# STILL espera inmóvil, DRIFT flota lejos y BEAT camina a compás.
enum Stalk { SWAY, PRESS, DART, STILL, DRIFT, BEAT }
# Cambio de carácter a media vida. STEADY no se altera, FRENZY apenas
# descansa, WARY se aleja y DOOM remata sus series con el golpe más pesado.
enum Blood { STEADY, FRENZY, WARY, DOOM }

# En cada fila:
# 1. Pausa mínima, pausa máxima, distancia de acecho y ganas de enlazar.
# 2. Acecho y sangre.
# 3. Interés por castigar una cura, un tajo al aire, un salto y la cercanía.
# 4. Series propias. Cada golpe conduce al siguiente de su lista.
# 5. Guardia: inclinación (radianes), agachado, arma alzada y cuello.
# 6. Manías: vaivén, su ritmo, cabeceo y tirón del brazo.
# 7. Golpe: recogida, descarga, hundimiento y temblor de la carga.
const TABLE:={
 # Ratero: entra, pincha dos veces y se va antes de que lo miren.
 0:[Vector4(.30,.62,2.45,.58),Stalk.DART,Blood.WARY,Vector4(1.,1.1,.6,.7),
  [[Move.CUT,Move.THRUST],[Move.LOW,Move.CUT],[Move.POUNCE,Move.LOW]],
  Vector4(.055,.022,.12,-.04),Vector4(.012,1.7,.06,.030),Vector4(.05,.07,.02,.004)],
 # Roedor: husmea agachado y muerde los tobillos.
 1:[Vector4(.34,.74,1.66,.50),Stalk.DART,Blood.FRENZY,Vector4(.9,.9,.4,1.),
  [[Move.LOW,Move.CUT,Move.SWEEP],[Move.SWEEP,Move.LOW]],
  Vector4(.045,.030,.05,-.03),Vector4(.008,2.1,.05,.012),Vector4(.04,.05,.03,.003)],
 # El centinela rompe la guardia tras obligar a bajar la hoja.
 Tactics.SENTINEL:[Vector4(.19,.38,2.32,.78),Stalk.PRESS,Blood.DOOM,Vector4(1.15,1.,1.1,.9),
  [[Move.THRUST,Move.CUT],[Move.LOW,Move.RISE],[Move.FEINT,Move.CRUSH],[Move.RUSH,Move.SWEEP],[Move.SWEEP,Move.LOW],[Move.RISE,Move.CRUSH]],
  Vector4(-.018,.006,.15,.012),Vector4(.005,.73,.02,.006),Vector4(.04,.08,.02,.002)],
 # Vigía sin carne: la guardia de siempre, dos pasos y estocada.
 2:[Vector4(.59,.91,1.82,.18),Stalk.BEAT,Blood.STEADY,Vector4(.8,1.,.9,.8),
  [[Move.THRUST,Move.CUT],[Move.CUT,Move.THRUST],[Move.LOW,Move.RISE]],
  Vector4(-.020,.006,.20,.02),Vector4(.006,.9,.03,.008),Vector4(.05,.08,.01,.002)],
 Tactics.ELDER_WOLF:[Vector4(.17,.37,2.85,.78),Stalk.PRESS,Blood.FRENZY,Vector4(1.2,1.1,.85,1.),
  [[Move.POUNCE,Move.LOW,Move.RISE],[Move.CUT,Move.RISE],[Move.RUSH,Move.CUT],[Move.SIGIL,Move.RISE]],
  Vector4(-.018,.006,.15,.012),Vector4(.005,.73,.02,.006),Vector4(.04,.08,.02,.002)],
 # Lobo: rodea, prueba con las patas y se lanza al cuello.
 4:[Vector4(.24,.60,2.75,.70),Stalk.DART,Blood.FRENZY,Vector4(1.,1.1,.7,.9),
  [[Move.LOW,Move.CUT,Move.POUNCE],[Move.POUNCE,Move.CUT],[Move.RUSH,Move.LOW]],
  Vector4(.026,.018,.0,-.04),Vector4(.006,1.4,.05,.010),Vector4(.0,-.02,.0,.002)],
 # Murciélago: revolotea sin orden y pica al ver un descuido.
 5:[Vector4(.26,.72,2.90,.52),Stalk.DART,Blood.WARY,Vector4(1.1,1.,1.,.8),
  [[Move.DIVE,Move.CUT],[Move.CUT,Move.LOW,Move.RISE],[Move.POUNCE,Move.CUT]],
  Vector4(.020,.0,.0,-.02),Vector4(.016,2.3,.06,.0),Vector4(.04,.05,.0,.0)],
 # Viuda: reza lejos y sólo barre si profanan su luto.
 6:[Vector4(.40,.86,3.70,.22),Stalk.DRIFT,Blood.WARY,Vector4(1.1,.8,.5,1.1),
  [[Move.SWEEP,Move.REAP],[Move.LOW,Move.REAP]],
  Vector4(.030,.004,.10,.05),Vector4(.014,.55,.07,.012),Vector4(.05,.04,.0,.002)],
 # Hiladora: siega en vaivén, como quien devana un hilo.
 7:[Vector4(.38,.78,2.70,.56),Stalk.SWAY,Blood.STEADY,Vector4(.9,1.1,.8,1.),
  [[Move.LOW,Move.SWEEP,Move.REAP],[Move.REAP,Move.LOW],[Move.THRUST,Move.REAP]],
  Vector4(.025,.006,.08,.02),Vector4(.015,.80,.04,.012),Vector4(.05,.05,.01,.002)],
 # Oráculo: escucha las voces, cabecea y las suelta todas juntas.
 8:[Vector4(.42,.94,3.50,.18),Stalk.STILL,Blood.DOOM,Vector4(1.,.7,.4,1.),
  [[Move.SWEEP,Move.REAP],[Move.REAP,Move.SWEEP]],
  Vector4(.015,.012,.0,.03),Vector4(.005,.62,.06,.0),Vector4(.04,.04,.03,.0)],
 # Verdugo: avanza despacio, alza el hacha y no perdona al que se cura.
 9:[Vector4(.56,1.05,2.05,.28),Stalk.PRESS,Blood.DOOM,Vector4(1.2,.8,.6,.7),
  [[Move.SWEEP,Move.REAP],[Move.REAP,Move.SLAM],[Move.LOW,Move.SLAM],[Move.RUSH,Move.SWEEP]],
  Vector4(-.015,.010,.06,-.03),Vector4(.010,.50,.03,.008),Vector4(.04,.045,.02,.003)],
 # Toro: patea el suelo, agacha la testa y embiste.
 10:[Vector4(.46,.90,3.30,.36),Stalk.SWAY,Blood.FRENZY,Vector4(1.1,1.,.5,.6),
  [[Move.RUSH,Move.SWEEP],[Move.SWEEP,Move.SLAM],[Move.POUNCE,Move.RISE]],
  Vector4(.065,.020,.06,-.05),Vector4(.012,1.1,.08,.018),Vector4(.05,.05,.02,.004)],
 # Carnicero: arrastra el peso y engancha a quien se aleja.
 11:[Vector4(.52,1.0,2.25,.42),Stalk.PRESS,Blood.FRENZY,Vector4(1.,.7,.5,1.1),
  [[Move.SWEEP,Move.LOW,Move.REAP],[Move.RUSH,Move.REAP],[Move.THRUST,Move.SLAM]],
  Vector4(.045,.016,.04,-.02),Vector4(.016,.66,.03,.016),Vector4(.06,.08,.03,.004)],
 # Devorador: tiembla de hambre y salta sobre el aliento caliente.
 12:[Vector4(.28,.66,2.70,.60),Stalk.DART,Blood.FRENZY,Vector4(1.2,1.,.8,1.),
  [[Move.POUNCE,Move.SWEEP,Move.RISE],[Move.RUSH,Move.SWEEP],[Move.DIVE,Move.RISE]],
  Vector4(.070,.026,.10,-.06),Vector4(.010,1.9,.05,.026),Vector4(.06,.08,.03,.006)],
 # Coloso de sal: una mole que apenas se mueve, y todo tiembla.
 13:[Vector4(.62,1.15,2.15,.22),Stalk.PRESS,Blood.DOOM,Vector4(.7,.6,.5,1.),
  [[Move.REAP,Move.SLAM],[Move.RISE,Move.SLAM]],
  Vector4(.030,.014,.05,-.02),Vector4(.014,.38,.02,.010),Vector4(.05,.07,.06,.003)],
 # Ciervo: quieto entre los árboles hasta que arranca.
 14:[Vector4(.50,.98,3.25,.40),Stalk.STILL,Blood.FRENZY,Vector4(1.1,1.1,.7,.5),
  [[Move.RUSH,Move.REAP],[Move.POUNCE,Move.RISE],[Move.REAP,Move.POUNCE]],
  Vector4(.050,.014,.06,-.03),Vector4(.004,.45,.09,.006),Vector4(.05,.09,.03,.003)],
 # Caballero: esgrima limpia. Espera el error y contesta de punta.
 15:[Vector4(.36,.72,2.45,.60),Stalk.SWAY,Blood.STEADY,Vector4(.7,1.15,1.,.9),
  [[Move.CUT,Move.SWEEP,Move.THRUST],[Move.LOW,Move.RISE],[Move.THRUST,Move.CUT],[Move.REAP,Move.THRUST]],
  Vector4(-.030,.008,.24,.03),Vector4(.005,.75,.02,.006),Vector4(.05,.08,.02,.002)],
 # Cuervo: ladea la cabeza, elige el hierro y cae en picado.
 16:[Vector4(.28,.66,2.90,.54),Stalk.DART,Blood.WARY,Vector4(1.,1.1,1.,.6),
  [[Move.DIVE,Move.CUT,Move.THRUST],[Move.POUNCE,Move.SWEEP],[Move.CUT,Move.THRUST]],
  Vector4(.030,.010,.08,-.02),Vector4(.006,1.2,.10,.010),Vector4(.04,.07,.02,.002)],
 # Custodio hueco: una armadura vacía que repite su ronda.
 17:[Vector4(.58,.98,2.10,.32),Stalk.BEAT,Blood.DOOM,Vector4(.7,.6,.8,1.1),
  [[Move.REAP,Move.THRUST],[Move.THRUST,Move.SLAM],[Move.RUSH,Move.REAP]],
  Vector4(-.010,.010,.10,.0),Vector4(.010,.48,.02,.004),Vector4(.05,.07,.04,.0)],
 # Serafín caído: alza los hombros sin alas y se arroja igual.
 18:[Vector4(.30,.68,2.80,.52),Stalk.DART,Blood.FRENZY,Vector4(1.,1.,1.1,.8),
  [[Move.DIVE,Move.SWEEP,Move.REAP],[Move.POUNCE,Move.RISE],[Move.REAP,Move.RISE]],
  Vector4(.035,.010,.08,-.05),Vector4(.010,.92,.05,.030),Vector4(.06,.08,.02,.004)],
 # Ángel del sudario: ciego. Escucha, gira el rostro y ensarta.
 19:[Vector4(.40,.80,2.85,.50),Stalk.DRIFT,Blood.STEADY,Vector4(1.,1.1,1.1,.6),
  [[Move.THRUST,Move.REAP],[Move.DIVE,Move.THRUST],[Move.LOW,Move.RISE]],
  Vector4(-.012,.0,.08,.04),Vector4(.008,.60,.09,.006),Vector4(.04,.06,.0,.0)],
 # Pontífice: liturgia lenta, y una muda violenta a media vida.
 20:[Vector4(.44,.88,3.75,.24),Stalk.DRIFT,Blood.FRENZY,Vector4(1.,.7,.6,1.1),
  [[Move.THRUST,Move.SWEEP],[Move.SWEEP,Move.REAP],[Move.DIVE,Move.REAP]],
  Vector4(-.015,.004,.10,.05),Vector4(.010,.42,.04,.008),Vector4(.05,.05,.01,.0)],
 # Rey de las cenizas: no retrocede ante nadie.
 21:[Vector4(.46,.80,2.45,.52),Stalk.PRESS,Blood.DOOM,Vector4(1.1,1.,1.,.8),
  [[Move.SWEEP,Move.REAP,Move.THRUST],[Move.THRUST,Move.RISE],[Move.RUSH,Move.SWEEP]],
  Vector4(-.045,.004,.12,.05),Vector4(.006,.46,.03,.006),Vector4(.06,.09,.03,.002)],
 # Draco de la caldera: acumula calor y lo suelta de golpe.
 22:[Vector4(.48,.98,2.85,.44),Stalk.STILL,Blood.FRENZY,Vector4(1.1,.9,.7,1.1),
  [[Move.SWEEP,Move.SLAM],[Move.POUNCE,Move.SWEEP],[Move.RUSH,Move.REAP]],
  Vector4(.040,.018,.05,-.04),Vector4(.016,.70,.06,.016),Vector4(.06,.09,.04,.005)],
 # Soberano: calma absoluta, una estocada y la siguiente ya está en camino.
 23:[Vector4(.32,.62,2.75,.66),Stalk.DRIFT,Blood.DOOM,Vector4(1.1,1.15,1.1,.9),
  [[Move.THRUST,Move.CUT,Move.REAP],[Move.RUSH,Move.LOW,Move.RISE],[Move.DIVE,Move.REAP]],
  Vector4(-.030,.0,.08,.04),Vector4(.008,.40,.03,.004),Vector4(.05,.07,.0,.0)],
 # Soldado del umbral: instrucción básica. Tajo, tajo bajo y paso atrás.
 24:[Vector4(.48,.86,2.35,.44),Stalk.BEAT,Blood.WARY,Vector4(.7,.9,.7,.8),
  [[Move.CUT,Move.LOW],[Move.LOW,Move.THRUST],[Move.THRUST,Move.CUT]],
  Vector4(-.012,.012,.22,.01),Vector4(.006,1.,.04,.010),Vector4(.05,.07,.02,.003)],
 # Porteador cargado de campanas. Empuja con el hombro antes del mazazo.
 25:[Vector4(.56,1.08,2.10,.34),Stalk.SWAY,Blood.DOOM,Vector4(.7,.6,.3,1.),
  [[Move.SWEEP,Move.SLAM],[Move.LOW,Move.SWEEP],[Move.THRUST,Move.SLAM]],
  Vector4(.070,.020,.0,-.04),Vector4(.024,.70,.05,.012),Vector4(.06,.08,.05,.005)],
 # Lancero: mantiene la punta entre los dos y cuenta sus pasos.
 26:[Vector4(.42,.74,2.80,.48),Stalk.BEAT,Blood.STEADY,Vector4(.9,1.1,.5,1.1),
  [[Move.THRUST,Move.LOW],[Move.CUT,Move.THRUST],[Move.LOW,Move.THRUST]],
  Vector4(.015,.016,.14,-.01),Vector4(.005,1.05,.03,.012),Vector4(.05,.08,.02,.003)],
 # Salteador: se encoge, enseña los dientes y salta a la garganta.
 27:[Vector4(.26,.58,2.60,.66),Stalk.DART,Blood.FRENZY,Vector4(1.1,1.1,.8,1.),
  [[Move.LOW,Move.CUT,Move.RISE],[Move.POUNCE,Move.CUT],[Move.CUT,Move.LOW]],
  Vector4(.075,.032,.10,-.06),Vector4(.010,2.0,.04,.034),Vector4(.06,.08,.03,.005)],
 # Carcelero: cierra la salida y golpea a quien la busca.
 28:[Vector4(.52,.96,1.95,.32),Stalk.PRESS,Blood.STEADY,Vector4(1.,.7,.6,1.1),
  [[Move.SWEEP,Move.LOW,Move.SLAM],[Move.RUSH,Move.SWEEP],[Move.RISE,Move.SLAM]],
  Vector4(.010,.012,.16,-.01),Vector4(.012,.55,.02,.014),Vector4(.05,.08,.04,.003)],
 # Acólito: atiza su brasa a distancia y aparta con el cetro.
 29:[Vector4(.38,.80,3.60,.26),Stalk.SWAY,Blood.WARY,Vector4(1.2,.8,.4,1.),
  [[Move.SWEEP,Move.LOW],[Move.LOW,Move.REAP],[Move.RISE,Move.SWEEP]],
  Vector4(.040,.010,.12,.02),Vector4(.010,.85,.05,.018),Vector4(.05,.05,.01,.003)],
 # Fosero: cava. Golpe arriba, golpe abajo, sin mirar.
 30:[Vector4(.46,.86,2.20,.50),Stalk.PRESS,Blood.STEADY,Vector4(.5,.6,.4,1.1),
  [[Move.SLAM,Move.RISE],[Move.REAP,Move.CUT,Move.SLAM],[Move.LOW,Move.RISE],[Move.FEINT,Move.CUT]],
  Vector4(.060,.018,.06,.05),Vector4(.012,.95,.07,.020),Vector4(.06,.09,.05,.004)],
 # Necrófago: a medias entre dos patas y cuatro.
 31:[Vector4(.30,.72,2.65,.56),Stalk.DART,Blood.FRENZY,Vector4(1.2,.9,.6,1.),
  [[Move.SWEEP,Move.RISE],[Move.POUNCE,Move.SWEEP],[Move.RUSH,Move.RISE]],
  Vector4(.080,.028,.04,-.07),Vector4(.014,1.5,.06,.026),Vector4(.06,.08,.03,.005)],
 # Ballestero: retrocede, apunta y sólo usa la culata si lo alcanzan.
 32:[Vector4(.36,.76,3.85,.28),Stalk.SWAY,Blood.WARY,Vector4(1.1,.7,.6,1.),
  [[Move.CUT,Move.LOW],[Move.LOW,Move.THRUST],[Move.THRUST,Move.CUT]],
  Vector4(-.010,.014,.10,-.02),Vector4(.004,.80,.03,.006),Vector4(.04,.04,.01,.001)],
 # Decapitador: todo lo que hace acaba en el mismo tajo.
 33:[Vector4(.52,.92,2.10,.38),Stalk.PRESS,Blood.DOOM,Vector4(1.,1.,.7,.7),
  [[Move.LOW,Move.SLAM],[Move.SWEEP,Move.SLAM],[Move.RUSH,Move.SLAM],[Move.RISE,Move.SWEEP]],
  Vector4(.020,.014,.14,-.03),Vector4(.008,.70,.03,.022),Vector4(.07,.09,.04,.004)],
 # Escribano de espinas. Mide con la punta y castiga el paso atrás.
 34:[Vector4(.33,.72,2.36,.52),Stalk.BEAT,Blood.WARY,Vector4(.9,1.1,1.,.8),
  [[Move.THRUST,Move.CUT],[Move.FEINT,Move.THRUST],[Move.CUT,Move.REAP]],
  Vector4(-.020,.008,.14,.03),Vector4(.012,1.1,.04,.016),Vector4(.04,.07,.01,.002)],
 # Vicario: ceremonia pausada. Guarda el rito más largo para el final.
 35:[Vector4(.42,.84,3.55,.24),Stalk.BEAT,Blood.DOOM,Vector4(1.,.8,.8,1.),
  [[Move.REAP,Move.THRUST],[Move.THRUST,Move.RISE],[Move.RISE,Move.REAP]],
  Vector4(-.025,.0,.14,.04),Vector4(.008,.50,.04,.010),Vector4(.05,.05,.01,.001)],
 # Horno: respira brasas y descarga puñetazos de fragua.
 36:[Vector4(.60,1.10,2.05,.28),Stalk.PRESS,Blood.FRENZY,Vector4(.7,.6,.5,1.1),
  [[Move.SWEEP,Move.RISE],[Move.RISE,Move.SLAM],[Move.RUSH,Move.SWEEP]],
  Vector4(.025,.014,.08,-.02),Vector4(.018,.62,.02,.012),Vector4(.06,.08,.06,.005)],
 # Corsario: se balancea como en cubierta y lanza el ancla con el cuerpo.
 37:[Vector4(.40,.82,2.95,.48),Stalk.SWAY,Blood.STEADY,Vector4(1.1,1.,.6,.8),
  [[Move.RUSH,Move.REAP],[Move.SWEEP,Move.LOW],[Move.LOW,Move.REAP],[Move.REAP,Move.SLAM]],
  Vector4(.030,.012,.08,-.01),Vector4(.028,.88,.03,.014),Vector4(.07,.09,.03,.003)],
 # Buzo: el mar lo frena todo. Lento, hondo y sin pausa.
 38:[Vector4(.60,1.05,2.00,.36),Stalk.PRESS,Blood.STEADY,Vector4(.6,.5,.4,1.),
  [[Move.SWEEP,Move.THRUST],[Move.THRUST,Move.SLAM],[Move.RUSH,Move.SWEEP]],
  Vector4(.035,.014,.04,-.01),Vector4(.022,.36,.05,.008),Vector4(.05,.07,.04,.0)],
 # Novia: va y viene con la marea.
 39:[Vector4(.38,.82,3.65,.26),Stalk.DRIFT,Blood.WARY,Vector4(1.2,.8,.7,1.),
  [[Move.SWEEP,Move.REAP],[Move.REAP,Move.RISE],[Move.RISE,Move.SWEEP]],
  Vector4(-.015,.002,.10,.06),Vector4(.022,.52,.06,.010),Vector4(.05,.05,.0,.001)],
 # Señuelo abisal: sólo se mueve la luz. Después, la boca.
 40:[Vector4(.62,1.20,2.95,.54),Stalk.STILL,Blood.FRENZY,Vector4(1.2,1.1,.8,1.),
  [[Move.POUNCE,Move.LOW,Move.RISE],[Move.LOW,Move.THRUST],[Move.DIVE,Move.LOW]],
  Vector4(.060,.026,.0,-.05),Vector4(.002,.35,.02,.004),Vector4(.05,.10,.03,.006)],
 # Prior del musgo: apoyado en la lanza, deja que el otro se canse.
 41:[Vector4(.50,.94,2.75,.42),Stalk.STILL,Blood.STEADY,Vector4(.8,1.15,.8,1.),
  [[Move.THRUST,Move.REAP],[Move.REAP,Move.RISE],[Move.RUSH,Move.THRUST]],
  Vector4(.035,.008,.08,.03),Vector4(.008,.42,.06,.006),Vector4(.04,.06,.02,.001)],
 # Jabalí: cobra de frente. Si falla, vuelve a cargar.
 42:[Vector4(.40,.80,3.25,.46),Stalk.SWAY,Blood.FRENZY,Vector4(1.,1.,.4,.8),
  [[Move.RUSH,Move.RISE],[Move.SWEEP,Move.SLAM],[Move.LOW,Move.RISE],[Move.POUNCE,Move.SWEEP]],
  Vector4(.070,.020,.08,-.06),Vector4(.012,1.3,.07,.022),Vector4(.06,.09,.04,.005)],
 # Avispa: vibra, pica y ya está fuera.
 43:[Vector4(.22,.50,2.75,.72),Stalk.DART,Blood.FRENZY,Vector4(1.,1.15,1.1,.9),
  [[Move.THRUST,Move.RISE],[Move.DIVE,Move.THRUST],[Move.RUSH,Move.THRUST],[Move.REAP,Move.THRUST]],
  Vector4(.010,.008,.18,-.01),Vector4(.006,2.6,.03,.010),Vector4(.04,.08,.01,.006)],
 # Tocón: raíces quietas que aprietan al que se acerca.
 44:[Vector4(.66,1.20,1.95,.30),Stalk.STILL,Blood.DOOM,Vector4(.5,.5,.4,1.15),
  [[Move.SWEEP,Move.SLAM],[Move.RISE,Move.SLAM],[Move.RUSH,Move.SWEEP]],
  Vector4(.020,.012,.04,.01),Vector4(.010,.30,.03,.006),Vector4(.05,.07,.06,.003)],
 # Zorra: engaña primero y corta cuando ya has reaccionado.
 45:[Vector4(.28,.64,2.65,.66),Stalk.DART,Blood.WARY,Vector4(1.,1.1,.9,.9),
  [[Move.CUT,Move.FEINT,Move.THRUST],[Move.LOW,Move.CUT],[Move.POUNCE,Move.FEINT],[Move.REAP,Move.CUT]],
  Vector4(-.015,.012,.16,.05),Vector4(.012,1.1,.09,.020),Vector4(.05,.08,.02,.002)],
 # Grulla: sobre un pie, inmóvil, y un solo tajo de hoz.
 46:[Vector4(.42,.82,2.80,.46),Stalk.STILL,Blood.STEADY,Vector4(.9,1.15,1.1,.8),
  [[Move.REAP,Move.THRUST],[Move.DIVE,Move.REAP],[Move.SWEEP,Move.RISE]],
  Vector4(-.030,.0,.14,.05),Vector4(.005,.48,.10,.006),Vector4(.05,.07,.01,.001)],
 # Relojero: siempre la misma pausa. Aprende su compás y lo tendrás.
 47:[Vector4(.60,.60,2.40,.44),Stalk.BEAT,Blood.DOOM,Vector4(.6,.7,.7,.8),
  [[Move.REAP,Move.SLAM],[Move.RISE,Move.REAP],[Move.RUSH,Move.REAP]],
  Vector4(-.005,.008,.14,.0),Vector4(.014,1.05,.08,.024),Vector4(.05,.08,.03,.0)],
 # Bastión: escudo de carne ante una brecha. Avanza, nunca cede.
 48:[Vector4(.40,.74,2.45,.54),Stalk.PRESS,Blood.STEADY,Vector4(.9,.9,.9,1.),
  [[Move.RUSH,Move.SWEEP],[Move.SWEEP,Move.THRUST,Move.REAP],[Move.REAP,Move.SLAM]],
  Vector4(.020,.014,.24,-.02),Vector4(.006,.60,.02,.010),Vector4(.06,.10,.03,.002)],
 # Iria: fría y exacta. Cada paso termina en punta.
 49:[Vector4(.34,.68,2.95,.56),Stalk.DRIFT,Blood.DOOM,Vector4(1.1,1.1,1.1,.9),
  [[Move.THRUST,Move.SWEEP,Move.RISE],[Move.DIVE,Move.THRUST],[Move.SWEEP,Move.THRUST]],
  Vector4(-.040,.0,.14,.05),Vector4(.006,.55,.04,.008),Vector4(.05,.08,.01,.001)],
 # Alcaide: la llama tira de él de un lado a otro de la celda.
 50:[Vector4(.52,.94,2.15,.40),Stalk.BEAT,Blood.FRENZY,Vector4(1.,.7,.7,1.1),
  [[Move.REAP,Move.LOW,Move.SLAM],[Move.SWEEP,Move.REAP],[Move.RUSH,Move.SWEEP]],
  Vector4(.030,.014,.12,-.02),Vector4(.020,.78,.05,.016),Vector4(.06,.09,.04,.004)],
 # Sol insepulto: un ídolo. Bendice, quema y no tiene prisa.
 51:[Vector4(.44,.78,3.60,.32),Stalk.STILL,Blood.DOOM,Vector4(1.1,.9,.9,1.),
  [[Move.SWEEP,Move.REAP],[Move.THRUST,Move.SWEEP],[Move.REAP,Move.RISE]],
  Vector4(-.045,.0,.14,.05),Vector4(.006,.34,.02,.008),Vector4(.05,.05,.02,.0)],
 # Ciempiés: cien pasos cortos y una hoja tras otra.
 52:[Vector4(.26,.54,2.55,.74),Stalk.DART,Blood.FRENZY,Vector4(1.,1.15,1.,1.),
  [[Move.THRUST,Move.CUT,Move.SWEEP,Move.RISE],[Move.LOW,Move.THRUST],[Move.RUSH,Move.CUT],[Move.DIVE,Move.SWEEP]],
  Vector4(.040,.018,.18,-.04),Vector4(.018,1.6,.03,.014),Vector4(.05,.09,.03,.003)],
 # Draco del faro: vigila despacio, como gira un haz de luz.
 53:[Vector4(.42,.76,2.85,.52),Stalk.SWAY,Blood.DOOM,Vector4(1.1,1.,1.,1.),
  [[Move.SWEEP,Move.THRUST],[Move.THRUST,Move.RISE],[Move.DIVE,Move.SWEEP],[Move.RUSH,Move.SWEEP]],
  Vector4(-.020,.010,.12,-.02),Vector4(.016,.44,.10,.010),Vector4(.06,.09,.04,.003)]}

var temper:Vector4
var stalk:Stalk
var blood:Blood
var eager:Vector4
# Golpe que sigue a cada uno en la primera serie que lo contiene.
var next:Dictionary[int,int]={}
var stance:Vector4
var manner:Vector4
var blow:Vector4
# Periodo de las manías y peso de la pisada. Salen de lo que ya define
# a la criatura para que dos vecinos nunca se muevan a la vez.
var period:float
var mass:float

static var shared:Dictionary[int,RefCounted]={}

static func of(id:int)->RefCounted:
 if not shared.has(id): shared[id]=new(id)
 return shared[id]

func _init(id:int)->void:
 var row:Array=TABLE[id]
 temper=row[0]
 stalk=row[1]
 blood=row[2]
 eager=row[3]
 for series:Array in row[4]:
  for i:int in range(series.size()-1):
   if not next.has(series[i]): next[series[i]]=series[i+1]
 stance=row[5]
 manner=row[6]
 blow=row[7]
 period=5.3+fposmod(id*.618,1.)*3.4
 mass=clampf(inverse_lerp(.4,1.05,Tactics.TEMPO[id].y),0.,1.)

static func pulse(seconds:float,every:float,start:float,length:float)->float:
 return sin(PI*smoothstep(start,start+length,fposmod(seconds/every,1.)))

# Sentido del cuerpo en cada golpe. El gancho se estira hacia atrás y los
# conjuros empujan con la mano, no con la espalda.
static func thrust_of(move:int)->float:
 if move==Move.RISE: return -.55
 return .35 if Tactics.ranged(move) or move==Move.FROST else 1.

# Columna, agachado, brazo y pelvis en guardia. El peso viaja entre los
# pies, cada tanto ajusta el arma y la pisada se nota según su masa.
func guard(alert:float,vital:Vector4,seconds:float,gait:float,weight:float,chase:float)->Vector4:
 var still:float=1.-.75*weight
 var shift:float=sin(manner.y*seconds)
 var tug:float=pulse(seconds,period*1.31,.44,.13)
 var pose:=Vector4(stance.x+manner.x*shift,stance.y,0.,.8*manner.x*shift)*alert*still
 pose.z-=manner.w*tug*still
 pose.x-=.010*vital.x*still
 var fall:float=cos(2.*gait-.75)
 pose+=Vector4(.010+.012*fall,.006*fall,-.012*fall,.004*sin(2.*gait-.2))*weight*(.35+mass)
 return pose+Vector4(.055,.010,-.03,.008)*chase*weight

# El cuello compensa la espalda. De vez en cuando ladea la cabeza.
func gaze(alert:float,spine:float,seconds:float,weight:float)->float:
 var tilt:float=pulse(seconds,period,.22,.18)-.6*pulse(seconds,period,.55,.22)
 return stance.w*alert*(1.-.5*weight)-.55*spine+manner.z*tilt*(1.-.75*weight)

# El cuerpo entero acompaña al arma: se recoge, retiene y descarga.
func strike(move:int,frame:float,seconds:float)->Vector4:
 var coil:float=smoothstep(0.,11.,frame)*(1.-smoothstep(13.,22.,frame))
 var drive:float=smoothstep(14.,26.,frame)*(1.-smoothstep(29.,46.,frame))
 var held:float=smoothstep(7.,11.,frame)*(1.-smoothstep(12.,16.,frame))
 var way:float=thrust_of(move)
 var pose:=Vector4((blow.y*drive-blow.x*coil)*way,blow.z*(drive*maxf(way,0.)+.4*coil),0.,.15*(blow.y*drive-blow.x*coil))
 pose.x+=blow.w*held*sin(43.*seconds)
 return pose

# Al acabar la serie suelta el aire y los hombros caen.
func sigh(t:float)->Vector4:
 return Vector4(.030,.012,.020,-.006)*(.6+.6*mass)*sin(PI*smoothstep(0.,1.,t))
