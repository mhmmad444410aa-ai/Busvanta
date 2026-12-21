extends "res://arcade.gd"
var district_node
var launch
var marker_bus
var direction=1
func waypoint(t):
 return Vector3(direction*3.53*cos((t-4.5)*1.32),.53,(4.5-t)*2.48)
func district_build(page):
 direction=1 if page%2==0 else -1
 if is_instance_valid(district_node):district_node.free()
 district_node=group(self,-70,0,0)
 var p=district_node
 var terrain=["65bc72","9bc752","eead67","78c0af","7fc665"][page%5]
 piece(p,"22aac5",0,-.57,0,46,.6,46)
 for d in [-1,1]:
  piece(p,"e9bf79",0,-.2,d*19.8,70,.95,35.8,.41)
  piece(p,terrain,0,.15,d*20.1,70,.51,36,.21)
  for i in 31:
   var x=i*.62-9.3
   piece(p,"bbeda3" if i%4==0 else terrain,x,.17,d*(2.42+.25*sin(i)),1.2,.52,.91,-1)
  for i in 24:
   var x=i*.98-10
   piece(p,"93ecdf",x,-.242,d*(.37+fmod(i*.83,1.46)),.39+i%3*.12,.04,.065)
 for d in [-1,1]:
  for j in 7:
   house(p,(j-3)*3.14,18.25*d,j+page,1.5+fmod(j*1.63,2.))
   map_grove(p,(j-3)*3.14+1.56,16.28*d)
 for i in range(-55,261):
  var t=i/22.
  var a=waypoint(t)
  var b=waypoint(t+.04545)
  var ang=atan2(a.z-b.z,b.x-a.x)
  var length=a.distance_to(b)
  var pos=(a+b)*.5
  for j in 2:
   var road=piece(p,"eed59e" if j==0 else "4f6073",pos.x,.436+j*.033,pos.z,length+.06,.065,1.62 if j==0 else 1.35)
   road.rotation.y=ang
  if i%4==1:piece(p,"f5e8c3",a.x,.514,a.z,.28,.021,.069).rotation.y=ang
 for d in [-1,1]:
  for i in 9:
   var pos=waypoint(4.5+(i-4)*.22)
   var x=pos.x+d*.86
   piece(p,"c14432",x,.21,pos.z,.153,.82,.169)
   piece(p,"ffad4d",x,.686,pos.z,.21,.16,.21,.05)
   if i<8:
    var dest=waypoint(4.5+(i-3)*.22)
    piece(p,"fa6839",x+(dest.x-pos.x)/2,.61,(pos.z+dest.z)/2,.12,.17,pos.distance_to(dest)+.07).rotation.y=atan2(pos.x-dest.x,pos.z-dest.z)
 launch=group(p,-2,-.17,.14)
 piece(launch,"164569",0,0,0,2.73,.5,1.16,.24)
 piece(launch,"fff0c8",0,.26,0,2.69,.31,1.13,.14)
 piece(launch,"235280",-.1,.55,0,1.8,.54,.89,.2)
 piece(launch,"fff6cd",-.1,.86,0,1.97,.19,.96,.089)
 for k in [-1,1]:
  piece(launch,"ee5a38",k*.43,1.13,0,.36,.54,.36,.15)
  piece(launch,"304265",k*.43,1.39,0,.37,.16,.37,.079)
 for j in 4:piece(launch,"8ae1d8",-1.75-j*.4,-.02,0,.45,.09,.62+j*.19,-1)
 for side in [-1,1]:
  for k in 10:
   var x=direction*side*(6.5+.46*sin(k))
   var z=-13.7+k*3
   if abs(z)<2.3:continue
   if k%3==1:
    map_grove(p,x,z)
   else:house(p,x,z,k+page,1.24+fmod(k*1.55+page*.7,2.71))
  for z in [-8.4,-5.8,5.4,8.2]:
   house(p,direction*3.81,z,int(abs(z))+page,1.53)
  map_grove(p,-direction*3.82,side*3.58)
  map_grove(p,direction*1.56,side*6.35)
  map_grove(p,direction*5.42,side*10.9)
  for k in 3:house(p,direction*(-4.5+k*2.24),14.7*side,k+page,2.44)
 for i in 38:
  var x=fmod(i*2.237,14)-7
  var z=fmod(i*3.913,25)-12.5
  if abs(z)<2.71 or abs(x-waypoint(4.5-z/2.48).x)<2.52:continue
  piece(p,"47a259",x,.54,z,.81,.52,.75,-1)
  for j in 3:piece(p,"ffce3e" if j%2 else "ffeabe",x+j*.16-.16,.81,z+sin(j)*.15,.145,.14,.145,-1)
 marker_bus=coach(p,0,0,0,1)
 marker_bus.scale=Vector3.ONE*.66
