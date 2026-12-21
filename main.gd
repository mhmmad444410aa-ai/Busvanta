extends "res://district.gd"
var cam=Camera3D.new()
var hud=Control.new()
var fleet=[]
var line=[]
var board=[]
var dirs=[]
var queue=[]
var busy=false
var level=1
var history=[]
var coins=0
func _ready():
 add_child(cam)
 cam.projection=Camera3D.PROJECTION_ORTHOGONAL
 cam.keep_aspect=Camera3D.KEEP_WIDTH
 cam.size=16.45*maxf(1.,get_viewport().get_visible_rect().size.x/540.)
 cam.position=Vector3(0,24,14)
 cam.rotation_degrees=Vector3(-59,0,0)
 cam.position=cam.transform.basis.z*28+Vector3(0,.56,1.71)
 var env=Environment.new()
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("e2eeff")
 env.ambient_light_energy=.36
 cam.environment=env
 var sun=DirectionalLight3D.new()
 add_child(sun)
 sun.rotation_degrees=Vector3(-52,-32,0)
 sun.light_energy=.421
 sun.light_color=Color("fff2de")
 sun.shadow_enabled=true
 sun.shadow_blur=1.75
 sun.shadow_opacity=.62
 sun.directional_shadow_max_distance=55
 town()
 promenade()
 terminal_detail()
 for prop in get_children():
  if prop is Node3D and prop!=cam and prop.position.z>=6.69 and abs(prop.position.x)<8.01:
   prop.position.z+=7.22
 var lanes=group(self,0,0,0)
 for d in [-1,1]:
  for j in 6:
   for k in [-1,1]:piece(lanes,"90acbf",d*(.82+j*.99),.033,11.92+k*.124,.39,.021,.068).rotation.y=k*d*.71
  for j in 17:piece(lanes,"f4cc76",d*7.73,.029,-5+j*1.07,.068,.017,.78)
  for j in 6:piece(lanes,"9aabbf",d*(.41+j*.93),.023,-3.30,.46,.025,.055)
  for j in 6:piece(lanes,"fff0b9",d*6.41,.026,12.68+j*.182,1.75,.022,.092)
 pack_model(lanes,"arrows")
 hero=coast()
 add_child(hud)
 hud.size=Vector2(540,960)
 hud.mouse_filter=Control.MOUSE_FILTER_IGNORE
 configure()
 get_viewport().size_changed.connect(configure)
 base_camera=cam.position
 trim=profile.skin
 for i in profile.build:add_build(i,false)
 var args=OS.get_cmdline_user_args()
 if OS.has_feature("editor") and args.has("inspect"):
  await inspect_build(args)
  return
 fast=args.has("auto") and OS.has_feature("editor")
 if fast:
  await test()
  return
 if args.has("photo") and OS.has_feature("editor"):
  if args.has("local"):profile.lang=1
  start()
  if args.has("pause"):menu()
  if args.has("stats"):
   home()
   stats()
  if args.has("options"):
   home()
   settings(home)
  if args.has("sort"):choose(3)
  if args.has("pairs"):choose(4)
  if args.has("second"):
   level=2
   start()
  if args.has("city"):
   level=38
   mode=2
   start()
  if args.has("won"):
   fast=true
   for step in solution.duplicate():await attempt(step)
   fast=false
   levels()
  if args.has("map"):
   levels()
  if args.has("routes"):
   home()
   routes()
  if args.has("home"):home()
  if args.has("arabic"):
   profile.lang=1
   home()
  if args.has("ar"):
   profile.lang=1
   settings.bind(home).call()
  await get_tree().create_timer(.4).timeout
  get_viewport().get_texture().get_image().save_png("/tmp/game.png")
  get_tree().quit()
 else:home()

func badge(b,kind,x):
 var icon=preload("res://badge.gd").new()
 icon.kind=kind
 icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
 b.add_child(icon)
 icon.position=Vector2(x,b.size.y/2)
func button(title,x,y,w,action=Callable(),colour="18335b",size=20):
 var b=Button.new()
 hud.add_child(b)
 b.text=title
 b.position=Vector2(x,y)
 b.custom_minimum_size=Vector2(w,58)
 b.size=b.custom_minimum_size
 var font=FontVariation.new()
 font.base_font=preload("res://Nunito.ttf")
 font.variation_opentype={ 2003265652:950 }
 font.fallbacks=[preload("res://Arabic.ttf"),preload("res://Chinese.otf"),ThemeDB.fallback_font]
 if profile.lang==1:b.text_direction=Control.TEXT_DIRECTION_RTL
 b.add_theme_font_override("font",font)
 b.add_theme_font_size_override("font_size",size)
 for state in ["normal","hover","pressed","focus"]:
  var style=StyleBoxFlat.new()
  style.bg_color=Color(colour).lightened(.06 if state=="hover" else 0)
  style.set_corner_radius_all(22)
  style.border_color=Color(colour).darkened(.32)
  style.border_width_bottom=5 if action.is_valid() else 0
  style.shadow_size=2
  style.shadow_offset=Vector2(0,3)
  style.shadow_color=Color("13255056")
  b.add_theme_stylebox_override(state,style)
 b.add_theme_color_override("font_color",Color.WHITE)
 b.add_theme_color_override("font_outline_color",Color(colour).darkened(.32))
 b.add_theme_constant_override("outline_size",0)
 b.focus_mode=Control.FOCUS_NONE
 b.pivot_offset=b.size/2
 if action.is_valid():
  b.button_down.connect(func():b.scale=Vector2.ONE*.94)
  b.button_up.connect(func():create_tween().set_trans(Tween.TRANS_BACK).tween_property(b,"scale",Vector2.ONE,.2))
  b.pressed.connect(func():
   if not busy:
    tone(480)
    action.call())
 else:b.mouse_filter=Control.MOUSE_FILTER_IGNORE
 return b
func tone(freq):
 if not profile.sound or fast:return
 var player=AudioStreamPlayer.new()
 add_child(player)
 var sound=AudioStreamWAV.new()
 sound.mix_rate=22050
 var data=PackedByteArray()
 var count=9700 if freq==250 else 3400
 for i in count:
  var u=float(i)/count
  var phase=i*TAU*freq/22050.
  var value=sin(phase*(1.14-.2*u))+.27*sin(phase*2.05)
  if freq==250:value=.5*sin(phase*(.28+.22*u))+.25*sin(phase*.83)
  data.append(int(31*value*min(1.,u*32.)*(1.-u)*(1.-u))&255)
 sound.data=data
 player.stream=sound
 player.finished.connect(player.queue_free)
 player.play()
var puzzle=preload("res://puzzle.gd").new()
const Save=preload("res://saves.gd")
var profile=Save.read()
var state
var mode=0
var screen=""
var daily=""
var used=false
var solution
var message
var focus_bus=-1
var build_parts=[]
var base_camera
var clock=0.0
var fast=false
var selected=-1
var languages=["English","العربية","Português","Русский","Türkçe","简体中文"]
func _process(delta):
 clock+=delta
 if screen=="":
  for k in platform_lights.size():
   var light=platform_lights[k]
   light.scale.x=.45+.55*pow(.5+.5*cos(k*.7-clock*3.2),3.)
  for k in crossing_lamps.size():
   crossing_lamps[k].scale=Vector3.ONE*(1.+.19*sin(clock*6.+k*.23))
 if screen=="map":
  launch.rotation.z=.046*sin(clock*2.4)
  marker_bus.position.y=.655+.054*sin(clock*3.6)
 if screen=="side" and not busy:float_decks(clock)
 for tree_node in trees:
  tree_node.rotation.z=.026*sin(clock*1.85+tree_node.position.x*.36+tree_node.position.z*.27)
 if screen=="map" or screen=="routes":
  if screen=="routes":
   cam.rotation_degrees.y=-17+sin(clock*.21)*3
   cam.position=cam.transform.basis.z*30+Vector3(-70,.5,0)
  launch.position.x=-direction*(3.27+1.63*sin(clock*.46)) if screen=="routes" else 1.9*sin(clock*.42)
  launch.position.y=-.16+.049*sin(clock*3.4)
 if screen=="home":
  cam.rotation_degrees.y=sin(clock*.43)*2
  ferry.position.x=sin(clock*.25)*3.1
  for i in waves.size():waves[i].position.y=-.166+.027*sin(clock*2+i)
  cam.position=cam.transform.basis.z*20+Vector3(60,.66,0)
 for i in line.size():
  if is_instance_valid(line[i]) and line[i].visible and not busy:
   passenger_idle(line[i],clock,i)
   line[i].position.y=.23+.027*sin(clock*4+i*.71)
 if focus_bus>=0 and not busy:
  fleet[focus_bus].position.y=.065+.065*sin(clock*7)
  for k in guide.size():guide[k].scale=Vector3.ONE*(.14+.087*pow(.5+.5*cos(k*.79-clock*9),3))
