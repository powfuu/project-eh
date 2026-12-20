extends RefCounted

# One 4 x 4 sheet. The long axis of rain, trails and sparks points right.
enum { DROP, RING, SPRAY, MOTE, PETAL, LEAF, GUST, HALO, SNOW, FLAKE, SHARD, GLINT, COAL, ASH, STAR, COMET }
const CELLS:=[
 '<path fill="url(#tail)" d="M3 61 L103 47 Q140 64 103 81 L3 67Z"/><path fill="#fff" d="M19 64 L107 56 Q124 64 107 72Z"/>',
 '<path fill="#fff" d="M6 62 C6 17 75 4 103 28 C78 14 17 19 13 61 Q10 88 47 103 Q7 98 6 62 M118 42 Q137 106 54 110 Q128 100 118 42 M24 53 Q34 32 67 32 Q36 37 24 53 M99 80 Q81 98 57 93 Q87 93 99 80"/>',
 '<path fill="#c1ddff" d="M9 34 Q45 66 44 79 L47 61 Q59 97 70 76 L81 58 L78 72 Q87 69 113 37 Q83 77 84 93 Q66 110 39 94 Q37 69 9 34"/><path fill="#fff" d="M15 39 Q44 67 42 79 Q36 59 15 39 M52 87 Q67 102 83 84 Q75 101 52 96 M86 73 L115 36 Q105 58 86 73"/><circle cx="23" cy="33" r="5" fill="#fff"/><circle cx="97" cy="29" r="6" fill="#fff"/><circle cx="67" cy="54" r="3" fill="#fff"/>',
 '<circle cx="64" cy="64" r="63" fill="url(#glow)"/><circle cx="64" cy="64" r="12" fill="#fff"/>',
 # Folded cherry blossom petal and a curling, backlit leaf.
 '<path fill="url(#rose)" d="M5 89 C27 56 60 -3 112 27 L98 43 L123 42 Q98 107 5 89"/><path fill="#a8405e" opacity=".66" d="M6 89 Q64 95 106 49 Q78 91 6 89"/><path fill="#fff6df" d="M11 83 Q55 8 103 27 Q56 24 11 83 M36 70 L91 43 Q70 58 36 70"/>',
 '<path fill="#85412b" d="M4 94 Q20 73 38 68 Q49 12 124 25 C95 44 109 98 30 82 L8 99Z"/><path fill="#ec8842" d="M20 86 Q43 72 49 51 Q60 24 122 25 L64 65Z"/><path fill="#ffd974" d="M23 85 Q75 55 121 26 Q94 80 50 79Z"/><path fill="#fff2b0" d="M26 82 Q57 59 118 29 L63 63 82 62 57 68 41 75 M44 58 Q57 26 96 29 Q59 35 44 58"/>',
 '<path fill="url(#wind)" d="M2 91 C40 110 69 6 125 39 C65 9 48 119 2 91 M55 76 Q78 32 99 40 Q81 38 55 76 M19 80 Q33 81 49 65 Q32 84 19 80"/>',
 '<circle cx="64" cy="64" r="63" fill="url(#halo)"/>',
 '<circle cx="64" cy="64" r="61" fill="url(#soft)"/><path fill="#fff" d="M39 59 L54 35 78 39 91 62 76 86 48 84Z"/>',
 '', # Six branching arms are generated below.
 '<path fill="#80c7fa" d="M2 66 L49 26 125 48 81 97Z"/><path fill="#cdfaff" d="M2 66 L49 26 70 58Z"/><path fill="#4a8cc7" d="M4 66 L70 58 81 97Z"/><path fill="#eaffff" d="M70 58 L125 48 81 97Z"/><path fill="#fff" d="M3 65 L49 25 125 48 51 35Z M40 71 L70 56 82 78 69 63Z"/>',
 '<circle cx="64" cy="64" r="61" fill="url(#glow)"/><path fill="#fff" d="M64 1 Q68 60 123 64 Q68 68 64 127 Q60 68 5 64 Q60 60 64 1"/>',
 '<circle cx="64" cy="64" r="62" fill="url(#ember)"/><path fill="#ff6126" d="M12 52 L49 49 90 19 108 57 82 98 53 89Z"/><path fill="#ffbf49" d="M24 55 L59 53 92 28 82 79 60 89Z"/><path fill="#fffacd" d="M48 59 L88 39 76 73 62 79Z"/>',
 '<path fill="#271c2c" d="M6 71 L54 15 69 38 113 32 82 87 28 106Z"/><path fill="#ff6930" d="M7 72 L53 16 32 55 48 57Z M83 87 L113 32 101 68Z"/>',
 '<circle cx="64" cy="64" r="63" fill="url(#glow)"/><path fill="#fff" d="M64 3 L69 51 93 32 75 57 124 64 75 69 94 94 70 75 64 125 58 75 34 94 53 69 4 64 53 57 35 33 58 52Z"/>',
 '<path fill="url(#tail)" d="M2 65 L103 37 118 65 103 91Z"/><path fill="url(#tail)" d="M6 64 L107 56 119 64 107 72Z"/><circle fill="#fff" cx="113" cy="64" r="10"/>'
]

static func sheet()->Texture2D:
 var svg:='<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512"><defs>'
 svg+='<linearGradient id="tail"><stop stop-color="#fff" stop-opacity="0"/><stop offset="1" stop-color="#fff"/></linearGradient>'
 svg+='<linearGradient id="wind"><stop stop-color="#fff" stop-opacity="0"/><stop offset=".58" stop-color="#fff"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></linearGradient>'
 svg+='<linearGradient id="rose" x2=".3" y2="1"><stop stop-color="#fff7df"/><stop offset=".45" stop-color="#ffcece"/><stop offset="1" stop-color="#d65e84"/></linearGradient>'
 svg+='<radialGradient id="ember"><stop stop-color="#ffc449"/><stop offset="1" stop-color="#ff4611" stop-opacity="0"/></radialGradient>'
 for key:String in ["glow","soft","halo"]:
  var weight:float={"glow":.16,"soft":.76,"halo":.42}[key]
  svg+='<radialGradient id="%s"><stop stop-color="#fff"/><stop offset=".45" stop-color="#fff" stop-opacity="%s"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>'%[key,weight]
 svg+='</defs>'
 for i:int in range(CELLS.size()):
  svg+='<g transform="translate(%s %s)">'%[(i%4)*128,(i/4)*128]
  if i==FLAKE:
   for arm:int in range(6):
    svg+='<path transform="rotate(%s 64 64)" fill="#edfcff" d="M60 64 L61 35 46 20 61 27 64 3 67 27 82 20 67 35 68 64Z"/>'%(arm*60)
  else: svg+=CELLS[i]
  svg+='</g>'
 var img:=Image.new()
 var error:=img.load_svg_from_string(svg+'</svg>')
 assert(error==OK)
 img.fix_alpha_edges()
 img.generate_mipmaps()
 return ImageTexture.create_from_image(img)
