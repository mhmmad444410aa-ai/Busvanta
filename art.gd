extends Node3D
var trim=0
const paints=["ff4956","1398fa","ff9311","9c60ed","12cd91","ed4baf","42dfec","e5dc36"]
const ink="193556"
const white="f0ebda"
var meshes={}
var mats={}
func group(p,x,y,z):
 var n=Node3D.new()
 p.add_child(n)
 n.position=Vector3(x,y,z)
 return n

func rounded(d,r):
 var s=SurfaceTool.new()
 s.begin(Mesh.PRIMITIVE_TRIANGLES)
 var h=d*.5
 var core=h-Vector3.ONE*r
 for a in 3:
  var b=(a+1)%3
  var c=(a+2)%3
  for signum in [-1,1]:
   for i in 5:
    for j in 5:
     for k in ([0,1,3,0,3,2] if signum<0 else [0,2,3,0,3,1]):
      var v=Vector3.ZERO
      v[a]=h[a]*signum
      for axis in [b,c]:
       var u=h[axis]
       v[axis]=[-u,-u+r*.45,-u+r,u-r,u-r*.45,u][i+k%2 if axis==b else j+(k>>1)]
      var q=v.clamp(-core,core)
      var normal=(v-q).normalized()
      s.set_normal(normal)
      s.add_vertex(q+normal*r)
 s.index()
 return s.commit()

func piece(p,col,x,y,z,w,h,l,r=0.0):
 var n=MeshInstance3D.new()
 var d=Vector3(w,h,l)
 var key=str(d,r)
 if not meshes.has(key):
  var m
  if r<0:
   m=SphereMesh.new()
   m.radial_segments=12
   m.rings=6
   m.radius=.5
   m.height=1
  elif r>0:
   m=rounded(d,min(r,min(w,min(h,l))*.48))
  else:
   m=BoxMesh.new()
   m.size=d
  meshes[key]=m
 n.mesh=meshes[key]
 if r<0:n.scale=d
 if not mats.has(col):
  var mat=StandardMaterial3D.new()
  mat.albedo_color=Color(col)
  mat.roughness=.63
  mats[col]=mat
 n.material_override=mats[col]
 p.add_child(n)
 n.position=Vector3(x,y,z)
 return n