func clear_ui():
 for child in hud.get_children():
  hud.remove_child(child)
  child.queue_free()
func configure():
 if screen=="side":cam.size=16.6*maxf(1.,get_viewport().get_visible_rect().size.x/540.)
 if screen=="" and mode<3:cam.size=16.45*maxf(1.,get_viewport().get_visible_rect().size.x/540.)
 hud.position=(get_viewport().get_visible_rect().size-Vector2(540,960))*.5
func gamekey():
 return daily if daily!="" else str(mode,"-",level)
func start():
 hero.hide()
 set_district(mode if mode<3 else 0)
 screen=""
 cam.size=16.45*maxf(1.,get_viewport().get_visible_rect().size.x/540.)
 cam.rotation_degrees=Vector3(-59,0,0)
 cam.position=base_camera
 history.clear()
 used=false
 if mode>=3:
  refresh_gates()
  side_start()
  return
 place_landmark(level)
 if mode==0:
  var palette=(level-1)%5
  for key in ["0e999c","36c5bd","586988","485777","86d94d","49bc61"]:
   var original=mats[key].albedo_color
   mats[key].albedo_color=Color.from_hsv(fposmod(original.h+[0.,.066,-.09,.17,-.18][palette],1.),original.s,original.v)
 solution=puzzle.generate(level,mode)
 board=puzzle.board
 dirs=puzzle.dirs
 queue=puzzle.queue
 state=puzzle.initial()
 reset_models()
 ui()
func reset_models():
 highlight(-1)
 for n in fleet+line:
  if is_instance_valid(n):n.queue_free()
 fleet=[]
 line=[]
 for i in 12:
  var row=puzzle.rows[i]
  var count=puzzle.sizes[row]
  var slot=Drive.stall(row,count,i-puzzle.offsets[row])
  var body_type=(i*5+level+mode*2)%6
  var n=coach(self,slot.x,slot.z,board[i],dirs[i],true,false,body_type)
  n.rotation.y=Drive.angle(row,dirs[i])
  if row==3:
   var turn=group(self,slot.x,.039,10.996)
   for d in [-1,1]:
    piece(turn,"ffcf62",dirs[i]*.23,0,d*.102,.326,.026,.089).rotation.y=dirs[i]*d*.74
   piece(turn,"ffcf62",0,0,0,.51,.027,.09)
   n.set_meta("turn",turn)
   turn.reparent(n,true)
   turn.visible=(state.mask & (1<<i))==0
  if count==4 and row!=3:n.scale.x*=.755
  var seats=puzzle.seats_for(board[i])
  if level>=5:
   for j in seats:
    piece(n,"fff8d7",-.736+(j-(seats-1)*.5)*.215,1.485+(.34 if body_type==2 else 0.),.285,.147,.051,.147,-1)
  pack_model(n,str("bus",board[i],trim,":",body_type,":",seats if level>=5 else 0))
  fleet.append(n)
  if state.mask & (1<<i):
   if state.bays.has(i):
    n.position=Vector3((state.bays.find(i)-1)*3.98,0,-5.5)
    n.get_meta("brakes").show()
    n.rotation.y=PI if dirs[i]==1 else 0
   else:n.hide()
 for i in state.left:
  for j in puzzle.seats_for(queue[i]):line.append(person(self,-6.42+line.size()*.56,-7.51,queue[i],line.size()%4))
 for rider in line:rider.scale*=1.14
 signals()
var gates=[]
func refresh_gates():
 for g in gates:g.queue_free()
 gates.clear()
 if mode!=1:return
 var x=-6.42
 for i in state.left.slice(0,2):
  var length=puzzle.seats_for(queue[i])*.56
  var g=group(self,x+length*.5-.28,.245,-7.51)
  gates.append(g)
  piece(g,"21315c",0,0,0,length-.018,.052,.79,.024)
  piece(g,paints[queue[i]],0,.032,.32,length-.057,.048,.14,.023)
  for d in [-1,1]:piece(g,"ffdb7e",d*(length*.5-.038),.052,0,.037,.053,.76)
  piece(g,"1e2548",0,1.37,-.37,length-.035,.35,.28,.066)
  piece(g,paints[queue[i]],0,1.4,-.35,length-.095,.34,.28,.059)
  for d in [-1,1]:piece(g,"193556",d*(length*.5-.06),.58,-.44,.045,1.16,.06)
  for j in puzzle.seats_for(queue[i]):
   piece(g,"fff4bb",.28+.56*j-length*.5,1.56,-.287,.172,.106,.157,-1)
  x+=length
var crossing_lamps=[]
var lamps=[]
func signals():
 refresh_gates()
 for l in lamps:l.queue_free()
 lamps.clear()
 crossing_lamps.clear()
 for row in 4:
  var count=puzzle.sizes[row]
  for j in count:
   var pt=Drive.stall(row,count,j)
   var bay=group(self,pt.x,.027,pt.z)
   lamps.append(bay)
   bay.rotation.y=Drive.angle(row,1)
   var half=1.19 if count==4 and row!=3 else 1.63
   for d in [-1,1]:
    for e in [-1,1]:
     piece(bay,"bdd6df",d*(half-.22),0,e*.946,.49,.024,.052)
     piece(bay,"bdd6df",d*half,0,e*.797,.052,.024,.33)
   pack_model(bay,"lines"+str(half))
 if mode==2:
  var row=state.turn%4
  for d in [-1,1]:
   var z=Drive.DEPTH[row]
   var light=group(self,d*5.34,.06,z)
   lamps.append(light)
   piece(light,ink,0,.65,0,.18,1.26,.18,.08)
   piece(light,ink,0,1.21,0,.54,.64,.42,.15)
   var lamp_lens=group(light,0,1.32,.22)
   crossing_lamps.append(lamp_lens)
   piece(lamp_lens,"ff3030",0,0,0,.34,.33,.19,-1)
   piece(lamp_lens,"ffb480",-.061,.043,.089,.082,.085,.041,-1)
   if row!=3:piece(light,"ff293c",0,.07,0,.18,.27,1.94,.08)
  if row==3:lamps.append(piece(self,"ff293c",0,.08,10.96,10.6,.12,.12))
var queued_bus=-1
var predicted={}
var reservation
func queue_tap(point):
 for i in fleet.size():
  if predicted.mask & (1<<i):continue
  var n=fleet[i]
  var d=(cam.unproject_position(n.position+Vector3.UP*.85)-point).rotated(n.rotation.y)
  if abs(d.x)>47*n.scale.x or abs(d.y)>30:continue
  if not puzzle.legal(predicted,i):
   tone(146)
   return
  if is_instance_valid(reservation):reservation.queue_free()
  queued_bus=-1 if queued_bus==i else i
  if queued_bus>=0:
   reservation=group(n,0,.104,0)
   for side in [-1,1]:
    piece(reservation,"4ce6cd",0,0,side*.974,3.06,.096,.09,.032)
    piece(reservation,"4ce6cd",side*1.54,0,0,.09,.096,1.96,.032)
   pack_model(reservation,"reserved")
   tone(665)
  else:tone(330)
  return
var drag_lane=-1
func _unhandled_input(e):
 if busy and screen=="" and not predicted.is_empty() and e is InputEventMouseButton and e.button_index==1 and e.pressed:
  queue_tap(e.position)
  return
 if screen=="side" and not busy and e is InputEventMouseButton and e.button_index==1:
  var lane=pad_at(e.position)
  if e.pressed:
   drag_lane=lane if first==-1 and not memory else -1
   if lane>=0:
    if memory:reveal(lane)
    else:transfer(lane)
  else:
   if not memory and drag_lane>=0 and first==drag_lane and lane>=0 and lane!=first:transfer(lane)
   drag_lane=-1
  return
 if busy or screen!="" or not e is InputEventMouseButton or e.button_index!=1:return
 if not e.pressed:
  if selected>=0:
   var i=selected
   selected=-1
   if (cam.unproject_position(fleet[i].position+Vector3.UP*.85)-e.position).length()<65:attempt(i)
  return
 selected=-1
 for i in fleet.size():
  if state.mask & (1<<i):continue
  var pt=cam.unproject_position(fleet[i].position+Vector3.UP*.85)
  var d=(pt-e.position).rotated(fleet[i].rotation.y)
  if abs(d.x)<min(51,48*fleet[i].scale.x) and abs(d.y)<30:
   selected=i
   highlight(i)
   return
