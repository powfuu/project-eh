extends RefCounted

# Reacción de los materiales del mundo a cada clima. Las normas están en NORMAS_MUNDO.md.
enum Body { LEAF, BRANCH, CLOTH, METAL }

# Amplitud respecto a la calma: hoja, rama, tela y metal. Mismo orden que atmosphere.gd.
# La nieve pesa, el hielo agarrota y nada llega a quedarse quieto.
const GIVE: Array[Vector4] = [
 Vector4(1.0, 1.0, 1.0, 1.0),
 Vector4(1.35, 1.25, 0.9, 1.15),
 Vector4(2.0, 1.75, 1.8, 1.6),
 Vector4(4.0, 3.6, 3.4, 2.7),
 Vector4(0.5, 0.6, 0.6, 0.8),
 Vector4(1.25, 1.15, 1.2, 1.1),
 Vector4(0.25, 0.38, 0.32, 0.5),
 Vector4(0.8, 0.75, 0.85, 0.85),
]

# Valle de las Campanas. Exposición de las partículas y respuesta del paisaje.
# Mismo orden que los climas de Atmosphere. El viento de las hojas se conserva.
const VALLEY_EXPOSURE: Array[Vector2] = [
 Vector2.ONE, Vector2(.66,.73), Vector2.ONE, Vector2(.78,.78),
 Vector2(.67,.74), Vector2(.78,.72), Vector2(.70,.58), Vector2(.84,.72)
]

# Presencia de aves y mariposas, y de hojas sueltas en el aire.
const FAUNA: Array[float] = [1.0, 0.12, 0.85, 0.0, 0.2, 0.55, 0.08, 1.0]
const LITTER: Array[float] = [0.6, 0.35, 0.8, 1.0, 0.22, 0.6, 0.12, 0.6]

# Escarcha visible en las piezas dibujadas sin textura, como sogas y banderines.
const RIME: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.46, 0.0, 0.58, 0.0]
const RIME_COLOR: Color = Color("c4d9ea")

# Todo arte del mundo declara aquí cómo reacciona. Lo exige tests/world_weather.gd.
# El juego conserva la capilla original hasta que se importe el conjunto completo.
const ASH_DIR: String = "res://art/mundo/refugio_ceniza/"
const ASH_SURFACES: Dictionary[String, String] = {
 "Capilla.png": "bruma al viento, piedra mojada y escarcha",
}
const MIST_DIR: String = "res://art/mundo/refugio_bruma/"
const MIST_SURFACES: Dictionary[String, String] = {
 "Muro.png": "piedra húmeda, escarcha y hiedra",
 "Losas.png": "reflejos, nieve y huellas",
 "Bosque.png": "niebla y luz filtrada con el viento del bosque",
}
const INK_DIR: String = "res://art/mundo/refugio_tinta/"
const INK_GROVE: String = "Arboleda.png"
const INK_SURFACES: Dictionary[String, String] = {
 "Muro.png": "mampostería, hiedra, lluvia y escarcha",
 "Losas.png": "pavimento con huellas, charcos, nieve y hielo",
 INK_GROVE: "copas lejanas al viento, lluvia y escarcha",
}
const REFUGE_DIR: String = "res://art/mundo/refugio_alba/"
const REFUGE_SURFACES: Dictionary[String, String] = {
 "Lejania.png": "bruma de montaña, luz, precipitación y viento",
 "Claustro.png": "piedra mojada y escarcha, pendones al viento",
 "Arce.png": "ramas, hojas y cordones al viento, agua y nieve",
 "Forja.png": "lona al viento, piedra mojada y llama al abrigo",
 "Enlosado.png": "reflejos, huellas, charcos, nieve y hielo",
 "Cornisa.png": "hierba, piedra mojada y nieve sobre el canto",
 "Atalaya.png": "escalera de madera y metal a la intemperie",
 "Umbral.png": "piedra y glicinas expuestas a lluvia y escarcha",
 "Plano.png": "ilustración del atlas con humo, fuego y campana",
}
const GROVE_PATH: String = "res://art/mundo/ValleArboleda.png"
const SIGN_PATH: String = "res://art/mundo/ValleIndicador.png"
const TORII_PATH: String = "res://art/mundo/ValleTorii.png"
const VALLEY_PATH: String = "res://art/mundo/ValleContinuo.png"
const PONIENTE_PATH: String = "res://art/mundo/Poniente.png"
const PONIENTE_FLOR_PATH: String = "res://art/mundo/PonienteFlor.png"
const JAMB_PATH: String = "res://art/mundo/refugio_ceniza/Jamba.png"
const MINE_EDGE_PATH: String = "res://art/mundo/ValleUmbral.png"
static var SURFACES: Dictionary[String, String] = {
 "res://art/mundo/refugio_ceniza/Capilla.png": ASH_SURFACES["Capilla.png"],
 "res://art/mundo/tinta/Muro.png": "piedra que se moja, nieva y hiela; hiedra viva",
 "res://art/mundo/tinta/Bosque.png": "ramas con viento, agua y escarcha",
 "res://art/mundo/tinta/Campana.png": "metal que oscila y se hiela; paño",
 "res://art/mundo/tinta/Cielo.png": "nubes que corren con el viento y cambian de luz",
 "res://art/mundo/Arboles.png": "copas con viento, agua y nieve",
 "res://art/mundo/ArboledaPonienteValle.png": "ramas articuladas al viento, lluvia, nieve y escarcha",
 "res://art/mundo/CarroRotoPoniente.png": "madera expuesta a lluvia, nieve y escarcha",
 "res://art/mundo/refugio_ceniza/PortadaRota.png": "piedra del umbral expuesta a lluvia, nieve y escarcha",
 "res://art/mundo/ValleSantuario.png": "cerezos al viento, pórticos y faroles con lluvia, nieve y hielo",
 "res://art/mundo/Calzadas.png": "camino con charcos, nieve, hielo y polvo",
 "res://art/mundo/ValleCalzada.png": "camino con charcos, nieve, hielo y polvo",
 "res://art/mundo/ValleAcueducto.png": "horizonte con vegetación viva y nieve",
 "res://art/mundo/ValleFlor2K.png": "racimos al viento y floración lejana con lluvia, nieve y escarcha",
 "res://art/mundo/VallePrado.png": "horizonte con vegetación viva y nieve",
 "res://art/mundo/VallePuente.png": "horizonte con vegetación viva y nieve",
 "res://art/mundo/AngelesCaidos.png": "piedra que se moja, nieva y hiela",
 "res://art/mundo/EstatuasDerrumbadas.png": "escombros de piedra expuestos a lluvia, nieve y escarcha",
 "res://art/mundo/GargolasYRuinas.png": "piedra que se moja, nieva y hiela",
 "res://art/mundo/Vestigios.png": "piedra que se moja, nieva y hiela",
 "res://art/mundo/Hitos.png": "piedra que se moja, nieva y hiela",
 "res://art/mundo/Viajeros.png": "figuras que se mojan y nievan",
 "res://art/mundo/Reliquias.png": "flores y estandartes con viento; piedra y metal",
 "res://art/mundo/Ornamentos.png": "metal colgante que oscila, se moja y se hiela",
}
# Los horizontes comparten reacción: vegetación viva, lluvia, nieve y hielo.
const HORIZONS: String = "res://art/mundo/Horizonte"

