extends RefCounted

# Índices de MfuPose. Mano en octavos del original, inclinación y escorzo del filo.
const GRIP:Dictionary={
 4:[
  Vector4(48,172,-50,1),Vector4(51,178,-74,1),Vector4(51,187,-100,1),Vector4(51,183,-131,1),
  Vector4(47,174,-147,1),Vector4(45,159,-155,1),Vector4(45,149,-160,1),Vector4(44,136,-166,1),
  Vector4(44,125,-169,1),Vector4(44,116,-170,1),Vector4(44,105,-169,1),Vector4(44,97,-167,1),
  Vector4(44,89,-165,1),Vector4(44,83,-163,1),Vector4(44,77,-162,1),Vector4(44,74,-160,1),
  Vector4(44,69,-157,1),Vector4(44,66,-154,1),Vector4(44,64,-151,1),Vector4(45,63,-148,1),
  Vector4(46,62,-145,1),Vector4(47,62,-142,1),Vector4(49,64,-139,1),Vector4(51,66,-135,1),
  Vector4(57,70,-119,1),Vector4(58,74,-115,1),Vector4(60,77,-110,1),Vector4(62,82,-105,1),
  Vector4(65,89,-100,1),Vector4(66,95,-96,1),Vector4(66,104,-91,1),Vector4(66,115,-86,1),
  Vector4(65,124,-80,1),Vector4(62,136,-74,1),Vector4(63,151,-68,1),Vector4(64,164,-64,1),
  Vector4(66,178,-61,1),Vector4(67,186,-58,1),Vector4(68,189,-55,1),Vector4(69,180,-52,1)],
 5:[
  Vector4(75,68,-52,1.00),Vector4(74,67,-54,1.00),Vector4(75,68,-56,1.00),Vector4(78,72,-58,1.00),
  Vector4(79,76,-60,1.00),Vector4(83,79,-62,1.00),Vector4(85,80,-64,1.00),Vector4(88,77,-66,1.00),
  Vector4(98,74,-68,1.00),Vector4(106,71,-70,1.00),Vector4(112,67,-72,1.00),Vector4(119,64,-74,1.00),
  Vector4(123,62,-76,1.00),Vector4(125,62,-78,1.00),Vector4(126,63,-80,1.00),Vector4(127,66,-82,1.00),
  Vector4(126,70,-84,1.00),Vector4(124,79,-94,1.00),Vector4(124,91,-110,1.00),Vector4(122,102,-133,1.00),
  Vector4(113,115,-160,1.00),Vector4(108,120,-176,1.00),Vector4(104,120,-176,1.00),Vector4(94,119,-174,1.00),
  Vector4(73,119,-171,0.92),Vector4(52,114,-174,0.85),Vector4(37,107,-176,0.80),Vector4(26,103,-177,0.75),
  Vector4(23,100,-181,0.70),Vector4(22,99,-185,0.65),Vector4(37,91,-181,0.60),Vector4(45,79,-172,0.56),
  Vector4(57,68,-157,0.55),Vector4(77,60,-138,0.59),Vector4(92,53,-117,0.65),Vector4(102,49,-97,0.76),
  Vector4(109,51,-82,0.87),Vector4(115,54,-73,1.00),Vector4(118,62,-67,1.00),Vector4(118,71,-61,1.00),
  Vector4(112,83,-398,1.00),Vector4(103,87,-405,1.00),Vector4(92,87,-409,1.00),Vector4(87,82,-410,1.00),
  Vector4(80,75,-411,1.00),Vector4(76,71,-412,1.00),Vector4(75,68,-412,1.00),Vector4(75,68,-412,1.00)],
 6:[
  Vector4(73,60,-65,1),Vector4(75,61,-93,1),Vector4(69,68,-128,1),Vector4(60,69,-155,1),
  Vector4(53,59,-174,1),Vector4(51,58,-181,1),Vector4(51,58,-184,1),Vector4(51,59,-186,1),
  Vector4(51,59,-187,1),Vector4(51,59,-187,1),Vector4(51,59,-187,1),Vector4(51,59,-187,1),
  Vector4(51,59,-186,1),Vector4(51,59,-185,1),Vector4(51,59,-184,1),Vector4(52,61,-181,1),
  Vector4(49,65,-177,1),Vector4(51,69,-170,1),Vector4(54,71,-158,1),Vector4(60,72,-145,1),
  Vector4(63,67,-126,1),Vector4(64,62,-107,1),Vector4(64,61,-88,1),Vector4(65,62,-68,1)],
 7:[
  Vector4(78,68,-58,1),Vector4(83,68,-58,1),Vector4(91,67,-58,1),Vector4(101,64,-58,1),
  Vector4(105,62,-58,1),Vector4(106,64,-58,1),Vector4(104,67,-58,1),Vector4(99,71,-58,1),
  Vector4(94,76,-58,1),Vector4(88,79,-58,1),Vector4(81,82,-58,1),Vector4(76,85,-58,1),
  Vector4(72,87,-58,1),Vector4(70,88,-58,1),Vector4(69,88,-58,1),Vector4(68,88,-58,1)],
 8:[
  Vector4(68,88,-58,1),Vector4(70,88,-58,1),Vector4(74,86,-58,1),Vector4(79,82,-58,1),
  Vector4(87,81,-58,1),Vector4(98,77,-58,1),Vector4(106,75,-58,1),Vector4(112,73,-58,1),
  Vector4(113,71,-58,1),Vector4(112,67,-58,1),Vector4(106,68,-58,1),Vector4(92,70,-58,1),
  Vector4(80,68,-58,1),Vector4(77,68,-58,1),Vector4(77,68,-58,1),Vector4(77,68,-58,1)],
 9:[
  Vector4(72,39,-57,1),Vector4(70,40,-60,1),Vector4(68,41,-63,1),Vector4(65,42,-66,1),
  Vector4(61,43,-69,1),Vector4(57,44,-72,1),Vector4(53,45,-75,1),Vector4(50,46,-78,1),
  Vector4(48,47,-81,1),Vector4(47,48,-84,1),Vector4(46,49,-87,1),Vector4(45,51,-90,1),
  Vector4(42,54,-93,1),Vector4(47,55,-96,1),Vector4(46,54,-99,1),Vector4(44,52,-102,1),
  Vector4(40,47,-105,1),Vector4(37,46,-108,1),Vector4(34,45,-111,1),Vector4(31,45,-114,1),
  Vector4(29,44,-117,1),Vector4(28,44,-120,1),Vector4(27,44,-123,1),Vector4(26,44,-126,1)],
 12:[
  Vector4(56,69,-61,1),Vector4(56,69,-62,1),Vector4(56,69,-63,1),Vector4(56,69,-63,1),
  Vector4(56,69,-64,1),Vector4(56,69,-64,1),Vector4(56,69,-65,1),Vector4(56,69,-65,1),
  Vector4(56,69,-65,1),Vector4(55,69,-65,1),Vector4(54,70,-65,1),Vector4(54,71,-64,1),
  Vector4(53,72,-64,1),Vector4(53,72,-63,1),Vector4(52,72,-63,1),Vector4(52,72,-62,1),
  Vector4(52,72,-61,1),Vector4(52,72,-60,1),Vector4(52,72,-59,1),Vector4(52,72,-59,1),
  Vector4(52,72,-58,1),Vector4(52,72,-58,1),Vector4(52,72,-57,1),Vector4(52,72,-57,1),
  Vector4(52,72,-57,1),Vector4(52,72,-57,1),Vector4(53,72,-57,1),Vector4(53,71,-58,1),
  Vector4(54,70,-58,1),Vector4(55,69,-59,1),Vector4(56,69,-59,1),Vector4(56,69,-60,1)],
 13:[
  Vector4(50,58,-70,1)],
 14:[
  Vector4(51,68,-60,1),Vector4(52,70,-61,1),Vector4(54,71,-62,1),Vector4(55,73,-65,1),
  Vector4(56,75,-69,1),Vector4(55,77,-74,1),Vector4(53,79,-80,1),Vector4(48,81,-86,1),
  Vector4(44,83,-93,1),Vector4(41,87,-100,1),Vector4(38,91,-108,1),Vector4(36,96,-115,1),
  Vector4(35,101,-122,1),Vector4(35,106,-129,1),Vector4(36,113,-135,1),Vector4(38,119,-140,1),
  Vector4(41,126,-145,1),Vector4(44,133,-148,1),Vector4(48,144,-151,1),Vector4(52,152,-152,1),
  Vector4(61,157,-152,1),Vector4(66,159,-151,1),Vector4(69,157,-148,1),Vector4(70,156,-145,1),
  Vector4(73,155,-140,1),Vector4(74,153,-135,1),Vector4(73,151,-129,1),Vector4(70,148,-122,1),
  Vector4(60,147,-115,1),Vector4(56,146,-108,1),Vector4(53,146,-100,1),Vector4(52,146,-93,1),
  Vector4(52,149,-86,1),Vector4(51,149,-80,1),Vector4(51,149,-74,1),Vector4(51,149,-69,1),
  Vector4(51,149,-65,1),Vector4(51,149,-62,1),Vector4(51,149,-61,1),Vector4(51,149,-60,1)],
}