const Drive=preload("res://drive.gd")
var guide=[]
func highlight(i):
 for dot in guide:dot.queue_free()
 guide.clear()
 if i>=0 and puzzle.legal(state,i):
  var path=preload("res://drive.gd").route(fleet[i].position,dirs[i],(state.bays.find(-1)-1)*3.98,puzzle.rows[i])
  for k in range(3,int(path.get_baked_length()*2)):
   var point=path.sample_baked(k*.5)
   guide.append(piece(self,"ffda55",point.x,.135,point.z,.15,.07,.15,-1))
 if focus_bus>=0:fleet[focus_bus].position.y=0
 focus_bus=i
func attempt(i):
 if busy or screen!="":return
 highlight(-1)
 if not puzzle.legal(state,i):
  tone(112)
  if profile.buzz and OS.get_name()=="Android":Input.vibrate_handheld(35)
  busy=true
  var n=fleet[i]
  var at=n.position
  await travel(n,at+n.transform.basis.x*.1,.08)
  await travel(n,at,.11)
  busy=false
  return
 await move(i)
func delay(t):
 return .001 if fast else t
func travel(n,pos,t):
 if fast:
  n.position=pos
  return
 await create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).tween_property(n,"position",pos,t).finished
func move(i):
 busy=true
 history.append(state)
 var next=puzzle.step(state,i)
 predicted=next
 next.streak=state.get("streak",0)+1 if next.events.size()>0 else 0
 next.best=maxi(next.streak,state.get("best",0))
 var slot=state.bays.find(-1)
 var n=fleet[i]
 var side=dirs[i]
 var target=(slot-1)*3.98
 tone(250)
 if n.has_meta("turn"):n.get_meta("turn").hide()
 var route=preload("res://drive.gd").route(n.position,side,target,puzzle.rows[i])
 await Drive.roll(n,route,false,fast)
 for event in next.events:
  var idx=0
  for g in state.left:
   if g==event[0]:break
   idx+=puzzle.seats_for(queue[g])
  var bus=fleet[event[1]]
  var forward=sign(cos(bus.rotation.y))
  var door=bus.position+Vector3(forward*.47*bus.scale.x,.23,-.69)
  var doors=[]
  for child in bus.get_children():
   if child.has_meta("door") and child.position.z*forward<0:doors.append(child)
  if not fast:
   for leaf in doors:leaf.create_tween().tween_property(leaf,"position:x",.145,.15)
   tone(380)
  state=state.duplicate(true)
  state.left.erase(event[0])
  if mode==1:refresh_gates()
  var riders=[]
  for k in puzzle.seats_for(board[event[1]]):
   riders.append(line.pop_at(idx))
  if fast:
   for rider in riders:rider.queue_free()
   for k in line.size():line[k].position.x=-6.42+k*.56
  else:
   for k in riders.size():
    if k>0:await get_tree().create_timer(.205).timeout
    if k==riders.size()-1:await board_rider(riders[k],door,k)
    else:board_rider(riders[k],door,k)
   for k in line.size():
    var p=line[k]
    var end=Vector3(-6.42+k*.56,.23,-7.51)
    if abs(p.position.x-end.x)>.02:
     var step=Drive.walk(p,end,.25)
     step.tween_property(p,"rotation:y",0.,.085)
   for leaf in doors:leaf.create_tween().tween_property(leaf,"position:x",.47,.12)
   await get_tree().create_timer(.13).timeout
  await Drive.roll(bus,Drive.departure(bus.position,forward),true,fast)
  bus.hide()
 state=next
 predicted={}
 var pending=queued_bus
 queued_bus=-1
 if is_instance_valid(reservation):reservation.queue_free()
 ui()
 signals()
 busy=false
 if state.left.is_empty():
  win()
 else:
  puzzle.seen.clear()
  solution=puzzle.solve(state)
  if solution==null:panel(10,[[3,undo],[5,start],[7,home]])
  elif pending>=0 and puzzle.legal(state,pending):await attempt(pending)
func board_rider(p,door,k):
 var front=Vector3(p.position.x,.23,-6.65)
 await Drive.walk(p,front,.155).finished
 var stop=Vector3(door.x,.23,-6.65)
 await Drive.walk(p,stop,.15+abs(stop.x-front.x)*.1).finished
 var last=Drive.walk(p,door+Vector3(0,.24,.18),.17)
 last.parallel().tween_property(p,"scale",p.scale*.72,.17)
 await last.finished
 p.queue_free()
 tone(625+145*k)
func undo():
 if history.is_empty():return
 state=history.pop_back()
 puzzle.seen.clear()
 solution=puzzle.solve(state)
 reset_models()
 ui()
func hint():
 used=true
 ui()
 highlight(solution[0])
 tone(766)
func combo_bonus(s):
 return mini(5,maxi(0,s.get("best",0)-1))*15
func win():
 var key=gamekey()
 var stars=2 if used else 3
 var gain=0
 if not profile.wins.has(key):
  gain=300 if daily!="" else 120
  if mode<3 and level>=2:gain+=combo_bonus(state)
  profile.coins+=gain
 profile.wins[key]=max(stars,profile.wins.get(key,0))
 Save.write(profile)
 tone(990)
 victory_sheet(stars,gain)
 if not fast:
  for i in 36:
   var confetti=ColorRect.new()
   hud.add_child(confetti)
   confetti.mouse_filter=Control.MOUSE_FILTER_IGNORE
   confetti.color=Color(paints[i%5])
   confetti.size=Vector2(8,16)
   confetti.position=Vector2(randf()*540,-20)
   var fx=create_tween().set_parallel()
   fx.tween_property(confetti,"position:y",990,1.2+randf())
   fx.tween_property(confetti,"rotation",12.0,1.5)
   fx.chain().tween_callback(confetti.queue_free)
func victory_sheet(stars,gain):
 var p=sheet(49 if mode==4 else 11,12,563)
 words(p,trn([13,14,15,44,45][mode])+"  •  "+(trn(17) if daily!="" else trn(0)+" "+str(level)),25,54,400,58,22,"492e65")
 tile(p,26,116,398,151,"352363",31)
 for k in 3:
  var width=129 if k==1 else 100
  var star=art_icon(p,8,225+(k-1)*114-width*.5,124 if k==1 else 157,width)
  star.pivot_offset=Vector2.ONE*width*.5
  star.rotation=(k-1)*.155
  if k>=stars:star.material.set_shader_parameter("earned",false)
  elif not fast:
   star.scale=Vector2.ONE*.02
   star.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(star,"scale",Vector2.ONE,.29).set_delay(.13*k+.12)
 tile(p,107,277,236,69,"ffdd8a",32)
 glyph(p,11,118,273,74)
 var counter=words(p,"+"+str(gain),188,277,142,65,30,"763a2c")
 if not fast and gain:
  counter.create_tween().tween_method(func(v):counter.text="+"+str(roundi(v)),0.,float(gain),.93)
  for i in 8:
   var coin=badge_coin(p,i)
   animate_coin(coin,i)
 var last=daily!="" or level==(20 if mode>=3 else 100)
 var forward=key_button(p,31,360,388,90,advance)
 polish(forward,0,0,388,90,"087559","0cb98a",33)
 glyph(forward,4,24,7,65)
 words(forward,trn(7 if last else 12),79,1,250,77,29,"fffad1",4)
 var left=key_button(p,31,461,186,64,start)
 polish(left,0,0,186,64,"aa4c22","ef8732",24)
 glyph(left,3,11,6,46)
 words(left,trn(5),56,1,116,52,19,"ffffe6",3)
 var right=key_button(p,233,461,186,64,levels if last else home)
 polish(right,0,0,186,64,"562795","824bd4",24)
 art_icon(right,11,12,6,46)
 words(right,trn(0 if last else 7),55,1,121,52,19,"fff9df",3)
func badge_coin(p,i):
 var c=Control.new()
 p.add_child(c)
 c.mouse_filter=Control.MOUSE_FILTER_IGNORE
 c.visible=false
 for layer in 3:
  var radius=16-layer*3
  tile(c,-radius,-radius+2-layer,radius*2,radius*2,["9d5016","ffef72","ffac17"][layer],radius)
 tile(c,-3,-7,6,13,"fff398",3)
 return c