var glass=ShaderMaterial.new()
var trees=[]
func coach(p,x,z,id,dir,yard=false,paired=false,body_type=-1):
 var n=group(p,x,0,z)
 n.rotation.y=PI if dir<0 else 0
 var col=paints[id]
 shade(n,0,.078,0,3.91,2.12)
 var wheels=[]
 var variant=id%3 if body_type<0 else body_type
 var upper=.34 if yard and variant==2 else 0.
 if upper:
  piece(n,"142e49",0,1.45,0,2.65,.376,1.19,.128)
  piece(n,col,0,1.63,0,2.68,.18,1.23,.086)
  for d in [-1,1]:
   for k in 5:piece(n,"5284a6",-.992+k*.49,1.454,.597*d,.418,.198,.02,.008)
   piece(n,"ffefb1",0,1.322,.618*d,2.42,.072,.023)
  piece(n,"295375",1.314,1.46,0,.044,.23,.95,.022)
  piece(n,"ffcf58",1.341,1.48,0,.021,.088,.42)
 if variant==1:n.scale=Vector3(.79,.91,1.02)
 if variant==2:n.scale=Vector3(1.05,1.05 if yard else 1.13,1.04)
 piece(n,ink,0,.24,0,2.58,.35,1.12,.16)
 piece(n,col,0,.53,0,2.78,.66,1.22,.19)
 piece(n,"132740",0,.8,0,2.69,.23,1.16,.09)
 glass.shader=preload("res://glass.gdshader")
 var windows=piece(n,"193556",0,.959,0,2.72,.44,1.196,.1)
 windows.material_override=glass
 windows.set_meta("mobile",true)
 for i in 4:
  var sx=-1.22+i*.62
  piece(n,ink,sx,.96,0,.062,.46,1.21)
  for sign_z in [-1,1]:
   piece(n,"488594",sx+.13,.9,.363*sign_z,.12,.28,.29,.046)
   piece(n,"f6cf89",sx+.13,1.036,.363*sign_z,.123,.071,.28,.031)
 var brakes=group(n,-1.335,.66,0)
 n.set_meta("brakes",brakes)
 for d in [-1,1]:
  piece(n,ink,1.231,.955,d*.517,.083,.46,.101)
  piece(n,"ffca44",1.21,.975,d*.671,.066,.047,.25)
  piece(n,"7ecee4",1.032,.966,d*.698,.016,.145,.095)
  piece(n,"962935",-1.327,.64,d*.531,.102,.19,.132,.041)
  var lamp=piece(brakes,"ff2821",0,0,d*.545,.116,.148,.157,.04)
  lamp.material_override.emission_enabled=true
  lamp.material_override.emission=Color("ff3925")
  lamp.material_override.emission_energy_multiplier=3.
  piece(n,"ffffbc",1.346,.638,.48*d,.058,.073,.139,.025)
 piece(brakes,"ff2821",-.018,.665,0,.058,.059,.72)
 brakes.hide()
 piece(n,col,0,1.23,0,2.72,.29,1.24,.15)
 piece(n,"326191",1.34,.91,0,.065,.42,.89,.03)
 if variant==1:
  piece(n,col,1.325,.55,0,.34,.49,1.13,.16)
  piece(n,"294363",1.465,.53,0,.085,.24,.65,.04)
  for d in [-1,1]:piece(n,"ffdf84",1.47,.58,d*.417,.061,.165,.21,.029)
 elif variant==2:
  for side in [-1,1]:
   piece(n,"223753",-.14,.51,.621*side,2.11,.25,.048,.021)
   for j in 5:piece(n,"5091ac",-1+j*.43,.539,.648*side,.376,.15,.021)
  for d in [-1,1]:
   piece(n,"244262",-.31,.45,.61*d,1.12,.235,.034,.016)
   for j in 3:piece(n,"487999",-.69+j*.38,.45,.63*d,.316,.155,.012)
   piece(n,"153251",-.39,.217,.595*d,.449,.439,.292,-1)
   piece(n,"adc1d6",-.39,.217,.73*d,.23,.23,.07,-1)
 for side in [-1,1]:
  piece(n,["f0ebda","ffd8f2","ffbd14","55ffcf"][trim],0,.52,.609*side,2.48,.075,.02)
  piece(n,ink,0,.788,.598*side,2.52,.049,.016)
  for j in 4:
   piece(n,"5783a1",-1+j*.63,1.069,side*.611,.49,.026,.016)
  piece(n,ink,.47,.68,side*.617,.34,.63,.022)
  var door=group(n,.47,.65,side*.64)
  door.set_meta("door",true)
  piece(door,"274769",0,0,0,.31,.7,.028)
  piece(door,"6494a8",0,.14,side*.021,.23,.36,.014)
  piece(n,"fff0b2",-1.16,.39,side*.605,.12,.08,.03)
  for end in [-1,1]:
   piece(n,ink,.85*end,.26,side*.58,.53,.53,.32,-1)
   var wheel=group(n,.85*end,.26,side*.717)
   wheels.append(wheel)
   piece(wheel,"c1d9ea",0,0,0,.31,.31,.06,-1)
   for k in 3:
    piece(wheel,"41516c",.092*cos(k*TAU/3),.092*sin(k*TAU/3),.03*side,.057,.057,.018,-1)
   pack_model(wheel,"rim"+str(side))
   piece(n,white if end>0 else "fe4141",1.376*end,.5,side*.38,.06,.14,.24,.03)
  piece(n,ink,1.12,.96,.698*side,.17,.21,.14,.06)
  if not paired:piece(n,white,.65,1.395+upper,side*.17,.6,.045,.15).rotation.y=side*.72
 if not paired:piece(n,white,.19,1.395+upper,0,.88,.045,.15)
 piece(n,Color(col).darkened(.23).to_html(false),-.74,1.389+upper,0,.87,.057,.76,.027)
 piece(n,Color(col).lightened(.27).to_html(false),-.74,1.426+upper,0,.82,.059,.7,.027)
 for t in [-1,1]:
  piece(n,Color(col).lightened(.28).to_html(false),.14,1.364+upper,.481*t,1.78,.048,.044,.019)
  piece(n,"ffdd82",1.23,1.297+upper,t*.45,.14,.08,.12,.03)
 for i in id+1:
  piece(n,ink,-1.025+i*(.55/maxi(1,id)),1.467+upper,0,.082,.035,.46)
 if variant==1:
  piece(n,"193556",1.24,1.344,0,.18,.064,.84,.031)
  if yard:
   for d in [-1,1]:
    piece(n,"f1f3d3",1.476,.573,d*.41,.051,.127,.168,.023)
    piece(n,"233452",-.67,1.405,.514*d,1.01,.063,.06,.023)
 elif variant==2:
  for d in [-1,1]:piece(n,"ffeb94",0,1.39+upper,d*.536,2.34,.046,.047)
 if variant==3:
  n.scale=Vector3(1.025,.94,1.)
  piece(n,"143959",1.32,.73,0,.129,.54,1.04,.055)
  piece(n,"8dfaea",1.392,.48,0,.035,.074,.95,.017)
  for d in [-1,1]:
   piece(n,"153453",0,1.309,d*.498,2.33,.158,.213,.067)
   piece(n,"6bffde",0,1.387,d*.507,2.21,.036,.085,.016)
   piece(n,"15294c",-.48,.425,d*.602,1.46,.246,.058,.027)
   for j in 4:piece(n,"63f8ce",-.93+j*.205,.426,d*.639,.096,.18,.019).rotation.z=-.48
 elif variant==4:
  n.scale=Vector3(.87,1.04,1.)
  piece(n,"fff1bd",1.26,.599,0,.467,.49,1.13,.169)
  piece(n,col,1.287,.756,0,.366,.224,1.134,.104)
  piece(n,"3b4151",1.491,.533,0,.028,.195,.551)
  for d in [-1,1]:
   piece(n,"fff1bd",0,.686,d*.61,2.43,.181,.042,.019)
   piece(n,"fff3ba",1.462,.612,d*.411,.099,.176,.17,-1)
   piece(n,"693d35",-.29,1.398,d*.478,1.95,.079,.066,.03)
   for j in 4:piece(n,"ffc255",-.953+j*.456,1.425,d*.48,.093,.093,.087,.032)
 elif variant==5:
  n.scale=Vector3(1.04,1.075,1.)
  piece(n,"153854",1.297,1.089,0,.186,.532,1.014,.088).rotation.z=.21
  piece(n,"67b3dc",1.372,1.075,0,.05,.295,.926,.023).rotation.z=.21
  for d in [-1,1]:
   piece(n,"112d47",-.158,.491,d*.607,1.974,.324,.051,.024)
   for j in 3:piece(n,"77a6c0",-.727+j*.408,.49,d*.632,.355,.207,.023,.01)
   for j in 5:piece(n,"acdfee",-1.045+j*.48,1.365,d*.504,.38,.04,.13,.019)
 n.set_meta("wheels",wheels)
 return n

