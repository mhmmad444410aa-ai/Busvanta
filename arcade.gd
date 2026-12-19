extends "res://art.gd"
var rules=preload("res://transfers.gd").new()
var scene
var pads=[]
var covers=[]
var figures=[]
var first=-1
var pairs=[]
var turns=0
var moves=[]
var tile_nodes
var memory=false
func begin_side(level,kind):
 memory=kind==4
 rules.generate(level)
 first=-1
 pairs=[]
 moves=[]
 turns=0
 if is_instance_valid(scene):scene.free()
 scene=group(self,110,0,0)
 piece(scene,"22204d" if memory else "1ba8bc",0,-.21,0,40,.4,50)
 for i in 26:
  var x=fmod(i*3.46,22)-11
  var z=i*1.32-16
  piece(scene,"413772" if memory else "67d4d3",x,.01,z,1.22,.03,.06)
 for d in [-1,1]:
  for i in 12:
   var z=i*2.5-14
   if memory:
    var h=.7+fmod(i*1.41,2.4)
    piece(scene,"443583",d*8.6,h*.5,z,2.44,h,2.31,.22)
    for j in 3:piece(scene,"e079bc",d*8.6,h,z-.57+j*.57,1.74,.08,.22)
   else:
    piece(scene,"f2c78f",d*8.48,.1,z,2.87,.33,2.9,.16)
    piece(scene,"5eb96b",d*8.65,.35,z,2.47,.24,2.4,.1)
    if i%2==0:palm(scene,d*8.36,z,.95)
    else:piece(scene,"8bd54b",d*8.44,.64,z,1.78,1.54,2.32,-1)
  for j in 21:
   var x=j*.666-6.66
   if memory:
    piece(scene,"27345d",x,.13,d*9.9,.644,.26,1.28,.067)
    piece(scene,"ffad2d" if j%2 else "111e3a",x,.277,d*9.97,.35,.04,.89).rotation.y=-.5
   else:
    piece(scene,"cb8e5b",x,.13,d*9.87,.645,.35,1.15,.06)
    if j%4==0:
     piece(scene,"733d29",x,.45,d*9.87,.38,1.14,.38,.166)
     piece(scene,"f4c984",x,1.04,d*9.87,.39,.118,.39,.056)
  if not memory:
   for k in 6:
    piece(scene,"67e9db",k*2.56-6.4,.036,d*8.66,1.32,.04,.106)
    piece(scene,"c4f7d5",k*2.56-6.57,.046,d*8.84,.74,.042,.062)
 if memory:garages()
 else:platforms()

func garages():
 covers=[]
 pads=[]
 for i in 16:
  var n=group(scene,(i%4-1.5)*3.57,0,(i/4-1.5)*3.96+.53)
  pads.append(n)
  piece(n,"121934",0,.14,0,3.42,.35,3.65,.16)
  piece(n,"465173",0,.32,0,3.2,.14,3.4,.06)
  for side in [-1,1]:
   piece(n,"122647",side*1.55,.54,-.08,.22,.5,3.41,.1)
   piece(n,"3bdbd6",side*1.55,.81,-.58,.1,.065,1.74,.03)
   for j in 3:piece(n,"ffae2e",side*1.55,.81,.61+j*.28,.152,.044,.153)
  var bus=coach(n,0,0,rules.cards[i],1)
  bus.position.y=.4
  pack_model(bus,str("bus",rules.cards[i],trim))
  var cover=group(n,0,0,-1.66)
  covers.append(cover)
  piece(cover,"152243",0,.94,1.66,3.08,1.58,3.34,.24)
  piece(cover,"445695",0,1.55,1.63,3.17,.69,3.33,.31)
  piece(cover,"3a417c",0,1.89,1.59,2.76,.118,2.83,.057)
  for j in 11:
   piece(cover,"5265aa",0,1.972,.35+j*.249,2.51,.078,.204,.037)
  for side in [-1,1]:
   piece(cover,"7d90ca",side*1.448,1.86,1.61,.162,.19,2.86,.076)
   piece(cover,"36efe7",side*1.448,1.969,1.49,.086,.074,1.61,.035)
   piece(cover,"ffab29",side*1.17,1.068,3.306,.202,.83,.15,.06)
   piece(cover,"a9e6fb",side*1.18,1.554,3.236,.351,.137,.155,.053)
  for j in 4:piece(cover,"667cac",0,.53+j*.261,3.35,1.96,.2,.106,.049)
  for layer in 3:
   var m=CylinderMesh.new()
   m.top_radius=.943-layer*.092
   m.bottom_radius=m.top_radius
   m.height=.12
   m.radial_segments=8
   var plaque=piece(cover,["172342","2bd7c4","23325a"][layer],0,2+layer*.063,1.69,1,1,1)
   plaque.mesh=m
   plaque.rotation.y=PI/8
  var label=Label3D.new()
  cover.add_child(label)
  label.text="?"
  label.font_size=118
  label.pixel_size=.014
  label.outline_size=9
  label.modulate=Color("ffd460")
  label.position=Vector3(0,2.24,1.68)
  label.rotation.x=-PI/2
  pack_model(cover,"shutter")