# Cadera en cuartos de píxel del atlas original, con el margen de V13 descontado.
const HIP:Dictionary={
 4:[
  Vector4(96,362,-7,1),Vector4(96,377,-3.5,1),Vector4(96,408,0,1),Vector4(96,397,-7,1),
  Vector4(96,361,-14,1),Vector4(96,325,-21,1),Vector4(96,293,-19.2,1),Vector4(96,264,-17.4,1),
  Vector4(96,239,-15.6,1),Vector4(96,217,-13.8,1),Vector4(96,196,-12,1),Vector4(96,177,-11,1),
  Vector4(96,160,-10,1),Vector4(96,146,-9,1),Vector4(96,135,-8,1),Vector4(96,126,-7,1),
  Vector4(96,118,-6,1),Vector4(96,111,-4.5,1),Vector4(96,108,-3,1),Vector4(96,105,-1.5,1),
  Vector4(96,104,0,1),Vector4(96,105,1.17,1),Vector4(96,107,2.33,1),Vector4(96,111,3.5,1),
  Vector4(96,117,4.67,1),Vector4(96,124,5.83,1),Vector4(96,134,7,1),Vector4(96,146,7.63,1),
  Vector4(96,159,8.25,1),Vector4(96,175,8.88,1),Vector4(96,191,9.5,1),Vector4(96,211,10.13,1),
  Vector4(96,231,10.75,1),Vector4(96,254,11.38,1),Vector4(96,278,12,1),Vector4(96,306,10.5,1),
  Vector4(96,338,9,1),Vector4(96,355,-2.5,1),Vector4(96,361,-14,1),Vector4(96,352,-10,1)],
 5:[
  Vector4(146,112,-10,1),Vector4(146,112,-9,1),Vector4(146,114,-8,1),Vector4(144,122,-7,1),
  Vector4(144,132,-6,1),Vector4(144,140,-5,1),Vector4(144,146,-2.6,1),Vector4(144,144,-0.2,1),
  Vector4(144,138,2.2,1),Vector4(144,136,4.6,1),Vector4(144,128,7,1),Vector4(144,128,10.25,0.99),
  Vector4(144,128,13.5,0.98),Vector4(144,128,16.75,0.97),Vector4(144,130,20,0.96),Vector4(144,130,24.67,0.93),
  Vector4(144,130,29.33,0.91),Vector4(144,138,34,0.88),Vector4(144,150,40,0.84),Vector4(144,160,46,0.8),
  Vector4(144,164,52,0.76),Vector4(144,168,62.33,0.73),Vector4(144,160,72.67,0.71),Vector4(144,144,83,0.68),
  Vector4(144,142,107.5,0.7),Vector4(140,144,132,0.72),Vector4(136,154,153,0.74),Vector4(130,172,174,0.77),
  Vector4(130,194,177.5,0.8),Vector4(132,208,181,0.84),Vector4(138,222,184,0.75),Vector4(140,226,191,0.52),
  Vector4(138,226,202,0.29),Vector4(144,212,258,0.24),Vector4(146,198,322,0.28),Vector4(146,184,346,0.56),
  Vector4(146,174,353,0.82),Vector4(146,168,356.33,0.88),Vector4(146,168,359.67,0.94),Vector4(146,168,363,1),
  Vector4(146,168,360,1),Vector4(146,158,357,1),Vector4(146,152,354,1),Vector4(146,138,351,1),
  Vector4(146,128,350.75,1),Vector4(146,118,350.5,1),Vector4(146,112,350.25,1),Vector4(146,112,350,1)],
 6:[
  Vector4(128,120,-7,1),Vector4(128,120,-4.5,1),Vector4(128,121,-2,1),Vector4(128,123,1,1),
  Vector4(128,124,4,1),Vector4(128,126,7,1),Vector4(127,129,8,1),Vector4(127,131,9,1),
  Vector4(127,134,10,1),Vector4(127,137,11,1),Vector4(128,137,9.75,1),Vector4(128,138,8.5,1),
  Vector4(128,138,7.25,1),Vector4(128,139,6,1),Vector4(129,138,6.67,1),Vector4(129,137,7.33,1),
  Vector4(129,137,8,1),Vector4(129,133,5.5,1),Vector4(129,130,3,1),Vector4(128,127,-2.33,1),
  Vector4(128,124,-7.67,1),Vector4(128,121,-13,1),Vector4(128,120,-10,1),Vector4(128,119,-7,1)],
 7:[
  Vector4(153,112,-10,1),Vector4(152,115,-9,1),Vector4(151,118,-8,1),Vector4(145,125,-6,1),
  Vector4(138,132,-4,1),Vector4(127,151,-3,1),Vector4(116,170,-2,1),Vector4(105,185,0.5,1),
  Vector4(94,201,3,1),Vector4(86,212,3.5,0.97),Vector4(78,222,4,0.93),Vector4(75,224,2.67,0.89),
  Vector4(73,227,1.33,0.86),Vector4(71,229,0,0.82),Vector4(71,230,-2,0.82),Vector4(71,230,-4.09,0.82)],
 8:[
  Vector4(71,231,-4,0.82),Vector4(76,229,-2.33,0.85),Vector4(81,228,-0.67,0.89),Vector4(86,227,1,0.92),
  Vector4(97,221,2.5,0.96),Vector4(109,216,4,1),Vector4(119,204,3,1),Vector4(129,193,2,1),
  Vector4(136,170,-4,1),Vector4(139,153,-9,1),Vector4(143,135,-14,1),Vector4(146,128,-13,1),
  Vector4(149,121,-12,1),Vector4(153,114,-11,1),Vector4(153,113,-10.5,1),Vector4(153,112,-10,1)],
 9:[
  Vector4(96,117,-10,1),Vector4(96,120,-8.45,0.99),Vector4(96,123,-7,0.98),Vector4(96,126,-5.76,0.94),
  Vector4(96,129,-4.8,0.9),Vector4(96,129,-4.2,0.85),Vector4(96,130,-4,0.79),Vector4(96,131,-4.2,0.72),
  Vector4(96,132,-4.8,0.64),Vector4(96,133,-5.76,0.55),Vector4(96,134,-7,0.47),Vector4(96,134,-8.45,0.38),
  Vector4(96,134,10,-0.38),Vector4(96,134,11.55,-0.47),Vector4(96,134,13,-0.55),Vector4(96,133,14.24,-0.64),
  Vector4(96,132,15.2,-0.72),Vector4(96,130,15.8,-0.79),Vector4(96,129,16,-0.85),Vector4(96,128,15.8,-0.9),
  Vector4(96,125,15.2,-0.94),Vector4(96,122,14.24,-0.98),Vector4(96,119,13,-0.99),Vector4(96,117,11.55,-1)],
 12:[
  Vector4(96,119,-10,1),Vector4(96,120,-9.01,1),Vector4(97,120,-8.16,1),Vector4(97,120,-7.6,1),
  Vector4(97,120,-7.4,1),Vector4(97,119,-7.6,1),Vector4(98,119,-8.16,1),Vector4(98,118,-9.01,1),
  Vector4(98,118,-10,1),Vector4(98,117,-10.99,1),Vector4(98,117,-11.84,1),Vector4(97,117,-12.4,1),
  Vector4(97,117,-12.6,1),Vector4(97,118,-12.4,1),Vector4(97,118,-11.84,1),Vector4(96,119,-10.99,1),
  Vector4(96,119,-10,1),Vector4(96,120,-9.01,1),Vector4(95,120,-8.16,1),Vector4(95,120,-7.6,1),
  Vector4(95,120,-7.4,1),Vector4(95,119,-7.6,1),Vector4(94,119,-8.16,1),Vector4(94,118,-9.01,1),
  Vector4(94,118,-10,1),Vector4(94,117,-10.99,1),Vector4(94,117,-11.84,1),Vector4(95,117,-12.4,1),
  Vector4(95,117,-12.6,1),Vector4(95,118,-12.4,1),Vector4(95,118,-11.84,1),Vector4(96,119,-10.99,1)],
 13:[
  Vector4(96,126,-10,1),Vector4(96,127,-8.85,1),Vector4(96,127,-7.88,1),Vector4(97,127,-7.23,1),
  Vector4(97,126,-7,1),Vector4(97,126,-7.23,1),Vector4(97,125,-7.88,1),Vector4(97,125,-8.85,1),
  Vector4(97,124,-10,1),Vector4(97,124,-11.15,1),Vector4(97,124,-12.12,1),Vector4(97,124,-12.77,1),
  Vector4(97,124,-13,1),Vector4(97,125,-12.77,1),Vector4(96,125,-12.12,1),Vector4(96,126,-11.15,1),
  Vector4(96,126,-10,1),Vector4(96,127,-8.85,1),Vector4(96,127,-7.88,1),Vector4(95,127,-7.23,1),
  Vector4(95,126,-7,1),Vector4(95,126,-7.23,1),Vector4(95,125,-7.88,1),Vector4(95,125,-8.85,1),
  Vector4(95,124,-10,1),Vector4(95,124,-11.15,1),Vector4(95,124,-12.12,1),Vector4(95,124,-12.77,1),
  Vector4(95,124,-13,1),Vector4(95,125,-12.77,1),Vector4(96,125,-12.12,1),Vector4(96,126,-11.15,1)],
 14:[
  Vector4(96,111,-10,1),Vector4(96,115,-8.75,1),Vector4(96,119,-7.5,1),Vector4(96,123,-6.25,1),
  Vector4(96,127,-5,1),Vector4(96,132,-3.78,1),Vector4(96,136,-2.56,1),Vector4(96,141,-1.33,1),
  Vector4(96,148,-0.11,1),Vector4(96,155,1.11,1),Vector4(96,162,2.33,1),Vector4(96,169,3.56,1),
  Vector4(96,181,4.78,1),Vector4(96,192,6,1),Vector4(96,204,7,1),Vector4(96,215,8,1),
  Vector4(96,231,9,1),Vector4(96,246,10,1),Vector4(96,261,11,1),Vector4(96,277,2,1),
  Vector4(96,283,-7,1),Vector4(96,289,-16,1),Vector4(96,292,-13.67,1),Vector4(96,294,-11.33,1),
  Vector4(96,292,-9,1),Vector4(96,291,-8,1),Vector4(96,288,-7,1),Vector4(96,286,-6,1),
  Vector4(96,284,-5,1),Vector4(96,281,-5.71,1),Vector4(96,278,-6.43,1),Vector4(96,276,-7.14,1),
  Vector4(96,274,-7.86,1),Vector4(96,272,-8.57,1),Vector4(96,271,-9.29,1),Vector4(96,269,-10,1),
  Vector4(96,269,-10,1),Vector4(96,269,-10,1),Vector4(96,268,-10,1),Vector4(96,268,-10,1)],
}