func person(p,x,z,id,style=0):
 var n=group(p,x,.21,z)
 shade(n,0,.01,0,.77,.69)
 var legs=[]
 var arms=[]
 n.scale=Vector3(1.12,1.26,1.22)
 var skin=["f0ae7d","b96a46","e5a26c","8e503b"][style]
 var head=group(n,0,.47,0)
 head.rotation.x=-.51
 n.set_meta("head",head)
 n.set_meta("style",style)
 n.scale.y*=[1.,1.054,.96,1.075][style]
 for side in [-1,1]:
  var leg=group(n,side*.082,.21,0)
  var arm=group(n,side*.17,.4,0)
  piece(leg,ink,0,-.103,.012,.14,.21,.16,-1)
  piece(arm,paints[id],0,-.11,0,.11,.24,.14,-1)
  piece(leg,"ffefd7",0,-.184,.042,.142,.08,.208,-1)
  piece(arm,skin,0,-.214,.011,.091,.107,.108,-1)
  piece(leg,"263452",0,-.186,.122,.115,.025,.021)
  pack_model(leg,"shoe")
  piece(arm,"fcefcd",0,-.172,.008,.113,.038,.137,-1)
  if style==1 and side==1:
   piece(arm,"482c32",0,-.27,0,.036,.123,.101,.017)
   piece(arm,"a14c32",0,-.336,0,.12,.146,.239,.038)
   piece(arm,"ffce56",.062,-.326,0,.015,.041,.062)
  pack_model(arm,str("sleeve",id,style,side))
  piece(n,"263852",side*.096,.356,.106,.038,.191,.03)

  legs.append(leg)
  arms.append(arm)
 piece(n,"263852",0,.344,-.147,.29,.284,.14,.061)
 piece(n,"ffb438",0,.329,-.214,.184,.036,.03)
 piece(n,"fff6db",0,.387,.142,.055,.088,.021)
 piece(n,"182f4c",0,.423,.134,.197,.053,.042,-1)
 piece(n,paints[id],0,.32,0,.35,.39,.29,-1)
 if style==0:
  piece(n,"fff0be",0,.425,0,.358,.071,.302,-1)
  piece(n,"ffae21",.082,.34,.137,.059,.167,.036,.016).rotation.z=-.29
 elif style==2:
  piece(n,"3a2a48",0,.338,.142,.037,.297,.036).rotation.z=.91
  piece(n,"74dfdb",.095,.276,.16,.132,.092,.035,.017)
 elif style==3:
  piece(n,"243546",0,.33,.085,.341,.289,.135,.058)
  for d in [-1,1]:piece(n,"ffdb8a",d*.124,.362,.143,.03,.196,.032).rotation.z=-d*.28
 piece(n,"fff2c4",0,.307,.146,.028,.206,.019)
 piece(n,"f4b54b",0,.215,.13,.102,.047,.028,.01)
 for d in [-1,1]:piece(head,ink,d*.087,.567,.184,.048,.065,.041,-1)
 for d in [-1,1]:
  piece(head,"f5edcf",d*.088,.58,.202,.015,.015,.014,-1)
  piece(head,"d9785c",d*.125,.526,.148,.048,.028,.03,-1)
  piece(head,"6e3e3e",d*.018,.5,.183,.047,.015,.014,-1).rotation.z=d*.29
 for d in [-1,1]:piece(head,skin,d*.185,.55,.031,.078,.105,.092,-1)

 piece(head,skin,0,.59,0,.4,.41,.4,-1)
 piece(head,paints[id],0,.7,0,.46,.32,.47,-1)
 piece(head,paints[id],0,.672,.178,.397,.05,.145,-1)
 for i in id+1:piece(head,ink,(i-id*.5)*.057,.859,0,.032,.012,.12)
 for d in [-1,1]:
  piece(head,"422338",d*.173,.617,.052,.069,.098,.118,-1)
  if style==1:
   piece(head,"10203c",d*.086,.569,.195,.162,.098,.047,.021)
   piece(head,"7ce1eb",d*.086,.594,.222,.074,.015,.01)
  if style==2:
   piece(head,"253d65",d*.198,.58,0,.08,.157,.143,-1)
   piece(head,"ffb534",d*.226,.577,0,.052,.107,.09,-1)
  if style==3:piece(head,"ffe9b7",d*.158,.746,.123,.071,.044,.109,-1)
 if style==1:piece(head,ink,0,.577,.206,.103,.026,.024)
 if style==3:piece(head,"412639",0,.477,.125,.259,.093,.088,-1)
 for part in head.get_children():part.position.y-=.47
 pack_model(head,str("face",id,style))
 n.set_meta("legs",legs)
 n.set_meta("arms",arms)
 pack_model(n,str("person",id,style))
 return n