static func _static_init() -> void:
 if ResourceLoader.exists(JAMB_PATH):
  SURFACES[JAMB_PATH] = "piedra del umbral expuesta a lluvia, nieve y escarcha"
 if ResourceLoader.exists(TORII_PATH):
  SURFACES[TORII_PATH] = "madera lacada y piedra bajo lluvia, nieve y hielo"
 if ResourceLoader.exists(SIGN_PATH):
  SURFACES[SIGN_PATH] = "madera y bronce con lluvia, nieve y hielo"
 if ResourceLoader.exists(PONIENTE_PATH):
  SURFACES[PONIENTE_PATH] = "luz filtrada, pétalos al viento, lluvia, nieve y escarcha"
 if ResourceLoader.exists(PONIENTE_FLOR_PATH):
  SURFACES[PONIENTE_FLOR_PATH] = SURFACES[PONIENTE_PATH]
 if ResourceLoader.exists(VALLEY_PATH):
  SURFACES[VALLEY_PATH] = SURFACES["res://art/mundo/VallePuente.png"]
 if ResourceLoader.exists(MINE_EDGE_PATH):
  SURFACES[MINE_EDGE_PATH] = "roca y madera con lluvia, nieve y hielo"
 if ResourceLoader.exists(GROVE_PATH):
  SURFACES[GROVE_PATH] = SURFACES["res://art/mundo/ValleSantuario.png"]
 SURFACES.make_read_only()

# Reino de la marea: está bajo el agua.
const SUBMERGED: int = 20
const AIRBORNE: Array[int] = [1, 4, 6]

# La lluvia, la nieve y el hielo llegan al fondo del mar como corriente.
static func reaching(area: int, mode: int) -> int:
 return 2 if area == SUBMERGED and mode in AIRBORNE else mode

static func all_bodies(mode: int, strength: float) -> Vector4:
 return GIVE[0].lerp(GIVE[mode], strength)

static func give(body: Body, mode: int, strength: float) -> float:
 return all_bodies(mode, strength)[body]

static func level(table: Array[float], mode: int, strength: float) -> float:
 return lerpf(table[0], table[mode], strength)

static func rime(color: Color, mode: int, strength: float) -> Color:
 return Color(color.lerp(RIME_COLOR * Color(color.v + 0.35, color.v + 0.35, color.v + 0.35), level(RIME, mode, strength)), color.a)
