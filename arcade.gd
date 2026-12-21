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
var prizes=[]
var badges=[]
var tide=[]
var targets=[]
func float_decks(time):
 if memory:return
 for j in pads.size():
  pads[j].position.y=.049*sin(time*1.87+j*1.96)
  pads[j].rotation.z=.011*sin(time*1.23+j)
 for row in figures:
  for p in row:
   passenger_idle(p,time,p.position.z+p.get_parent().position.x)
 for j in targets.size():targets[j].position.y=1.21+.11*sin(time*4.2+j)
 for j in tide.size():tide[j].position.y=.14+.07*sin(time*2.3+j*2.6)

func harbour():
 var water=piece(scene,"0f8493",0,-.21,0,40,.4,50)
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://marina.gdshader")
 water.material_override=mat
 for d in [-1,1]:
  for j in 8:
   var buoy=group(scene,d*7.29,.14,-8.2+2.36*j)
   tide.append(buoy)
   piece(buoy,"08566f",0,0,0,.6,.18,.6,-1)
   piece(buoy,"ff692d",0,.19,0,.39,.55,.39,-1)
   piece(buoy,"fff0bf",0,.222,0,.4,.121,.4,-1)
   piece(buoy,"ffd057",0,.513,0,.19,.2,.19,-1)
   pack_model(buoy,"buoy")
  for j in 3:
   var dock=group(scene,(j-1)*4.83,.28,d*9.86)
   piece(dock,"824031",0,0,0,3.85,.3,1.43,.14)
   for k in 10:piece(dock,"ebad68" if k%2 else "fcbe7e",-.17*10+k*.38,.17,0,.354,.1,1.33,.045)
   for e in [-1,1]:
    piece(dock,"673438",e*1.68,.31,.07,.31,1.18,.31,.12)
    piece(dock,"ffd274",e*1.68,.91,.07,.32,.17,.32,.07)
   pack_model(dock,"pier")

func depot():
 piece(scene,"171d39",0,-.23,0,48,.4,52)
 var floor_node=group(scene,0,0,0)
 for d in [-1,1]:
  for j in 5:
   var z=(j-2)*4.36+.55
   piece(floor_node,"384468",0,.016,z,14.95,.046,.13)
   for k in 8:piece(floor_node,"86e8ee",d*(.53+k*.92),.047,z,.49,.022,.054)
  for j in 10:
   var z=j*2.13-9.18
   piece(floor_node,"233657",7.55*d,.18,z,.59,.41,2.07,.16)
   piece(floor_node,"1dbdd7",7.55*d,.4,z,.131,.065,1.62)
   for e in [-1,1]:piece(floor_node,"ffc657",7.55*d,.4,z+e*.9,.45,.068,.154)
 for d in [-1,1]:
  for j in 9:
   var x=(j-4)*1.83
   piece(floor_node,"263861",x,.52,d*12.49,1.81,1.,2.4,.16)
   piece(floor_node,"39547d",x,1.06,d*12.49,1.68,.13,2.24,.06)
   for k in 3:piece(floor_node,"58dedf",x+(k-1)*.41,1.15,d*11.74,.24,.045,.16)
 pack_model(floor_node,"garage-apron")