func map_grove(p,x,z):
 for j in 4:
  var u=x+j%2*1.17-.49
  var v=z+j/2*1.06-.51
  var h=1.35+.41*sin(j*2.18)
  piece(p,"9c6348",u,.85,v,.21,1.19,.21)
  piece(p,"298a56",u,h+.19,v,1.25,1.51,1.24,-1)
  piece(p,"80d54e" if j%2 else "3fc277",u-.05,h+.56,v,1.11,1.26,1.18,-1)
func house(p,x,z,k,h):
 var n=group(p,x,.41,z)
 n.rotation.y=.18 if k%2==0 else -.24
 var wall=["fcd977","82cef2","ffe2a4","f9a579"][k%4]
 var roof=["d85a3a","2275ab","26a29e","db5553"][k%4]
 piece(n,"cbd4bd",0,.079,0,2.34,.151,2.34,.063)
 piece(n,wall,0,h/2,0,1.93,h,1.85,.109)
 for level_index in int(h/.78):
  for j in 3:
   var y=h-.48-level_index*.78
   piece(n,"305776",j*.57-.57,y,.93,.38,.45,.054)
   piece(n,"6eafd1",j*.57-.57,y+.09,.968,.32,.18,.021)
   piece(n,"fff0c7",j*.57-.57,y-.23,.982,.47,.078,.116)
 piece(n,"fff0cb",0,h,0,2.14,.21,2.08,.071)
 if k%2:
  for side in [-1,1]:
   piece(n,roof,side*.555,h+.37,0,1.33,.2,2.28,.082).rotation.z=-side*.47
  piece(n,wall,.53,h+.55,-.38,.4,.82,.35)
  piece(n,roof,.53,h+.99,-.38,.48,.1,.45)
 else:
  piece(n,roof,0,h+.156,0,1.87,.18,1.82,.077)
  for j in 3:piece(n,"3c5f85",j*.43-.43,h+.29,.29,.36,.1,.84)
  piece(n,"e5f0ed",-.42,h+.44,-.5,.71,.42,.47,.1)

var landmark
func place_landmark(number):
 if is_instance_valid(landmark):landmark.free()
 landmark=group(self,0,.52,16.22)
 var n=landmark
 var k=(number-1)%10
 for drop in fountain_jets:drop.visible=k==0
 make_landmark(n,k)