# Reutilizar el acero del ligero y las piezas de la vaina de reposo.
var blade:Texture2D
var handle:Texture2D
var sheath:Texture2D

func _init(idle:Texture2D,light:Texture2D)->void:
 var r:Vector4=idle.get_meta("rects")[0]
 var frame:Image=idle.get_image().get_region(Rect2i(r.x,r.y,r.z,r.w))
 var cover:Image=frame.get_region(Rect2i(0,87,74,23))
 var grip:Image=frame.get_region(Rect2i(102,74,60,28))
 # Aislar la guarda y dejar que los dedos se cierren delante del mango.
 for y:int in grip.get_height():
  for x:int in range(22):
   if y<10-x/5 or y>22-x/5 or (x>=5 and y>21-x/5) or (x>=16 and x<=21):
    grip.set_pixel(x,y,Color.TRANSPARENT)
 sheath=ImageTexture.create_from_image(cover)
 handle=ImageTexture.create_from_image(grip)
 r=light.get_meta("rects")[0]
 var steel:Image=light.get_image().get_region(Rect2i(int(r.x)+144,int(r.y),int(r.z)-144,62))
 for y:int in range(48,62):
  for x:int in range(8):
   if y>54+x: steel.set_pixel(x,y,Color.TRANSPARENT)
 blade=ImageTexture.create_from_image(steel)