func platforms():
 if is_instance_valid(tile_nodes):tile_nodes.free()
 tile_nodes=group(scene,0,0,0)
 pads=[]
 figures=[]
 for i in 6:
  var n=group(tile_nodes,(i%3-1)*4.62,0,(i/3-.5)*8+.35)
  pads.append(n)
  var lane=rules.lanes[i]
  var done=lane.size()==4 and lane.count(lane.front())==4
  var border="ffc538" if first==i else ("49e99c" if done else "cf9765")
  vessel(n,border,done)
  for j in 4:
   var side=j%2*2-1
   piece(n,"2e6976",side*.49,.605,-.43+j*1.03,1.46,.052,.94,.024)
   for d in [-1,1]:
    piece(n,"1c4e67",d*1.52,.96,-.58+j*1.26,.101,.9,.1)
    piece(n,"ffa92d",d*1.52,1.43,-.58+j*1.26,.23,.24,.23,-1)
  for d in [-1,1]:piece(n,"f87552",d*1.52,1.24,1.31,.075,.09,3.75)
  if done:
   var bus=coach(n,0,-2.33,lane.front(),1)
   bus.position.y=.6
  var row=[]
  for j in lane.size():
   var p=person(n,(j%2*2-1)*.49,-.43+j*1.03,lane[j])
   p.position.y=.66
   p.scale*=1.97
   if first==i and j==lane.size()-1:p.position.y+=.44
   row.append(p)
  figures.append(row)
  if first==i:
   for d in [-1,1]:piece(n,"ffcd28",d*1.879,.81,.29,.126,.15,5.74,.055)
   var actor=row.back()
   for d in [-1,1]:piece(n,"ffcb25",actor.position.x+.17*d,3.28,actor.position.z,.5,.14,.19,.067).rotation.z=d*.71
  pack_model(n,str("deck",border,done,first==i,lane.size() if first==i else 0))
func vessel(n,rim,done):
 # The hull tapers towards the bow. Elliptical pontoons support the deck.
 piece(n,"0c667c",0,.11,.03,4.41,.42,7.98,-1)
 for side in [-1,1]:
  piece(n,"0f536b",side*1.62,.23,.14,.78,.56,6.91,.27)
  piece(n,"ec7037",side*1.67,.42,.25,.7,.31,6.72,.15)
 piece(n,"14425d",0,.23,.09,4.04,.58,6.72,.27)
 piece(n,rim,0,.44,-.04,4.02,.22,6.68,.105)
 piece(n,"ffe1b4",0,.54,.08,3.84,.18,6.63,.08)
 piece(n,"f8ce93",0,.41,-2.36,3.89,.54,2.88,-1)
 for j in 13:piece(n,"cd945d",0,.645,-1.04+j*.345,3.62,.035,.316)
 piece(n,"154860",0,.63,1.14,2.56,.1,4.37,.044)
 for d in [-1,1]:
  for j in 5:
   var z=-.94+j*1.06
   piece(n,"162b41",d*1.99,.37,z,.29,.52,.61,-1)
   piece(n,"425971",d*2.05,.38,z,.19,.22,.31,-1)
  for j in 3:
   var ring=MeshInstance3D.new()
   var tor=TorusMesh.new()
   tor.inner_radius=.138
   tor.outer_radius=.25
   tor.rings=16
   tor.ring_segments=8
   ring.mesh=tor
   n.add_child(ring)
   ring.position=Vector3(d*1.71,1.16,j*1.64-.36)
   ring.rotation.z=d*.81
   ring.material_override=mats["ec7037"]
   for side in [-1,1]:piece(n,"ffebcb",d*1.71,1.16,j*1.64-.36+side*.189,.114,.111,.094,.04)
 if done:return
 piece(n,"fff0c2",0,.85,-2.17,3.19,.55,1.75,.23)
 piece(n,"164665",0,1.23,-2.17,2.93,.68,1.41,.2)
 for j in 4:
  piece(n,"439abc",-1.02+j*.68,1.27,-1.464,.53,.42,.052,.024)
  piece(n,"9fe2df",-.92+j*.68,1.27,-1.423,.07,.38,.02).rotation.z=-.32
 piece(n,"ffecbf",0,1.68,-2.17,3.24,.28,1.71,.137)
 piece(n,"26acaa",0,1.83,-2.17,2.93,.12,1.46,.056)
 for d in [-1,1]:
  piece(n,"124962",d*.99,2.05,-2.46,.46,.53,.57,.18)
  piece(n,"f7854d",d*.99,2.24,-2.46,.47,.22,.56,.1)
  piece(n,"124962",d*.99,2.371,-2.46,.33,.06,.42,.025)
 piece(n,"fff1c7",0,2.1,-2.34,.076,.77,.076)
 piece(n,"ffad23",.22,2.34,-2.34,.44,.27,.068,.03)
 for k in 3:piece(n,"efecdb",0,1.923,-1.72-k*.15,.87,.062,.083,.028)