func make_landmark(n,k):
 if k==0:return
 var colour=["13cfc1","e45143","f09b27","38a2c7","45975b","ba567f","6a88d2","efa63a","369f75","df4d32"][k]
 var base=CylinderMesh.new()
 base.top_radius=1.66
 base.bottom_radius=1.8
 base.height=.26
 piece(n,"f0d8ae",0,.18,0,1,1,1).mesh=base
 match k:
  1,6:
   var wheel=group(n,0,1.83,0)
   for d in [-1,1]:
    piece(n,ink,d*.57,1,.14,.18,2.04,.18,.067).rotation.z=d*.58
   var count=10 if k==1 else 5
   for j in count:
    var a=TAU*j/count
    var arm=group(wheel,0,0,0)
    arm.rotation.z=a
    piece(arm,white,0,.79,0,.082,1.64,.082)
    if k==1:
     piece(arm,colour,0,1.46,0,.97,.097,.14,.044)
     var car=group(arm,0,1.46,0)
     car.rotation.z=-a
     car.create_tween().set_loops().tween_property(car,"rotation:z",-a-TAU,30.).from(-a)
     piece(car,paints[j%5],0,0,.15,.49,.48,.47,.13)
     piece(car,ink,0,.01,.37,.34,.17,.04)
    else:piece(arm,colour,.12,1.19,0,.35,1.02,.12,.059).rotation.z=-.28
   piece(wheel,"ffc538",0,0,.17,.61,.61,.37,-1)
   wheel.create_tween().set_loops().tween_property(wheel,"rotation:z",TAU,30 if k==1 else 6).from(0.)
  2,7:
   for i in 5:
    var m=CylinderMesh.new()
    m.bottom_radius=.88-i*.095
    m.top_radius=m.bottom_radius-.095
    m.height=.51
    piece(n,white if i%2==0 else ("f25e3e" if k==2 else "38bab5"),0,.55+i*.51,0,1,1,1).mesh=m
   piece(n,ink,0,2.88,0,1.25,.16,1.25,.076)
   piece(n,"ffc052",0,3.22,0,.82,.62,.82,.16)
   piece(n,colour,0,3.62,0,1.25,.23,1.25,.11)
   for i in 5:piece(n,"3f986d",sin(i*1.25)*1.1,.59,cos(i*1.25)*1.1,.77,.65,.78,-1)
  3,8:
   for d in [-1,1]:
    palm(n,d*.79,-.14,1 if d==1 else .78)
   for j in 7:piece(n,"43bd70",sin(j*2.3),.48,cos(j*2.3),.94,.78,.88,-1)
   if k==8:
    for j in 8:piece(n,"ff9ac5",cos(j)*.91,2.61+sin(j)*.44,sin(j)*.69,1.32,1.32,1.32,-1)
  4,9:
   for i in 3:
    var w=2.51-.58*i
    piece(n,"fdd69a",0,.81+i*.9,0,w*.65,.98,w*.65,.082)
    for d in [-1,1]:
     piece(n,"9e4436",d*w*.29,.81+i*.9,w*.32,.13,.86,.13)
     piece(n,ink,d*.23,.84+i*.9,w*.33,.32,.49,.035)
    piece(n,colour,0,1.24+i*.9,0,w,.21,w,.1)
    piece(n,colour,0,1.44+i*.9,0,w*.76,.24,w*.76,.11)
   piece(n,"fbc448",0,3.53,0,.19,.74,.19)
  5:
   for i in 8:
    var a=TAU*i/8
    piece(n,paints[i],cos(a)*.61,1.92,sin(a)*.61,1.25,2.41,1.23,-1)
   piece(n,white,0,3,0,1.41,.44,1.41,-1)
   piece(n,"b57c43",0,.63,0,.84,.58,.84,.1)

func island_stop(i):
 var side=-1 if i%4 in [0,3] else 1
 return Vector3(side*3.76*direction,.57,(2-int(i/2))*5.03+.67-(i%2)*.77)
func round_plinth(p,y,r,h,c):
 var m=CylinderMesh.new()
 m.top_radius=r
 m.bottom_radius=r*.96
 m.height=h
 m.radial_segments=32
 var part=piece(p,c,0,y,0,1,1,1)
 part.mesh=m
 return part