func animate_coin(c,i):
 var t=c.create_tween()
 t.tween_interval(.23+i*.079)
 t.tween_callback(c.show)
 var origin=Vector2(107.+(i%3)*118.,198.)
 t.tween_method(func(u):
  c.position=origin.lerp(Vector2(156,309),u)+Vector2((i%2*2-1)*41.,-87.)*sin(PI*u)
  c.scale=Vector2(.28+.72*abs(cos(2.*PI*u)),1.)*(1.-u*.42)
  ,0.,1.,.47)
 t.tween_callback(c.queue_free)
func advance():
 if daily!="" or level==(20 if mode>=3 else 100):home()
 else:
  level+=1
  start()
func trn(id):
 return preload("res://words.gd").rows[id].split("|")[profile.lang]
func glyph(parent,id,x,y,size):
 var art=art_icon(parent,0,x,y,size)
 art.texture=preload("res://controls.png")
 art.material.set_shader_parameter("grid",4.)
 art.material.set_shader_parameter("cell",Vector2(id%4,id/4))
 return art

func polish(p,x,y,w,h,base,light,r):
 tile(p,x,y+5,w,h,"1016324a",r)
 tile(p,x,y+2,w,h,"25204d",r)
 tile(p,x+3,y+1,w-6,h-3,base,r-2)
 tile(p,x+3,y,w-6,h-9,light,r-2)
 tile(p,x+7,y+3,w-14,(h-8)*.44,"ffffff22",int(r*.6))
 tile(p,x+r*.66,y+5,w-r*1.32,3,"ffffff55",1)
func words(parent,value,x,y,w,h,px,col,stroke=0):
 var l=flat(value,0,0,w,h,px,col,stroke)
 l.reparent(parent)
 while l.get_minimum_size().x>w and px>11:
  px-=1
  l.add_theme_font_size_override("font_size",px)
 l.size=Vector2(w,h)
 l.position=Vector2(x,y)
 return l
func tool(x,y,title,id,callback,base,face):
 var b=map_control(x-75,y,150,124,callback)
 polish(b,32,0,86,82,base,face,32)
 glyph(b,id,42,4,66)
 words(b,title,0,84,150,38,19,"fff1d3",5)
 return b
func top_pause():
 var b=map_control(16,23,72,70,menu)
 polish(b,0,0,72,70,"37398f","575ada",24)
 glyph(b,0,10,3,52)
func ui():
 screen=""
 clear_ui()
 selected=-1
 top_pause()
 tile(hud,110,24,265,71,"1b1e46ed",28)
 words(hud,trn(0)+" "+str(level) if daily=="" else trn(17),115,25,255,48,25,"fff3d1")
 for k in 3:
  var star=art_icon(hud,8,198+k*29,7 if k!=1 else 0,32)
  if used and k==2:star.material.set_shader_parameter("earned",false)
 tile(hud,134,73,217,11,"090f2e",5)
 if state.turn>0:
  tile(hud,136,75,213*state.turn/12,7,"47e6ae",3)
 tile(hud,397,37,130,43,"221d43ed",21)
 glyph(hud,11,384,27,57)
 words(hud,str(profile.coins),437,36,83,43,21,"ffdc6a")
 tile(hud,39,134,462,45,"101e3bd9",21)
 message=words(hud,trn([1,8,9][mode]),48,131,444,48,19,"fff8e5",2)
 if level>=2 and not profile.wins.has(gamekey()):
  tile(hud,120,92,300,39,"27204cee",18)
  words(hud,trn(52)+"  ×"+str(state.get("streak",0))+"    +"+str(combo_bonus(state)),126,92,288,37,17,"ffdf76")
 var gap=clampf(hud.position.y*.62,0.,100.)
 fade(786+gap,174)
 var u=tool(91,819+gap,trn(3),1,undo,"1748b4","128bd9")
 if history.is_empty():
  u.disabled=true
  u.modulate=Color(.76,.8,.87,.79)
 tool(270,819+gap,trn(4),2,hint,"187857","0db18f")
 tool(449,819+gap,trn(5),3,start,"984525","ff9148")
func sheet(title,id,h):
 screen="panel"
 selected=-1
 clear_ui()
 var shade=ColorRect.new()
 hud.add_child(shade)
 shade.position=Vector2(-600,-800)
 shade.size=Vector2(1800,2600)
 shade.color=Color("101430ae")
 var p=Control.new()
 hud.add_child(p)
 p.position=Vector2(45,500-h/2)
 p.size=Vector2(450,h)
 p.pivot_offset=p.size/2
 tile(p,-4,8,458,h+5,"11162a70",40)
 tile(p,-4,-3,458,h+8,"231a48",40)
 tile(p,0,0,450,h,"eca24a",37)
 tile(p,1,0,448,h-8,"ffdf8e",36)
 tile(p,7,7,436,h-22,"fff3da",30)
 polish(p,44,-42,362,88,"562795","824bd4",33)
 glyph(p,id,36,-48,83)
 words(p,trn(title) if title is int else title,115,-37,259,68,28,"fff4c6",5)
 if not fast:
  p.scale=Vector2.ONE*.9
  p.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(p,"scale",Vector2.ONE,.23)
 return p
func key_button(p,x,y,w,h,callback):
 var b=map_control(0,0,w,h,callback)
 b.reparent(p)
 b.position=Vector2(x,y)
 return b
func go_back(p,y,callback):
 var b=key_button(p,99,y,252,72,callback)
 polish(b,0,0,252,70,"5a2796","9053dc",32)
 art_icon(b,5,-5,-7,76)
 words(b,trn(26),68,0,157,60,23,"fff7e1",4)
func menu():
 var p=sheet(2,0,498)
 var help=trn(47 if mode==4 else 48) if mode>=3 else trn(41 if history.is_empty() else 42)
 words(p,help,16,57,418,52,19,"514067")
 var resume=key_button(p,31,119,388,89,side_ui if mode>=3 else ui)
 polish(resume,0,0,388,88,"047764","09b77d",33)
 glyph(resume,4,31,6,66)
 words(resume,trn(6),83,1,240,75,29,"fff9e9",5)
 for i in 3:
  var b=key_button(p,20+i*138,245,134,153,[start,settings.bind(menu),home][i])
  polish(b,19,0,96,95,["9b4026","1854a2","7735af"][i],["ff9c30","40b8f4","b077ee"][i],31)
  if i==2:art_icon(b,11,28,0,78)
  else:glyph(b,[3,5][i],29,4,76)
  words(b,trn([5,18,7][i]),0,99,134,47,18,"372955")
 tile(p,52,418,346,3,"f3dcb5",1)
 words(p,trn([13,14,15,44,45][mode])+"   •   "+str(level),20,426,410,44,18,"785077")
func panel(title,items,extra=""):
 var offset=73 if extra!="" else 0
 var icon=12 if title in [11,49] else (9 if title is int and title==23 else (8 if title is String else 11))
 var p=sheet(title,icon,105+items.size()*82+offset)
 if extra!="":
  tile(p,32,65,386,59,"442b72",24)
  words(p,extra,45,67,360,52,23,"ffdf75")
 for i in items.size():
  var item=items[i]
  var label=trn(item[0]) if item[0] is int else item[0]
  var b=key_button(p,31,67+offset+i*82,388,72,item[1])
  var primary=i==0 and title is int
  var back=item[0] in [7,26]
  polish(b,0,0,388,72,"522589" if back else ("077759" if primary else "20519f"),"8951ce" if back else ("0ab78d" if primary else "3583da"),26)
  if back:glyph(b,1,13,5,57)
  words(b,label,54 if back else 12,1,315 if back else 364,60,22,"fffbdc",4)
var hero
func flat(text_value,x,y,w,h,px,colour="213459",outline=0):
 var l=Label.new()
 hud.add_child(l)
 l.text=text_value
 l.position=Vector2(x,y)
 l.size=Vector2(w,h)
 l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 var font=FontVariation.new()
 font.base_font=preload("res://Nunito.ttf")
 font.variation_opentype={2003265652:1000}
 font.fallbacks=[preload("res://Arabic.ttf"),preload("res://Chinese.otf"),ThemeDB.fallback_font]
 l.add_theme_font_override("font",font)
 l.add_theme_font_size_override("font_size",px)
 l.add_theme_color_override("font_color",Color(colour))
 l.add_theme_color_override("font_outline_color",Color("102747"))
 l.add_theme_constant_override("outline_size",outline)
 l.mouse_filter=Control.MOUSE_FILTER_IGNORE
 return l
