extends RefCounted

const Curves=preload("res://scripts/homunculus_motion.gd")
const Move=Curves.Move
# Ángulos absolutos en pantalla. El tercer canal sigue el filo, no el
# antebrazo. Dejar los ángulos sin envolver conserva el sentido del giro.
const REST:=Vector4(150,90,168,0)
# La diferencia brazo-antebrazo es la flexión del codo. En carga
# queda espacio para el puño y en extensión nunca se bloquea el brazo.
const KEYS:={
 Move.CUT:[
  [5.,Vector4(148,50,128,-12)],[11.,Vector4(98,-33,45,-8)],
  [15.,Vector4(64,-73,-12,7)],[19.,Vector4(23,-64,-36,25)],
  [23.,Vector4(13,-11,2,34)],[28.,Vector4(43,15,39,28)],
  [33.,Vector4(77,20,61,17)],[39.,Vector4(131,37,110,-6)],
  [44.,Vector4(154,75,159,-4)]],
 Move.LOW:[
  [6.,Vector4(146,72,151,-14)],[13.,Vector4(171,88,153,13)],
  [16.,Vector4(147,82,125,24)],[19.,Vector4(94,57,63,34)],
  [23.,Vector4(55,23,17,38)],[28.,Vector4(45,24,1,29)],
  [34.,Vector4(87,19,23,11)],[40.,Vector4(141,44,106,-7)]],
 Move.THRUST:[
  [5.,Vector4(154,61,126,-10)],[11.,Vector4(139,10,19,-27)],
  [15.,Vector4(147,11,5,-25)],[19.,Vector4(84,-9,-6,-5)],
  [23.,Vector4(17,-4,0,31)],[27.,Vector4(13,-3,1,34)],
  [31.,Vector4(48,-6,5,21)],[35.,Vector4(116,-9,11,3)],
  [40.,Vector4(149,41,97,-11)]],
 Move.POUNCE:[
  [5.,Vector4(161,99,162,9)],[9.,Vector4(115,9,92,-14)],
  [12.,Vector4(48,-70,8,-30)],[15.,Vector4(-13,-106,-34,-19)],
  [18.,Vector4(-28,-78,-8,5)],[23.,Vector4(29,6,47,26)],
  [29.,Vector4(53,26,64,33)],[33.,Vector4(68,22,71,22)],
  [37.,Vector4(109,7,88,4)],[42.,Vector4(151,57,143,-8)]],
 Move.RISE:[
  [7.,Vector4(153,101,149,-14)],[14.,Vector4(134,66,79,-12)],
  [19.,Vector4(76,28,21,6)],[23.,Vector4(24,-28,-36,25)],
  [29.,Vector4(-17,-67,-61,32)],[33.,Vector4(-11,-74,-61,21)],
  [37.,Vector4(55,-57,-14,9)],[42.,Vector4(126,21,91,-8)]]}
static var tracks:Dictionary[int,PackedVector4Array]={}

static func at(move:int,frame:float)->Vector4:
 if not KEYS.has(move): return REST
 if not tracks.has(move):
  var keys:Array=[[0.,REST]]
  keys.append_array(KEYS[move])
  keys.append([47.,REST])
  tracks[move]=Curves.soften(Curves.curve(keys,1))
 return Curves.strike_pose(tracks[move],frame)