func tree(x,z,k):
 var n=group(self,x,.2,z)
 trees.append(n)
 n.scale=Vector3.ONE*k
 piece(n,"80534a",0,.79,0,.24,1.64,.24,.1)
 piece(n,"148969",0,1.55,0,1.65,1.65,1.63,-1)
 piece(n,"49bc61",-.2,1.9,0,1.45,1.31,1.57,-1)
 piece(n,"86d94d",-.28,2.19,-.13,1.1,.84,1.14,-1)
 piece(n,"49bd56",.51,1.66,.37,.84,.91,.93,-1)

var fountain_jets=[]
func town():
 piece(self,"62b596",0,-.21,0,40,.4,65)
 var drains=group(self,0,0,0)
 for side in [-1,1]:
  for j in 18:
   var z=-6+j*1.11
   piece(drains,"f1b043",7.76*side,.023,z,.082,.026,1.09)
   piece(drains,"354355",7.59*side,.025,z,.156,.03,.46)
   for k in 4:piece(drains,"788694",7.59*side,.044,z+.105*k-.16,.13,.015,.031)
 pack_model(drains,"drains")
 piece(self,"485777",0,-.051,4,16.3,.1,23)
 piece(self,"586988",0,-.02,4.18,10.62,.06,13.74,.025)
 for i in 3:
  var x=(i-1)*3.98
  piece(self,"8aa6bc",x,.017,-5.5,3.34,.04,1.86,.018)
  piece(self,"334764",x,.044,-5.5,3.19,.02,1.71)
  for d in [-1,1]:
   piece(self,"ffb23b",x+1.57*d,.06,-5.5,.09,.02,1.2)
 for side in [-1,1]:
  piece(self,"b2c4cd",side*10,.05,0,4,.29,32)
  for i in 11:
   var z=i*2.37-8
   piece(self,"aac0cb",side*7.97,.08,z,.25,.24,2.31)
   piece(self,"328e73",side*8.72,.33,z,1.31,.51,2.25,.22)
   tree(side*8.46,z,.81+i%3*.14)
   piece(self,"b0c4ce",side*5.59,.021,z,.064,.02,.98)
  for i in 6:piece(self,"e0e1cb",6.52*side,.02,5.93+i*.18,1.6,.03,.087)
 for z in [-11,11]:
  piece(self,"95acbe",0,.03,z,16,.29,8.6)
  for i in 16:
   for j in 4:piece(self,"afc5ce",i-7.5,.18,z-1.75+j,.98,.04,.97)
 for i in 30:
  piece(self,"ffc052" if i%2==0 else ink,i*.52-7.54,.14,-6.77,.5,.23,.21)
 var platform=group(self,0,0,0)
 for d in [-1,1]:
  for j in 5:
   piece(platform,"fceaca",d*6.33,.035,-6.49+j*.241,1.52,.027,.115)
  for j in 4:
   piece(platform,"155275",d*(5.1+j*.49),.48,-8.35,.13,.83,.13)
   piece(platform,"ffae31",d*(5.1+j*.49),.9,-8.35,.15,.17,.15)
 for i in 43:piece(platform,"ffd061",-6.93+i*.33,.224,-6.98,.267,.043,.125)
 for x in [-3.98,0,3.98]:
  piece(platform,"142d45",x,1.54,-8.91,2.87,2.39,.21)
  for d in [-1,1]:
   piece(platform,"419fb8",x+d*.586,1.31,-8.785,1.074,1.944,.069)
   piece(platform,"ffd771",x+d*.13,1.16,-8.694,.06,.5,.062)
  piece(platform,"fada7e",x,2.38,-8.69,2.41,.123,.14)
 pack_model(platform,"concourse")
 for i in 7:
  var x=i*2.4-7.2
  piece(self,"235170",x,1.32,-10.27,2.43,2.61,2)
  for j in 3:
   piece(self,"4985a3",x-.78+j*.78,1.38,-9.24,.68,2.16,.08)
  piece(self,"ffae44",x,1.2,-8.97,.18,2.33,.19)
  piece(self,"185172",x,2.58,-9.97,2.44,.33,3.4,.14)
  piece(self,"0e999c",x,2.81,-9.97,2.41,.23,3.4,.11)
  for j in 4:piece(self,"36c5bd",x-1+j*.6,2.95,-9.96,.072,.08,3.22)
  piece(self,"ffbb4c",x,2.5,-8.26,2.41,.1,.11)
 for i in 2:
  for side in [-1,1]:
   var x=side*(3.65+i*3.1)
   piece(self,"e1d5bc",x,.33,8.66,3.02,.54,2.66,.23)
   piece(self,"239f65",x,.68,8.66,2.87,.46,2.48,.22)
   tree(x,8.78,1.16 if i else .91)
   for j in 7:
    piece(self,["ffae22","ffe4b9","ff5370"][j%3],x-1+j*.33,.93,7.76,.24,.21,.25,-1)
 for i in 3:
  var m=CylinderMesh.new()
  m.top_radius=[1.91,1.68,.42][i]
  m.bottom_radius=m.top_radius
  m.height=[.62,.64,1.1][i]
  var pool=piece(self,["e3cfaf","24b3d5","ecdfc2"][i],0,.21,9,1,1,1)
  pool.mesh=m
 for j in 8:
  var a=j*PI/4
  for k in 7:
   var t=k/6.0
   fountain_jets.append(piece(self,"69e2ef",cos(a)*t*1.34,.76+sin(t*PI)*.89,sin(a)*t*1.34+9,.135,.24,.135,-1))