func tile(parent,x,y,w,h,col,r):
 var surface=Panel.new()
 parent.add_child(surface)
 surface.position=Vector2(x,y)
 surface.size=Vector2(w,h)
 var res=StyleBoxFlat.new()
 res.bg_color=Color(col)
 res.set_corner_radius_all(r)
 surface.add_theme_stylebox_override("panel",res)
 surface.mouse_filter=Control.MOUSE_FILTER_IGNORE
 return surface
func connect_action(b,action):
 b.pivot_offset=b.size/2
 b.button_down.connect(func():
  if b.has_meta("bounce"):b.get_meta("bounce").kill()
  b.scale=Vector2.ONE*.93)
 b.button_up.connect(func():
  var spring=b.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
  b.set_meta("bounce",spring)
  spring.tween_property(b,"scale",Vector2.ONE,.21))
 b.pressed.connect(func():
  if not busy:
   tone(514)
   action.call())
func home():
 set_district(0)
 if not state:start()
 screen="home"
 hero.show()
 highlight(-1)
 for p in fleet:p.hide()
 cam.size=5.9
 cam.rotation_degrees=Vector3(-16,0,0)
 cam.position=cam.transform.basis.z*20+Vector3(60,.66,0)
 clear_ui()
 var logo=TextureRect.new()
 hud.add_child(logo)
 logo.texture=preload("res://logo.svg")
 logo.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 logo.position=Vector2(39,38)
 logo.size=Vector2(462,127)
 logo.mouse_filter=Control.MOUSE_FILTER_IGNORE
 flat(trn(43),0,162,540,35,21,"ffda78",7)
 var play=Button.new()
 hud.add_child(play)
 play.position=Vector2(90,611)
 play.custom_minimum_size=Vector2(360,100)
 play.size=play.custom_minimum_size
 play.focus_mode=Control.FOCUS_NONE
 for key in ["normal","hover","pressed"]:play.add_theme_stylebox_override(key,StyleBoxEmpty.new())
 var face=TextureRect.new()
 play.add_child(face)
 face.texture=preload("res://play.svg")
 face.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 face.size=play.size
 face.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var caption=flat(trn(39),0,0,276,78,37,"122b43")
 caption.reparent(play)
 caption.position=Vector2(42,0)
 connect_action(play,routes)
 for i in 6:
  var x=98+i%3*172
  var y=725+i/3*98
  var b=Button.new()
  hud.add_child(b)
  b.position=Vector2(x-84,y)
  b.custom_minimum_size=Vector2(168,91)
  b.size=b.custom_minimum_size
  b.focus_mode=Control.FOCUS_NONE
  for k in ["normal","hover","pressed"]:b.add_theme_stylebox_override(k,StyleBoxEmpty.new())
  var icon=preload("res://icons.gd").new()
  b.add_child(icon)
  icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
  icon.kind=i
  icon.position=Vector2(84,32)
  var label=flat(trn([17,16,18,25,35,0][i]),0,0,168,28,17,"ffeac7",4)
  label.reparent(b)
  label.position=Vector2(0,57)
  connect_action(b,[challenge,station,settings.bind(home),shop,stats,levels][i])
func artwork_control(x,y,w,h,file,callback):
 var b=Button.new()
 hud.add_child(b)
 b.position=Vector2(x,y)
 b.custom_minimum_size=Vector2(w,h)
 b.size=b.custom_minimum_size
 b.focus_mode=Control.FOCUS_NONE
 for k in ["normal","hover","pressed"]:b.add_theme_stylebox_override(k,StyleBoxEmpty.new())
 var face=TextureRect.new()
 b.add_child(face)
 face.texture=load("res://buttons/"+file+".svg")
 face.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 face.size=b.size
 face.mouse_filter=Control.MOUSE_FILTER_IGNORE
 connect_action(b,callback)
 return b
func medal_star(parent,x,y,width,earned=true):
 var star=ColorRect.new()
 parent.add_child(star)
 star.position=Vector2(x,y)
 star.size=Vector2.ONE*width
 star.mouse_filter=Control.MOUSE_FILTER_IGNORE
 star.material=ShaderMaterial.new()
 star.material.shader=preload("res://gold_star.gdshader")
 star.material.set_shader_parameter("phase",x*.0004)
 star.material.set_shader_parameter("earned",earned)
 star.material.set_shader_parameter("brilliance",1. if width>=60 else .19)
 return star
func art_icon(parent,i,x,y,w):
 if i==8:return medal_star(parent,x,y,w)
 var icon=TextureRect.new()
 parent.add_child(icon)
 icon.texture=preload("res://map_atlas.png") if i>=9 else preload("res://atlas.png")
 i=i%9
 icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 icon.position=Vector2(x,y)
 icon.size=Vector2.ONE*w
 icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var shader_material=ShaderMaterial.new()
 shader_material.shader=preload("res://art_icon.gdshader")
 shader_material.set_shader_parameter("cell",Vector2(i%3,i/3))
 icon.material=shader_material
 return icon
func routes():
 screen="routes"
 clear_ui()
 district_build(0)
 marker_bus.hide()
 cam.size=16.7
 cam.rotation_degrees=Vector3(-54,-17,0)
 cam.position=cam.transform.basis.z*30+Vector3(-70,.5,0)
 tile(hud,-600,-600,1800,2300,"0c20305e",0)
 if profile.lang in [0,1]:
  art_icon(hud,6 if profile.lang==1 else 7,142,-45,256)
 else:flat(trn(50),0,22,540,108,42,"ffdc67",10)
 for i in 5:
  var card=artwork_control(27,169+i*133,486,128,"ride"+str(i),choose.bind(i))
  var symbol=art_icon(card,i,-3,-15,148)
  if i==1:
   symbol.texture=preload("res://commuters.png")
   symbol.material.set_shader_parameter("grid",1.)
   symbol.material.set_shader_parameter("cell",Vector2.ZERO)
   symbol.size=Vector2(142,142)
   symbol.position=Vector2(2,-11)
  symbol.pivot_offset=symbol.size*.5
  var bob=symbol.create_tween().set_loops()
  bob.tween_property(symbol,"rotation",.055,1.65+i*.07).set_trans(Tween.TRANS_SINE)
  bob.tween_property(symbol,"rotation",-.055,1.65+i*.07).set_trans(Tween.TRANS_SINE)
  var amount=0
  for key in profile.wins:
   if key.begins_with(str(i,"-")):amount+=1
  var detail=flat(str(amount," / ",20 if i>=3 else 100),0,0,145,25,15,"fff0c6")
  detail.reparent(card)
  detail.position=Vector2(200,71)
  var title=flat(trn([13,14,15,44,45][i]),0,0,254,49,25,"fff9e5",5)
  title.reparent(card)
  title.position=Vector2(145,20)
  while title.get_minimum_size().x>254 and title.get_theme_font_size("font_size")>14:
   title.add_theme_font_size_override("font_size",title.get_theme_font_size("font_size")-1)
  title.size.x=254
 var back=artwork_control(140,845,260,91,"return",home)
 art_icon(back,5,-9,-7,98)
 var description=flat(trn(26),0,0,145,71,27,"fff8d9",5)
 description.reparent(back)
 description.position=Vector2(85,5)
func choose(m):
 mode=m
 daily=""
 level=1
 while level<(20 if mode>=3 else 100) and profile.wins.has(gamekey()):level+=1
 start()
func challenge():
 daily=Time.get_date_string_from_system()
 mode=daily.hash()%3
 level=1+daily.hash()%100
 start()
func unlocked(m):
 var value=1
 var limit=20 if m>=3 else 100
 while value<limit and profile.wins.has(str(m,"-",value)):value+=1
 return value
func map_control(x,y,w,h,action):
 var b=Button.new()
 hud.add_child(b)
 b.position=Vector2(x,y)
 b.custom_minimum_size=Vector2(w,h)
 b.size=b.custom_minimum_size
 b.focus_mode=Control.FOCUS_NONE
 for k in ["normal","hover","pressed"]:b.add_theme_stylebox_override(k,StyleBoxEmpty.new())
 connect_action(b,action)
 return b
func levels():
 daily=""
 show_levels((unlocked(mode)-1)/10)