func begin_side(level,kind):
 memory=kind==4
 rules.generate(level)
 first=-1
 pairs=[]
 moves=[]
 turns=0
 if is_instance_valid(scene):scene.free()
 scene=group(self,110,0,0)
 tide=[]
 targets=[]
 prizes=[]
 badges=[]
 if memory:depot()
 else:harbour()
 for i in range(0 if memory else 26):
  var x=fmod(i*3.46,22)-11
  var z=i*1.32-16
  piece(scene,"413772" if memory else "67d4d3",x,.01,z,1.22,.03,.06)
 for d in [-1,1]:
  for i in 12:
   var z=i*2.5-14
   if memory:
    var h=.7+fmod(i*1.41,2.4)
    piece(scene,"443583",d*8.98,h*.5,z,2.44,h,2.31,.22)
    for j in 3:piece(scene,"e079bc",d*8.98,h,z-.57+j*.57,1.74,.08,.22)
   else:
    piece(scene,"f2c78f",d*9.08,.1,z,2.87,.33,2.9,.16)
    piece(scene,"5eb96b",d*8.985,.35,z,2.47,.24,2.4,.1)
    if i%2==0:palm(scene,d*8.86,z,.95)
    else:piece(scene,"8bd54b",d*9.03,.64,z,1.78,1.54,2.32,-1)
  for j in range(21 if memory else 0):
   var x=j*.666-6.66
   piece(scene,"27345d",x,.13,d*10.31,.644,.26,1.28,.067)
   piece(scene,"ffad2d" if j%2 else "111e3a",x,.277,d*10.34,.35,.04,.89).rotation.y=-.5
  if not memory:
   for k in 6:
    piece(scene,"67e9db",k*2.56-6.4,.036,d*8.986,1.32,.04,.106)
    piece(scene,"c4f7d5",k*2.56-6.57,.046,d*8.84,.74,.042,.062)
 if memory:garages()
 else:platforms()

func garages():
 covers=[]
 pads=[]
 for i in 16:
  var n=group(scene,(i%4-1.5)*3.74,0,(i/4-1.5)*4.36+.55)
  pads.append(n)
  piece(n,"121934",0,.14,0,3.42,.35,3.65,.16)
  piece(n,"465173",0,.32,0,3.2,.14,3.4,.06)
  for side in [-1,1]:
   piece(n,"122647",side*1.55,.54,-.08,.22,.5,3.41,.1)
   piece(n,"3bdbd6",side*1.55,.81,-.58,.1,.065,1.74,.03)
   for j in 3:piece(n,"ffae2e",side*1.55,.81,.61+j*.28,.152,.044,.153)
  for d in [-1,1]:
   piece(n,"ffe380",0,.413,d*1.31,2.72,.036,.073)
   for j in 3:piece(n,"6286a3",-.74+j*.74,.413,d*.99,.51,.03,.051)
  pack_model(n,"parking-plinth")
  var bus=coach(n,0,0,rules.cards[i],1,false,true,rules.cards[i]%6)
  piece(bus,"fff2c8",.423,1.398,0,1.318,.065,1.074,.032)
  piece(bus,"102348",.423,1.44,0,1.211,.055,.969,.025)
  var route_id=Label3D.new()
  bus.add_child(route_id)
  route_id.text=char(65+rules.cards[i])
  route_id.font_size=92
  route_id.pixel_size=.011
  route_id.outline_size=0
  route_id.modulate=Color("fff4bb")
  route_id.position=Vector3(.423,1.482,0)
  route_id.rotation.x=-PI*.5
  prizes.append(bus)
  bus.visible=false
  var done=group(n,0,.47,1.27)
  badges.append(done)
  done.hide()
  piece(done,"11af8d",0,.035,0,2.87,.149,.73,.068)
  piece(done,"fff5ad",-.209,.137,.067,.422,.065,.144).rotation.y=-.78
  piece(done,"fff5ad",.122,.137,0,.72,.065,.144).rotation.y=.77
  bus.position.y=.4
  pack_model(bus,str("pair08",rules.cards[i],trim))
  var cover=group(n,0,0,-1.66)
  covers.append(cover)
  piece(cover,"152243",0,.94,1.66,3.08,1.58,3.34,.24)
  piece(cover,"167db1",0,1.55,1.63,3.17,.69,3.33,.31)
  piece(cover,"0c456e",0,1.89,1.59,2.76,.118,2.83,.057)
  for j in 11:
   piece(cover,"2473a0",0,1.972,.35+j*.249,2.51,.078,.204,.037)
  for side in [-1,1]:
   piece(cover,"63cedc",side*1.448,1.86,1.61,.162,.19,2.86,.076)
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
   var plaque=piece(cover,["102540","ffac2b","163053"][layer],0,2+layer*.063,1.69,1,1,1)
   plaque.mesh=m
   plaque.rotation.y=PI/8
  var label=Label3D.new()
  cover.add_child(label)
  label.text="%02d" % (i+1)
  label.font_size=67
  label.pixel_size=.014
  label.outline_size=9
  label.modulate=Color("fff2be")
  label.position=Vector3(0,2.24,1.68)
  label.rotation.x=-PI/2
  for d in [-1,1]:
   piece(cover,"ffc553",d*1.18,2.02,.47,.298,.106,.274,.05)
   piece(cover,"0c344f",d*1.18,2.012,2.72,.304,.09,.39,.04)
   piece(cover,"73ffff",d*1.18,2.067,2.72,.135,.05,.246)
  pack_model(cover,"shutter07")
