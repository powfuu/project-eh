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

# Presencia de aves y mariposas, y de hojas sueltas en el aire.
const FAUNA: Array[float] = [1.0, 0.12, 0.85, 0.0, 0.2, 0.55, 0.08, 1.0]
const LITTER: Array[float] = [0.6, 0.35, 0.8, 1.0, 0.22, 0.6, 0.12, 0.6]

# Escarcha visible en las piezas dibujadas sin textura, como sogas y banderines.
const RIME: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.46, 0.0, 0.58, 0.0]
const RIME_COLOR: Color = Color("c4d9ea")

# Todo arte del mundo declara aquí cómo reacciona. Lo exige tests/world_weather.gd.
const SURFACES: Dictionary[String, String] = {
 "res://art/mundo/tinta/Muro.png": "piedra que se moja, nieva y hiela; hiedra viva",
 "res://art/mundo/tinta/Bosque.png": "ramas con viento, agua y escarcha",
 "res://art/mundo/tinta/Campana.png": "metal que oscila y se hiela; paño",
 "res://art/mundo/tinta/Cielo.png": "nubes que corren con el viento y cambian de luz",
 "res://art/mundo/Arboles.png": "copas con viento, agua y nieve",
 "res://art/mundo/Calzadas.png": "camino con charcos, nieve, hielo y polvo",
 "res://art/mundo/ValleCalzada.png": "camino con charcos, nieve, hielo y polvo",
 "res://art/mundo/ValleAcueducto.png": "horizonte con vegetación viva y nieve",
 "res://art/mundo/VallePrado.png": "horizonte con vegetación viva y nieve",
 "res://art/mundo/VallePuente.png": "horizonte con vegetación viva y nieve",
 "res://art/mundo/AngelesCaidos.png": "piedra que se moja, nieva y hiela",
 "res://art/mundo/GargolasYRuinas.png": "piedra que se moja, nieva y hiela",
 "res://art/mundo/Vestigios.png": "piedra que se moja, nieva y hiela",
 "res://art/mundo/Hitos.png": "piedra que se moja, nieva y hiela",
 "res://art/mundo/Viajeros.png": "figuras que se mojan y nievan",
 "res://art/mundo/Reliquias.png": "flores y estandartes con viento; piedra y metal",
 "res://art/mundo/Ornamentos.png": "metal colgante que oscila, se moja y se hiela",
}
# Los horizontes comparten reacción: vegetación viva, lluvia, nieve y hielo.
const HORIZONS: String = "res://art/mundo/Horizonte"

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