func show_levels(page):
 clear_ui()
 screen="map"
 var pages=2 if mode>=3 else 10
 island_map(page)
 cam.size=16
 cam.rotation_degrees=Vector3(-51,0,0)
 cam.position=cam.transform.basis.z*30+Vector3(-70,.5,0)
 var edge=clampf(hud.position.y*.65,0.,76.)
 var top=30-edge
 polish(hud,55,top,430,87,"152b56","244678",35)
 words(hud,trn([13,14,15,44,45][mode]),71,top+1,398,68,30,"ffefb6",5)
 var earned=0
 for j in 10:earned+=int(profile.wins.get(str(mode,"-",page*10+j+1),0))
 tile(hud,107,top+69,326,46,"122141",20)
 medal_star(hud,120,top+71,39)
 words(hud,str(earned)+" / 30",160,top+66,96,49,20,"ffdd6a")
 for j in pages:
  tile(hud,273+j*14,top+85,11,12,"ffcd3f" if j==page else "507499",5)
 var frontier=unlocked(mode)
 var active=false
 for i in 10:
  var value=page*10+i+1
  var stars=int(profile.wins.get(str(mode,"-",value),0))
  var pos=island_stop(i)
  var center=cam.unproject_position(district_node.to_global(pos-Vector3.RIGHT*sign(pos.x)*1.36))-hud.position
  var locked=value>frontier
  var current=value==frontier and stars==0
  if current:
   active=true
   marker_bus.position=Vector3(pos.x,.61,pos.z+1.12)
   marker_bus.rotation.y=-.43 if pos.x>0 else PI+.43
  var b=map_control(center.x-42,center.y-42,84,84,play_level.bind(value))
  if current:tile(b,-4,-3,92,92,"ffcc48aa",46)
  art_icon(b,13 if locked else (12 if current else 14),0,0,84)
  var num=flat(str(value),0,0,84,76,29 if value<100 else 22,"66360e" if current else "273954")
  num.reparent(b)
  num.position=Vector2(0,1)
  if locked:
   art_icon(b,9,45,45,38)
  elif stars:
   for j in stars:art_icon(b,8,27+(j-(stars-1)*.5)*22,53,31)
  else:
   var pulse=b.create_tween().set_loops()
   pulse.tween_property(b,"scale",Vector2.ONE*1.08,.63).set_trans(Tween.TRANS_SINE)
   pulse.tween_property(b,"scale",Vector2.ONE,.63).set_trans(Tween.TRANS_SINE)
 marker_bus.visible=active
 var bottom=839+edge
 for d in [-1,1]:
  var arrow=map_control(222+d*184,bottom,96,86,show_levels.bind((page+pages+d)%pages))
  polish(arrow,0,0,96,86,"17366a","2861a1",31)
  art_icon(arrow,10,13,4,70).flip_h=d<0
 var back=map_control(148,bottom,244,86,home)
 polish(back,0,0,244,86,"49248b","8052d2",31)
 art_icon(back,11,11,3,74)
 words(back,trn(7),79,1,154,70,23,"fff1c0",4)
func play_level(value):
 if value<1 or value>unlocked(mode):
  tone(129)
  if profile.buzz and OS.get_name()=="Android":Input.vibrate_handheld(32)
  return
 level=value
 start()
func settings(back):
 var p=sheet(18,5,553)
 for i in 4:
  var b=key_button(p,25,65+i*90,400,79,[language.bind(back),toggle.bind("sound",back),toggle.bind("buzz",back),privacy.bind(back)][i])
  tile(b,0,3,400,76,"ecd4aa",21)
  tile(b,0,0,400,74,"fffdf4",21)
  var rtl=profile.lang==1
  glyph(b,[8,6,7,9][i],329 if rtl else 11,7,60)
  words(b,[languages[profile.lang],trn(19),trn(20),trn(23)][i],98 if rtl else 71,3,231,68,21,"3a3058")
  if i in [1,2]:
   var on=profile.sound if i==1 else profile.buzz
   var x=14 if rtl else 304
   tile(b,x,16,82,42,"159e79" if on else "8b8794",21)
   tile(b,x+(43 if on else 4),20,35,34,"fffcdf",17)
   words(b,"✓" if on else "×",x+(4 if on else 39),14,39,44,19,"ffffff")
  else:
   art_icon(b,10,25 if rtl else 321,9,56).flip_h=rtl
 go_back(p,447,back)
func privacy(back):
 panel(23,[[26,settings.bind(back)]],trn(24))
func toggle(key,back):
 profile[key]=not profile[key]
 Save.write(profile)
 settings(back)
func language(back):
 var items=[]
 for i in 6:items.append([languages[i],set_language.bind(i,back)])
 panel(languages[profile.lang],items)
func set_language(i,back):
 profile.lang=i
 Save.write(profile)
 settings(back)
func stats():
 var stars=0
 for n in profile.wins.values():stars+=int(n)
 var p=sheet(35,12,599)
 tile(p,26,63,398,88,"442b72",25)
 art_icon(p,8,46,71,68)
 words(p,str(stars),110,70,88,70,27,"ffdf69")
 tile(p,202,79,2,54,"9272b4",1)
 words(p,trn(29),220,65,186,40,17,"ffefd3")
 words(p,str(profile.wins.size()),221,98,185,48,24,"ffffec")
 for i in 3:
  var goal=[1,10,100][i]
  var y=172+i*100
  var now=min(profile.wins.size(),goal)
  var rtl=profile.lang==1
  tile(p,25,y,400,90,"fffbf0",21)
  glyph(p,13+i,333 if rtl else 33,y+5,80)
  var x=45 if rtl else 121
  words(p,trn(36+i),x+85 if rtl else x,y+4,195,50,18,"402952")
  words(p,str(now)+" / "+str(goal),x if rtl else x+188,y+4,91,50,16,"047765")
  tile(p,x,y+57,280,13,"e3d8d1",6)
  if now:tile(p,x+(280-280.*now/goal if rtl else 0),y+57,max(5.,280.*now/goal),13,"19b48d",6)
 go_back(p,492,home)
func shop():
 var items=[]
 for i in 4:
  var owned=profile.owned.has(i)
  var cost=[0,500,1500,3000][i]
  items.append([trn(31+i)+("  ✓" if profile.skin==i else ("" if owned else "   "+str(cost))),buy.bind(i,cost)])
 items.append([26,home])
 panel(30,items,str(profile.coins))
func buy(i,cost):
 if not profile.owned.has(i):
  if profile.coins<cost:
   panel(28,[[26,shop]])
   return
  profile.owned.append(i)
  profile.coins-=cost
 profile.skin=i
 trim=i
 Save.write(profile)
 reset_models()
 shop()
func station():
 hero.hide()
 set_district(mode if mode<3 else 0)
 clear_ui()
 screen="station"
 cam.size=15.5
 cam.rotation_degrees=Vector3(-42,3,0)
 cam.position=cam.transform.basis.z*24+Vector3(0,0,15.22)
 button(trn(16)+"  "+str(profile.build)+"/40",75,72,390)
 badge(button("   "+str(profile.coins),187,152,166),"coin",26)
 var cost=150+profile.build*10
 if profile.build<40:button(trn(27)+"    "+str(cost),81,719,378,construct.bind(cost),"039779")
 button(trn(7),119,824,302,home)
func construct(cost):
 if profile.coins<cost:
  panel(28,[[26,station]])
  return
 profile.coins-=cost
 add_build(profile.build,true)
 profile.build+=1
 Save.write(profile)
 station()
func add_build(i,animate):
 var side=1 if i%2 else -1
 var x=side*(2.5+(i/2%5)*1.07)
 var n=group(self,x,.23,14.21 if i<20 else 18.17)
 var c=paints[i%5]
 match i/10:
  0:
   piece(n,"ee9159",0,.19,0,.9,.4,.46,.1)
   piece(n,"47b24e",0,.47,0,.83,.4,.46,-1)
  1:
   for j in 3:piece(n,c,-.25+j*.25,.7,0,.23,.22,.22,-1)
  2:
   piece(n,ink,0,1,0,.09,2,.09)
   piece(n,"ffda79",0,2,0,.46,.46,.46,-1)
  3:
   piece(n,c,0,2.36,0,1.06,.2,1.62,.09)
   piece(n,white,0,2.19,.8,1,.22,.08)
 if animate:
  n.scale=Vector3.ONE*.01
  create_tween().set_trans(Tween.TRANS_BACK).tween_property(n,"scale",Vector3.ONE,.4)