func shade(p,x,y,z,w,d):
 if not mats.has("ao"):
  var ramp=Gradient.new()
  ramp.colors=PackedColorArray([Color("071327cf"),Color("071327a0"),Color("07132700")])
  ramp.offsets=PackedFloat32Array([0,.52,1])
  var tex=GradientTexture2D.new()
  tex.gradient=ramp
  tex.fill=GradientTexture2D.FILL_RADIAL
  tex.fill_from=Vector2(.5,.5)
  tex.fill_to=Vector2(1,.5)
  var mat=StandardMaterial3D.new()
  mat.albedo_texture=tex
  mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  mats.ao=mat
 var n=MeshInstance3D.new()
 p.add_child(n)
 n.mesh=PlaneMesh.new()
 n.scale=Vector3(w*.5,1,d*.5)
 n.position=Vector3(x,y,z)
 n.material_override=mats.ao
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func promenade():
 piece(self,"1ba4c8",0,.04,15,32,.3,7)
 for j in 50:
  piece(self,"63d8e1",fmod(j*3.726,20)-10,.206,11.8+fmod(j*2.41,4),.36+j%4*.2,.02,.065)
 for j in 25:
  piece(self,"8b694f",j*.8-9.6,.32,11.45,.76,.29,.36,.07)
  if j%2==0:
   piece(self,ink,j*.8-9.6,.77,11.45,.16,1.1,.16,.055)
   piece(self,white,j*.8-9.6,1.35,11.45,.22,.14,.22,.05)
 piece(self,ink,0,1.08,11.45,20,.1,.1)
 for j in 9:
  var x=-10+j*2.6
  tree(x,-13,.87+j%3*.15)
  piece(self,"369579",x,.43,-12.9,2.64,.87,2.22,.34)
 for side in [-1,1]:
  for z in [7.36,-7.87]:
   var x=side*6.44
   piece(self,ink,x,1.18,z,.1,2.2,.1)
   piece(self,ink,x,.38,z,.3,.47,.3,.09)
   piece(self,"ffefac",x,2.25,z,.4,.58,.4,.13)
   piece(self,ink,x,2.57,z,.53,.15,.53,.07)
  for i in 2:
   var x=side*(3.49+i*3.34)
   shade(self,x,.22,10.47,2.87,1.12)
   for k in [-1,1]:piece(self,ink,x+k*.84,.44,10.47,.14,.51,.5)
   for k in 3:piece(self,"d58140",x,.69,10.21+k*.19,2.26,.13,.16,.05)
   piece(self,"ffac59",x,.99,10.15,2.26,.37,.11,.04)