func piece(stage,tex:Texture2D,transform:Transform2D,origin:Vector2,tint:Color,echo:bool)->void:
 var src:=Rect2(Vector2.ZERO,tex.get_size())
 var dst:=Rect2(-origin,src.size)
 if not echo: stage.project_piece(tex,dst,src,transform)
 stage.pose_transform(transform)
 stage.actor_region(tex,dst,src,tint)

func draw(stage,pose:int,index:int,body:Transform2D,tint:Color,echo:bool)->void:
 var track:Array=GRIP[pose]
 var hand:Vector4=track[mini(index,track.size()-1)]
 var hip:Vector4=HIP[pose][mini(index,HIP[pose].size()-1)]
 var belt:=Transform2D(deg_to_rad(hip.z+5.),Vector2(hip.w,1.),0.,Vector2(hip.x,hip.y))
 piece(stage,sheath,body*belt,Vector2(68,12),tint,echo)
 var sword:=body*Transform2D(deg_to_rad(hand.z),Vector2(hand.w,1.),0.,Vector2(hand.x,hand.y)*2.)
 var guard:=sword.translated_local(Vector2(17,0))
 piece(stage,blade,guard.rotated_local(deg_to_rad(33.)),Vector2(3,55),tint,echo)
 piece(stage,handle,guard.rotated_local(deg_to_rad(190.)),Vector2(2,17),tint,echo)
 stage.pose_transform(body)