func tap_at(pos):
 for pressed in [true,false]:
  var ev=InputEventMouseButton.new()
  ev.button_index=MOUSE_BUTTON_LEFT
  ev.position=pos
  ev.pressed=pressed
  get_viewport().push_input(ev,true)
  await get_tree().process_frame
func check_vehicle_bounds():
 for kind in 6:
  var bus=coach(self,0,0,kind%5,1,true,false,kind)
  pack_model(bus,"bus-check-"+str(kind))
  var hull=AABB()
  for mesh in bus.find_children("*","MeshInstance3D",true,false):
   if mesh.material_override==mats.ao:continue
   hull=hull.merge(mesh.global_transform*mesh.get_aabb())
  var extent=hull.position.abs().max(hull.end.abs())
  assert(extent.x<=1.49 and extent.x*.755<=1.13 and extent.z<=.83)
  bus.free()
 print("Six body envelopes passed")
func test():
 assert(combo_bonus({"best":1})==0 and combo_bonus({"best":3})==30 and combo_bonus({"best":12})==75)
 assert(OS.get_environment("BUSVANTA_TEST")=="1")
 check_vehicle_bounds()
 for n in range(1,11):place_landmark(n)
 place_landmark(1)
 var scratch=Save.read()
 scratch.wins={}
 profile.wins={}
 assert(Save.write(scratch))
 assert(Save.write(scratch))
 var damaged=FileAccess.open(Save.path,FileAccess.WRITE)
 damaged.store_string("damaged")
 damaged.close()
 assert(Save.read().coins==scratch.coins)
 home()
 await get_tree().process_frame
 await tap_at(hud.position+Vector2(270,655))

 assert(screen=="routes")
 await tap_at(hud.position+Vector2(270,211))
 assert(screen=="")
 await tap_at(cam.unproject_position(fleet[solution[0]].position+Vector3.UP*.85))
 assert(state.turn==1)
 levels()
 await get_tree().process_frame
 await tap_at(cam.unproject_position(district_node.to_global(island_stop(2)-Vector3.RIGHT*direction*1.36)))
 assert(level==1 and screen=="map")
 play_level(1)
 for bus_id in solution.duplicate():await attempt(bus_id)
 assert(unlocked(0)==2 and unlocked(1)==1)
 profile=Save.read()
 assert(unlocked(0)==2)
 levels()
 await get_tree().process_frame
 await tap_at(cam.unproject_position(district_node.to_global(island_stop(1)-Vector3.RIGHT*direction*1.36)))
 assert(level==2 and screen=="")
 print("Lock, unlock and saved progression passed")
 print("Play, game choice, vehicle input and map passed")
 for m in 3:
  mode=m
  level=[1,23,46][m]
  start()
  predicted=puzzle.step(state,solution[0])
  var spot=cam.unproject_position(fleet[solution[1]].position+Vector3.UP*.85)
  queue_tap(spot)
  assert(queued_bus==solution[1])
  queue_tap(spot)
  assert(queued_bus==-1)
  predicted={}
  await attempt(solution[0])
  undo()
  assert(state.mask==0)
  var path=solution.duplicate()
  for i in path:await attempt(i)
  assert(state.left.is_empty())
  var balance=profile.coins
  win()
  assert(Save.read().coins==balance)
  await get_tree().process_frame
 for m in [3,4]:
  mode=m
  level=1
  start()
  for k in pads.size():assert(pad_at(cam.unproject_position(pads[k].global_position+Vector3.UP))==k)
  if memory:
   var other=1
   while rules.cards[other]==rules.cards[0]:other+=1
   await reveal(0)
   await reveal(0)
   assert(turns==0 and first==0)
   await reveal(other)
   assert(turns==1 and pairs.is_empty() and covers[0].visible and not prizes[0].visible)
   for c in 8:
    await reveal(rules.cards.find(c))
    await reveal(rules.cards.rfind(c))
   assert(pairs.size()==16)
  else:
   var initial_lanes=rules.lanes.duplicate(true)
   var one=rules.path.front()
   await transfer(one[0])
   assert(not targets.is_empty())
   await transfer(one[1])
   side_undo()
   assert(rules.lanes==initial_lanes and moves.is_empty())
   for step in rules.path:
    await transfer(step[0])
    await transfer(step[1])
   assert(rules.complete()==4)
  assert(screen=="panel")
 mode=0
 start()
 for i in 6:
  profile.lang=i
  for row in preload("res://words.gd").rows:assert(row.split("|").size()==6 and not row.split("|")[i].is_empty())
  for fn in [home,routes,shop,station,stats,levels,menu,ui,settings.bind(home),language.bind(home)]:
   fn.call()
   await get_tree().process_frame
   for b in hud.get_children():
    if b is Button and b.size.x>b.custom_minimum_size.x+1:print("Overflow ",b.text," ",b.size.x)
 print("Gameplay and menus passed")
 get_tree().quit()

func fade(y,depth):
 var ramp=Gradient.new()
 ramp.colors=PackedColorArray([Color("0a203900"),Color("081a34df"),Color("081a34f8")])
 ramp.offsets=PackedFloat32Array([0,.47,1])
 var tex=GradientTexture2D.new()
 tex.gradient=ramp
 tex.fill_to=Vector2(0,1)
 var layer=TextureRect.new()
 hud.add_child(layer)
 layer.texture=tex
 layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
 layer.position=Vector2(-500,y)
 layer.size=Vector2(1540,depth)
 tile(hud,-500,y+depth,1540,800,"081a34f8",0)
func side_start():
 drag_lane=-1
 begin_side(level,mode)
 cam.size=16.6*maxf(1.,get_viewport().get_visible_rect().size.x/540.)
 cam.rotation_degrees=Vector3(-61 if memory else -56,0,0)
 cam.position=cam.transform.basis.z*26+Vector3(110,.52,0)
 side_ui()
func side_ui():
 screen="side"
 clear_ui()
 top_pause()
 tile(hud,99,18,342,83,"142340ed",26)
 words(hud,trn(45 if memory else 44),108,18,325,47,24,"ffd572",4)
 words(hud,trn(0)+" "+str(level),111,57,318,39,19,"fff0da")
 tile(hud,40,112,460,53,"11203ee8",22)
 words(hud,trn(47 if memory else (48 if first!=-1 else 46)),47,112,446,52,19,"fff6d9")
 var on_target=turns<=14 if memory else moves.size()<=rules.path.size()
 tile(hud,447,27,87,56,"142340ed",21)
 for k in 3:
  var star=art_icon(hud,8,451+25*k,37 if k!=1 else 30,30)
  if k==2 and not on_target:star.material.set_shader_parameter("earned",false)
 var total=8 if memory else 4
 var passed=pairs.size()/2 if memory else rules.complete()
 var y=816+clampf(hud.position.y*.64,0.,100.)
 fade(y-39,205)
 tile(hud,172,y+9,196,85,"142442ed",28)
 words(hud,str(passed)+" / "+str(total),172,y+9,196,54,29,"ffdf7b")
 for j in total:
  tile(hud,190+j*160./total,y+65,160./total-4,10,"42edb2" if j<passed else "496386",5)
 tool(449,y,trn(5),3,start,"964324","f99348")
 if not memory:
  var undo_button=tool(91,y,trn(3),1,side_undo,"1748b4","128bd9")
  if moves.is_empty():
   undo_button.disabled=true
   undo_button.modulate.a=.5
 else:
  tile(hud,24,y+8,130,85,"142442ed",27)
  words(hud,str(turns)+" / 14",24,y+7,130,49,22,"70ffe0" if turns<=14 else "ffc770")
  words(hud,trn(51),27,y+49,124,38,17,"fff3d9")
func side_undo():
 if moves.is_empty():return
 first=-1
 rules.lanes=moves.pop_back()
 platforms()
 side_ui()
func pad_at(point):
 for i in pads.size():
  var pt=cam.unproject_position(pads[i].global_position+Vector3.UP)
  if abs(point.x-pt.x)<(59 if memory else 77) and abs(point.y-pt.y)<(61 if memory else 120):
   return i
 return -1