func build_hero():
 var root=group(self,0,0,-3.8)
 var n=coach(root,-.32,0,0,1)
 n.scale=Vector3.ONE*1.25
 piece(n,"132542",1.386,.89,0,.04,.51,1.01,.018)
 piece(n,"245480",1.415,.882,0,.033,.367,.935,.016)
 piece(n,"122844",1.397,1.168,0,.08,.16,.83,.036)
 for j in 10:
  piece(n,"ffba39",1.441,1.164,j*.065-.3,.01,.061,.038)
 for side in [-1,1]:
  piece(n,"122338",1.445,.748,side*.225,.021,.022,.32).rotation.x=.23
  piece(n,"fff5cd",1.406,.482,side*.378,.065,.113,.198,.03)
  piece(n,"ffac28",1.395,.4,side*.38,.045,.032,.17)
  piece(n,"6ca4b7",1.436,.894,side*.218,.012,.31,.052).rotation.x=.45
  piece(n,"142539",1.3,1.013,side*.67,.11,.05,.31,.02)
  piece(n,"17304a",1.34,.95,side*.801,.095,.21,.124,.04)
  for j in [-1,1]:
   for r in 5:
    piece(n,"4e6d93",.85*j+.079*cos(r*TAU/5),.26+.079*sin(r*TAU/5),side*.749,.034,.034,.018,-1)
   piece(n,"203851",.85*j,.26,side*.749,.078,.078,.022,-1)
  for k in 4:
   piece(n,"4a7697",-1.06+.63*k,.9,side*.621,.073,.32,.014).rotation.z=-.39
 piece(n,"1c314a",1.378,.306,0,.12,.144,.97,.056)
 piece(n,"ffbe32",1.448,.32,0,.023,.093,.328)
 for j in 3:piece(n,"1e3552",1.4,.463+.053*j,0,.022,.027,.437)
 for i in 3:
  var p=person(root,-1.33+i*.65,1.23,i+1)
  p.rotation.y=.4+i*.34
  p.position.y=.03
  var bob=create_tween().set_loops()
  bob.tween_property(p,"position:y",.1,.41+i*.08).set_trans(Tween.TRANS_SINE)
  bob.tween_property(p,"position:y",.03,.41+i*.08).set_trans(Tween.TRANS_SINE)
 return root

var ferry
var waves=[]
func palm(root,x,z,h):
 var tree_root=group(root,x,0,z)
 tree_root.scale=Vector3.ONE*h
 for j in 9:
  var t=j*.31
  var seg=piece(tree_root,"a16542" if j%2 else "b77c52",t*t*.045,t,0,.185,.39,.19,.08)
  seg.rotation.z=-t*.09
 for i in 9:
  var branch=group(tree_root,.31,2.64,0)
  branch.rotation.y=i*TAU/9
  for j in 6:
   var u=j*.21
   var rise=.77+(i%3)*.32
   var leaf=piece(branch,["03856d","20b76a","78ce45"][i%3],u,rise*u-1.05*u*u,0,.34,.099,.42-.056*j,.045)
   leaf.rotation.z=atan(rise-2.1*u)
 for j in 3:piece(tree_root,"ae6034",.13+j*.16,2.55,.12,.24,.29,.27,-1)