func island_map(page):
 direction=1 if page%2==0 else -1
 if is_instance_valid(district_node):district_node.free()
 district_node=group(self,-70,0,0)
 var p=district_node
 var sea=piece(p,"149abd",0,-.46,0,56,.3,52)
 var ocean=ShaderMaterial.new()
 ocean.shader=preload("res://archipelago.gdshader")
 ocean.set_shader_parameter("direction",float(direction))
 ocean.set_shader_parameter("deep",Color(["074978","182e72","10485a"][page%3]))
 ocean.set_shader_parameter("shallow",Color(["21c4bb","7385d9","5cd595"][page%3]))
 sea.material_override=ocean
 for i in 44:
  var u=fmod(i*1.1347,21)-10
  var v=fmod(i*9.851,36)-18
  piece(p,"45cbd0" if i%3 else "83e4d9",u,-.28,v,.2+i%6*.13,.022,.066)
 for i in 10:
  var pt=island_stop(i)
  var island=group(p,pt.x,0,pt.z)
  var side=sign(pt.x)
  for k in 4:
   var disc=round_plinth(island,[-.275,-.077,.175,.364][k],[3.19,2.94,2.8,2.6][k],[.16,.39,.33,.2][k],["61dfd6","c18050","ffc97c",["76ca65","78d69e","f6cc73","8ad776","74c2a4"][i%5]][k])
   disc.scale.z=.697
  for j in 7:
   var a=j*.75
   var x=cos(a)*2.23
   var z=sin(a)*1.46
   piece(island,"218955",x,.55,z,.76,.73,.71,-1)
   piece(island,"7ed74c",x-.08,.79,z,.52,.45,.44,-1)
   piece(island,"ffb842",x+.18,.84,z+.14,.21,.18,.21,-1)
  var prop=group(island,side*.98,.45,-.12)
  prop.scale=Vector3.ONE*.92
  if (i+page)%10==0:
   round_plinth(prop,.24,1.59,.42,"fff1c8")
   round_plinth(prop,.47,1.37,.12,"24b3d5")
   for j in 7:
    for k in 7:
     var t=k/6.
     piece(prop,"85f6f4",cos(j*TAU/7)*t*1.21,.58+sin(t*PI)*1.68,sin(j*TAU/7)*t*1.21,.16,.31,.16,-1)
  else:make_landmark(prop,(i+page)%10)
  if i>0:
   var from=island_stop(i-1)
   var link=group(p,(pt.x+from.x)/2,.03,(pt.z+from.z)/2)
   link.rotation.y=atan2(from.x-pt.x,from.z-pt.z)
   var span=pt.distance_to(from)
   for j in int(span/.31):
    var z=j*.31-span/2+.14
    piece(link,"e7a859" if j%2 else "d88a45",0,.23,z,1.09,.19,.284,.046)
    if j%3==0:
     for d in [-1,1]:
      piece(link,"895239",d*.55,.32,z,.12,.58,.12)
      piece(link,"ffdf8c",d*.55,.64,z,.17,.11,.17,.044)
  if i%2==0:
   for d in [-1,1]:
    var edge=group(p,d*8.46,-.04,pt.z+1.14)
    round_plinth(edge,0,1.51,.29,"e8b86e")
    palm(edge,-d*.49,.2,.94)
 launch=group(p,0,-.13,-2.25)
 piece(launch,"fff1bb",0,.19,0,1.97,.44,1.02,.211)
 piece(launch,"327294",0,.48,0,1.34,.38,.79,.14)
 piece(launch,"ffb049",0,.72,0,1.51,.17,.86,.079)
 for d in [-1,1]:
  piece(launch,"eafafa",-.2,.013,d*.564,1.61,.042,.09).rotation.y=-.16*d
  for k in 3:piece(launch,"78c8d5",-.41+k*.41,.51,.397*d,.33,.229,.04)
 piece(launch,"ffdb68",0,.95,0,.073,.479,.073)
 piece(launch,"f54c3b",.19,1.09,0,.369,.19,.064)
 marker_bus=coach(p,0,0,0,1)
 marker_bus.scale=Vector3.ONE*.59