func reveal(i):
 if busy or pairs.has(i) or first==i:return
 busy=true
 tone(410)
 var vehicle=prizes[i]
 vehicle.show()
 if not fast:
  vehicle.scale*=.74
  var opening=create_tween().set_parallel()
  opening.tween_property(covers[i],"scale:z",.008,.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
  opening.tween_property(vehicle,"scale",vehicle.scale/.74,.23).set_delay(.105).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
  await opening.finished
 covers[i].hide()
 if first==-1:first=i
 else:
  turns+=1
  if rules.cards[i]==rules.cards[first]:
   pairs.append_array([first,i])
   for k in [i,first]:
    badges[k].show()
    if not fast:
     var spring=create_tween()
     spring.tween_property(prizes[k],"position:y",.88,.119).set_trans(Tween.TRANS_SINE)
     spring.tween_property(prizes[k],"position:y",.4,.19).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
   tone(916)
   if not fast:await get_tree().create_timer(.32).timeout
  else:
   if not fast:await get_tree().create_timer(.77).timeout
   var closing=create_tween().set_parallel() if not fast else null
   for j in [i,first]:
    covers[j].show()
    if fast:covers[j].scale.z=1
    else:closing.tween_property(covers[j],"scale:z",1.,.24).set_trans(Tween.TRANS_SINE)
   if closing:await closing.finished
   for j in [i,first]:prizes[j].hide()
   tone(170)
  first=-1
 busy=false
 side_ui()
 if pairs.size()==16:
  used=turns>14
  win()
func transfer(i):
 if busy:return
 if first==-1:
  if rules.lanes[i].is_empty():return
  first=i
  tone(410)
 elif i==first:first=-1
 elif rules.can_move(first,i):
  busy=true
  moves.append(rules.lanes.duplicate(true))
  var p=figures[first].back()
  var j=rules.lanes[i].size()
  if not fast:
   var end=pads[i].to_global(Vector3((j%2*2-1)*.49,.68,-.43+j*1.03))
   var from=p.global_position
   var lift=group(scene,0,0,0)
   lift.global_position=from
   p.reparent(lift,true)
   piece(lift,"124a67",0,-.01,0,1.23,.116,1.1,.055)
   piece(lift,"ffbf32",0,.044,0,1.12,.058,1.01,.025)
   var rotors=[]
   for d in [-1,1]:
    piece(lift,"314159",d*.55,1.07,0,.046,2.12,.05)
    piece(lift,"ffad32",d*.48,2.12,0,.86,.145,.32,.071)
    var rotor=group(lift,d*.86,2.26,0)
    rotors.append(rotor)
    piece(rotor,"172941",0,0,0,.83,.055,.124,.026)
    piece(rotor,"52d6dc",0,.023,0,.108,.047,.83,.023)
    piece(rotor,"ffcb65",0,.047,0,.193,.108,.193,-1)
   piece(lift,"ff8f2f",0,2.129,0,.84,.38,.71,.177)
   var t=create_tween()
   t.tween_method(func(u):
    var ease=u*u*(3.-2.*u)
    lift.global_position=from.lerp(end,ease)+Vector3.UP*sin(PI*u)*2.41
    lift.rotation.z=-.093*sin(u*TAU)
    for r in 2:rotors[r].rotation.y=(1-2*r)*u*TAU*5.7
    p.get_meta("head").rotation.y=sin(PI*u)*.47*sign(end.x-from.x)
    for d in 2:p.get_meta("arms")[d].rotation.z=(2*d-1)*.82*sin(PI*u)
    ,0.,1.,.55+.024*from.distance_to(end))
   await t.finished
   lift.queue_free()
  rules.lanes[i].append(rules.lanes[first].pop_back())
  tone(695)
  first=-1
  busy=false
 else:
  tone(140)
  first=-1
 platforms()
 side_ui()
 if rules.complete()!=4:
  for source in 6:
   for dest in 6:
    if rules.can_move(source,dest):return
  panel(10,[[3,side_undo],[5,start],[7,home]])
  return
 if rules.complete()==4:
  used=moves.size()>rules.path.size()
  win()


func inspect_build(args):
 profile.lang=1
 mode=2
 level=1
 start()
 if args.has("reel9"):
  mode=3
  start()
  await get_tree().create_timer(.64).timeout
  var step=rules.path.front()
  await transfer(step[0])
  await get_tree().create_timer(.3).timeout
  await transfer(step[1])
  await get_tree().create_timer(.35).timeout
  mode=0
  level=1
  start()
  fast=true
  var route=solution.duplicate()
  for j in 11:await attempt(route[j])
  fast=false
  await attempt(route[11])
  await get_tree().create_timer(2.).timeout
  levels()
  await get_tree().create_timer(1.85).timeout
  get_tree().quit()
  return
 if args.has("v9"):
  mode=0
  level=1
  start()
  fast=true
  for step in solution.duplicate():await attempt(step)
  fast=false
  victory_sheet(3,120)
  for k in 20:await RenderingServer.frame_post_draw
  get_viewport().get_texture().get_image().save_png("/tmp/v9win.png")
  levels()
  for k in 4:await RenderingServer.frame_post_draw
  get_viewport().get_texture().get_image().save_png("/tmp/v9map.png")
 if args.has("review8"):
  mode=0
  start()
  fast=true
  for step in solution.duplicate():await attempt(step)
  fast=false
  victory_sheet(int(profile.wins[gamekey()]),int(profile.coins))
  for k in 14:await RenderingServer.frame_post_draw
  get_viewport().get_texture().get_image().save_png("/tmp/win08.png")
  mode=3
  start()
  for k in 3:await RenderingServer.frame_post_draw
  get_viewport().get_texture().get_image().save_png("/tmp/sort08.png")
  mode=0
  start()
  var ids=solution.duplicate()
  attempt(ids[0])
  await get_tree().create_timer(.32).timeout
  await tap_at(cam.unproject_position(fleet[ids[1]].position+Vector3.UP*.85))
  assert(queued_bus==ids[1])
  await RenderingServer.frame_post_draw
  get_viewport().get_texture().get_image().save_png("/tmp/queue08.png")
  while busy:await get_tree().process_frame
  assert(state.turn==2 and history.size()==2 and queued_bus==-1)
  print("Buffered move passed")
  get_tree().quit()
  return
 if args.has("testplay"):
  mode=3
  start()
  var step=rules.path.front()
  await transfer(step[0])
  await get_tree().create_timer(.28).timeout
  await transfer(step[1])
  await get_tree().create_timer(.5).timeout
  mode=4
  start()
  await reveal(0)
  var other=1
  while rules.cards[other]==rules.cards[0]:other+=1
  await reveal(other)
  await reveal(0)
  await reveal(rules.cards.rfind(rules.cards[0]))
  await get_tree().create_timer(.45).timeout
  get_tree().quit()
  return
 if args.has("allseven"):
  for m in [3,4,0,1,2]:
   mode=m
   level=7 if mode==1 else 1
   start()
   if m==3:await transfer(rules.path.front()[0])
   if m==4:
    await reveal(1)
    await reveal(rules.cards.rfind(rules.cards[1]) if rules.cards.find(rules.cards[1])==1 else rules.cards.find(rules.cards[1]))
    await reveal(6 if not pairs.has(6) else 7)
   for k in 3:await RenderingServer.frame_post_draw
   get_viewport().get_texture().get_image().save_png("/tmp/mode09-"+str(m)+".png")
  get_tree().quit()
  return
 if args.has("yard"):
  for m in 3:
   mode=m
   level=[1,7,1][m]
   start()
   for k in 4:await RenderingServer.frame_post_draw
   get_viewport().get_texture().get_image().save_png("/tmp/yard"+str(m)+".png")
  get_tree().quit()
  return
 if args.has("gates"):
  mode=1
  level=7
  start()
  for name in ["gates","shop","victory"]:
   if name=="shop":shop()
   if name=="victory":victory_sheet(3,120)
   for k in 5:await RenderingServer.frame_post_draw
   get_viewport().get_texture().get_image().save_png("/tmp/"+name+".png")
  get_tree().quit()
  return
 if args.has("demo"):
  mode=0
  start()
  for j in 2:
   var i=solution.front()
   highlight(i)
   await get_tree().create_timer(.5).timeout
   await attempt(i)
  await get_tree().create_timer(.4).timeout
  get_tree().quit()
  return
 if args.has("clip"):
  await get_tree().create_timer(.28).timeout
  for j in 2:
   var i=solution.front()
   highlight(i)
   await get_tree().create_timer(.4).timeout
   await attempt(i)
   await get_tree().create_timer(.38).timeout
  get_tree().quit()
  return
 for name in ["play","pause","settings","progress"]:
  match name:
   "pause":menu()
   "settings":settings.bind(menu).call()
   "progress":stats()
  for k in 6:await RenderingServer.frame_post_draw
  get_viewport().get_texture().get_image().save_png("/tmp/"+name+".png")
  print(name)
 get_tree().quit()