func coast():
 var root=group(self,60,0,0)
 for i in 50:
  var tint=Color("ffdc94").lerp(Color("4cbffa"),clamp(i/19.,0.,1.))
  piece(root,tint.to_html(false),0,-4+i*.27,-18,38,.28,.05)
 for j in 6:
  var x=-6+j*2.6
  var y=.39+(j%3)*.21
  for k in 4:piece(root,"ffeed3",x+.32*k,y,-15,1.2,.39+sin(k)*.4,.53,-1)
 piece(root,"28b6ce",0,-.31,-9,35,.28,16)
 piece(root,"458296",0,-.05,-12,30,.45,4.2)
 piece(root,"53a397",0,.18,-10.1,30,.25,.55,.12)
 for i in 31:
  var x=i*.55-8.25
  var h=.35+fmod(i*1.78,1.13)
  piece(root,["78b6ce","4b9fbf","67a6cf","b6c3cf"][i%4],x,h*.5,-11-i%3,.73,h,.9,.064)
  for j in 3:piece(root,"afdeeb",x-.21+j*.21,h*.5,-10.53-i%3,.068,h*.83,.05)
  if i%4==1:piece(root,"639db7",x,h,-11-i%3,.068,.82,.07)
 for i in 32:
  var x=-6+fmod(i*7.314,12)
  waves.append(piece(root,"91ede3",x,-.15,-3-fmod(i*3.247,6),.21+i%4*.12,.04,.07))
 for i in [-1,1]:
  var x=i*1.87
  piece(root,"dc6544",x,.73,-7,.17,2.1,.25,.05)
  piece(root,"ffb35d",x,1.78,-7,.19,.09,.3,.03)
 for i in 41:
  var x=-4+i*.2
  var h=.66+1.05*pow(minf(abs(x)/1.87,2-abs(x)/1.87),2)
  piece(root,"e66d42",x,h,-7,.24,.06,.11).rotation.z=atan(sign(x)*sign(1.87-abs(x))*sqrt(h-.66))
  piece(root,"ffb16b",x,(h+.45)*.5,-7,.025,h-.45,.04)
 piece(root,"f17850",0,.44,-7,14,.15,.38)
 ferry=group(root,0,-.12,-5.5)
 piece(ferry,white,0,.09,0,1.44,.25,.46,.12)
 piece(ferry,"1b638c",0,.25,0,1.13,.19,.41,.08)
 piece(ferry,"ffdf9b",0,.35,0,1.14,.07,.43,.03)
 piece(ferry,white,0,.47,0,.51,.19,.35,.05)
 piece(root,"4e5057",0,-.123,15,24,.24,34)
 for i in 30:
  for z in [7.1,11.35,15.4]:piece(root,"abaa96",i*.87-13,.002,z,.45,.012,.084)
 for z in [16.1,16.32]:piece(root,"ebae40",0,.004,z,23,.012,.079)
 piece(root,"e5c296",0,.018,-2.44,16,.2,1.37)
 for i in 25:
  var x=i*.5-6
  piece(root,"1b5473",x,.29,-2.97,.044,.48,.06)
  piece(root,"f4dbb0",x,.127,-1.77,.488,.08,.16)
 piece(root,"114666",0,.53,-2.97,16,.081,.09)
 for x in [-2.98,2.92]:
  palm(root,x,-2.1,1.12)
  for i in 5:piece(root,"3cb369",x-.5+i*.22,.24,-2,.52,.69,.6,-1)
 for i in 8:piece(root,"ffb647",i-4,.01,1.8,.61,.02,.069)
 var n=build_hero()
 n.position=Vector3(60.16,0,-.28)
 n.rotation.y=-.43
 n.scale=Vector3.ONE*1.11
 return n
var packed_models={}
func pack_model(root,key):
 var st=SurfaceTool.new()
 var cached=packed_models.has(key)
 if not cached:st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for child in root.get_children():
  if not child is MeshInstance3D or child.material_override==mats.get("ao"):continue
  if child.has_meta("mobile"):continue
  if not cached:
   var data=child.mesh.surface_get_arrays(0)
   var normal_basis=child.transform.basis.inverse().transposed()
   var shade_color=child.material_override.albedo_color
   var vertices=data[Mesh.ARRAY_VERTEX]
   var normals=data[Mesh.ARRAY_NORMAL]
   for index in data[Mesh.ARRAY_INDEX]:
    st.set_color(shade_color)
    st.set_normal((normal_basis*normals[index]).normalized())
    st.add_vertex(child.transform*vertices[index])
  child.free()
 if not cached:
  st.index()
  var material=StandardMaterial3D.new()
  material.vertex_color_use_as_albedo=true
  material.vertex_color_is_srgb=true
  material.roughness=.62
  if key.begins_with("bus") or key.begins_with("pair"):
   material.roughness=.29
   material.metallic=.085
   material.metallic_specular=.68
  st.set_material(material)
  packed_models[key]=st.commit()
 var batch=MeshInstance3D.new()
 root.add_child(batch)
 batch.mesh=packed_models[key]
 root.set_meta("shell",batch)