func platforms():
 if is_instance_valid(tile_nodes):tile_nodes.free()
 tile_nodes=group(scene,0,0,0)
 pads=[]
 figures=[]
 targets=[]
 for i in 6:
  var n=group(tile_nodes,(i%3-1)*4.86,0,(i/3-.5)*9.03+.3)
  pads.append(n)
  var lane=rules.lanes[i]
  var done=lane.size()==4 and lane.count(lane.front())==4
  var border="ffc538" if first==i else ("49e99c" if done else "cf9765")
  var valid=first>=0 and rules.can_move(first,i)
  if valid:border="32ffc2"
  vessel(n,border,done)
  if valid:
   var marker=group(n,0,1.21,3.07)
   targets.append(marker)
   piece(marker,"00635e",0,0,0,2.52,.159,.81,.07)
   for d in [-1,1]:
    piece(marker,"62ffb3",d*.236,.121,0,.72,.069,.178).rotation.y=-d*.68
  for j in 4:
   piece(n,"f5ffad" if j<lane.size() else "295467",-.78+j*.52,.743,-1.07,.404,.108,.176,.049)
  for j in 4:
   var side=j%2*2-1
   piece(n,"2e6976",side*.49,.605,-.43+j*1.03,1.46,.052,.94,.024)
   for d in [-1,1]:
    piece(n,"1c4e67",d*1.52,.96,-.58+j*1.26,.101,.9,.1)
    piece(n,"ffa92d",d*1.52,1.43,-.58+j*1.26,.23,.24,.23,-1)
  for d in [-1,1]:piece(n,"f87552",d*1.52,1.24,1.31,.075,.09,3.75)
  if done:
   var bus=coach(n,0,-2.33,lane.front(),1,false,false,(lane.front()+3)%6)
   bus.position.y=.6
  var row=[]
  for j in lane.size():
   var p=person(n,(j%2*2-1)*.49,-.43+j*1.03,lane[j],(i+j)%4)
   p.position.y=.66
   p.scale*=2.22
   if first==i and j==lane.size()-1:p.position.y+=.44
   row.append(p)
  figures.append(row)
  if first==i:
   for d in [-1,1]:piece(n,"ffcd28",d*1.879,.81,.29,.126,.15,5.74,.055)
   var actor=row.back()
   var halo=MeshInstance3D.new()
   var ring=TorusMesh.new()
   ring.inner_radius=.696
   ring.outer_radius=.82
   ring.rings=32
   ring.ring_segments=8
   halo.mesh=ring
   n.add_child(halo)
   halo.position=Vector3(actor.position.x,1.01,actor.position.z)
   halo.material_override=mats["ffcd28"]
   for d in [-1,1]:piece(n,"ffcb25",actor.position.x+.245*d,3.86,actor.position.z-.24,.676,.16,.22,.076).rotation.z=d*.71
  pack_model(n,str("deck07",border,done,first==i,lane.size()))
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