var platform_lights=[]
var city_lights
func terminal_detail():
 city_lights=group(self,0,0,0)
 var canopy=group(self,0,0,0)
 for d in [-1,1]:
  for j in 6:
   var x=d*(.6+j*1.28)
   piece(canopy,"132d4b",x,2.437,-8.16,1.24,.262,.176,.068)
   var strip=group(self,x,2.459,-8.047)
   platform_lights.append(strip)
   piece(strip,"4ce6cd",0,0,0,1.05,.082,.078,.029)
  for j in 4:
   var x=d*(1.1+j*1.84)
   piece(canopy,"143452",x,2.964,-10.64,1.69,.145,1.21,.062)
   for k in 4:piece(canopy,"467099",x+(k-1.5)*.382,3.041,-10.64,.342,.064,1.07,.029)
 pack_model(canopy,"canopy9")
 for x in [-3.98,0,3.98]:
  var panel=group(self,x,.085,-5.5)
  var label=Label3D.new()
  panel.add_child(label)
  label.text=["01","02","03"][int(round(x/3.98))+1]
  label.font_size=92
  label.pixel_size=.011
  label.rotation.x=-PI/2
  label.modulate=Color("a9c8d9")
  label.outline_size=0
  for side in [-1,1]:
   for end in [-1,1]:
    piece(panel,"4ce6cd",side*1.34,0,end*.78,.48,.034,.082)
    piece(panel,"4ce6cd",side*1.54,0,end*.62,.08,.036,.37)
   for i in 3:piece(panel,"56768b",side*(.86+i*.144),0,0,.065,.036,.55).rotation.y=-.42
 for side in [-1,1]:
  for j in 6:
   for d in [-1,1]:
    piece(self,"91afc3",side*6.46+d*.195,.015,-1.77+j*2.23,.51,.025,.093).rotation.y=-d*.75
  for k in 5:
   piece(self,"2b4766",side*(5.8+k*.39),.48,-9.11,.29,.5,.29,.09)
  for j in 3:
   var z=-6.1+j*5.95
   var x=side*7.67
   piece(self,"1d3d54",x,1.31,z,.11,2.7,.11)
   piece(self,"1d3d54",x-.34*side,2.65,z,.79,.127,.105)
   piece(self,"ffdc8b",x-.73*side,2.68,z,.42,.15,.26,.07)
   var lamp=OmniLight3D.new()
   city_lights.add_child(lamp)
   lamp.position=Vector3(x-.74*side,1.91,z)
   lamp.light_color=Color("ffa14e")
   lamp.light_energy=2.6
   lamp.omni_range=4.7
 for i in 11:
  var x=(i-5)*1.62
  var h=1.8+fmod(1.77*i,2.9)
  piece(self,"334c70",x,h*.5,-14.11,1.59,h,2.37,.11)
  piece(self,"577694",x,h,-14.11,1.56,.15,2.35,.07)
  for j in 3:
   for k in 3:
    piece(self,"ffcb66" if (i+j+k)%3==0 else "789bb3",x-.45+j*.45,h-.5-k*.58,-12.919,.29,.39,.041)
 for j in 3:
  var light=OmniLight3D.new()
  city_lights.add_child(light)
  light.position=Vector3((j-1)*4.77,2.65,-7.6)
  light.light_color=Color("68deff")
  light.omni_range=5
  light.light_energy=2
 for col in ["4ce6cd","ffdc8b","ffcb66","ffbb4c","69e2ef","ffefac"]:
  mats[col].emission_enabled=true
  mats[col].emission=Color(col)
  mats[col].emission_energy_multiplier=.36

func set_district(index):
 city_lights.visible=index==2
 var mapping={
 "485777":["3b475f","4b5965","161d38"],
 "586988":["526580","506368","222f52"],
 "8aa6bc":["213c54","164f5a","1c2945"],
 "334764":["304c67","285566","151d42"],
 "0e999c":["187e96","bd5737","4b3590"],
 "36c5bd":["38adc5","e58047","8b62d9"],
 "ffbb4c":["ffbb4c","ffda80","32ffcf"],
 "95acbe":["95acbe","e5b978","394360"],
 "afc5ce":["afc5ce","ffd099","465375"],
 "86d94d":["86d94d","ffbb48","387980"],
 "49bc61":["49bc61","e47639","235467"],
 "148969":["148969","bc5145","12355a"],
 "239f65":["239f65","aca04f","1f4761"],
 "24b3d5":["24b3d5","25bbbb","3b4cd9"],
 "1ba4c8":["1ba4c8","33bba2","151936"]}
 for key in mapping:mats[key].albedo_color=Color(mapping[key][index])


func passenger_idle(p,time,phase):
 var head=p.get_meta("head")
 var style=p.get_meta("style")
 var t=time+phase*.72
 var look=sin(t*1.42)
 var gesture=pow(maxf(0.,cos(t*1.16)),9.)
 head.rotation.y=.25*look
 head.rotation.x=-.52+.041*sin(t*3.2)+(.18*gesture if style==2 else 0.)
 head.rotation.z=look*.051
 var arms=p.get_meta("arms")
 arms[0].rotation.x=.064*look
 arms[1].rotation.x=-.076*look-gesture*[1.97,.14,1.35,.9][style]
 arms[1].rotation.z=gesture*(.29+.21*sin(t*14.)) if style==0 else 0.
