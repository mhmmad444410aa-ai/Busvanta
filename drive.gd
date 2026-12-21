extends RefCounted

const DOCK=-5.5
const LANE=-3.30
const OUTER=6.89
const MERGE=2.08

const DEPTH=[-.77,2.46,5.76,9.14]
static func stall(row,count,index):
 return Vector3((index-(count-1)*.5)*minf(4.,10.32/count),0,DEPTH[row])

static func angle(row,side):
 if row==3:return -PI*.5
 return (PI if side<0 else 0.)+(.405 if row==1 else 0.)

static func route(origin,side,target,row=0):
 var curve=Curve3D.new()
 curve.bake_interval=.045
 var x=side*OUTER
 var radius=min(1.32,(origin.z-LANE)*.49)
 var span=Vector3.RIGHT*radius*side
 var north=Vector3.FORWARD*radius
 var a=Vector3(x,0,11.93 if row==3 else origin.z)
 var b=Vector3(x,0,LANE)
 if row==3:
  var turn=Vector3(origin.x,0,a.z)
  curve.add_point(origin)
  curve.add_point(turn+north,Vector3.ZERO,-north*.552)
  curve.add_point(turn+span,-span*.552)
 elif row==1:
  var axis=Vector3.RIGHT.rotated(Vector3.UP,angle(row,side))
  curve.add_point(origin,Vector3.ZERO,axis*.79)
  curve.add_point(origin+Vector3.RIGHT*side*1.47,Vector3.LEFT*side*.49)
 else:curve.add_point(origin)
 curve.add_point(a-span,Vector3.ZERO,span*.552)
 curve.add_point(a+north,-north*.552)
 curve.add_point(b-north,Vector3.ZERO,north*.552)
 var reach=min(MERGE,OUTER-abs(target)-radius-.04) if target*side>0 else MERGE
 var h=Vector3.RIGHT*side*reach*.42
 curve.add_point(b-span,span*.552)
 curve.add_point(Vector3(target+side*reach,0,LANE),Vector3.ZERO,-h)
 curve.add_point(Vector3(target,0,DOCK),h)
 return curve

static func departure(origin,side):
 var curve=Curve3D.new()
 curve.bake_interval=.04
 var h=Vector3.RIGHT*side*MERGE*.42
 curve.add_point(origin,Vector3.ZERO,h)
 curve.add_point(Vector3(origin.x+side*MERGE,0,LANE),-h)
 curve.add_point(Vector3(side*11,0,LANE))
 return curve

static func heading(path,d):
 var diff=path.sample_baked(d+.08)-path.sample_baked(d-.08)
 return atan2(-diff.z,diff.x)

# Arc-length speed plan with forward acceleration and reverse braking limits.
static func timeline(path,departing):
 var length=path.get_baked_length()
 var count=ceili(length/.15)
 var step=length/count
 var speeds=PackedFloat32Array()
 var times=PackedFloat32Array()
 speeds.append(0.)
 times.append(0.)
 for i in range(1,count+1):
  var d=step*i
  var bend=abs(angle_difference(heading(path,d-.4),heading(path,d+.4)))
  var limit=lerpf(16.,5.4,clampf(bend*1.3,0,1))
  if not departing and d>length-3.6:limit=min(limit,7.9)
  speeds.append(min(limit,sqrt(speeds[i-1]*speeds[i-1]+2.*45.*step)))
 if not departing:speeds[count]=0.
 for i in range(count-1,-1,-1):
  speeds[i]=min(speeds[i],sqrt(speeds[i+1]*speeds[i+1]+2.*42.*step))
 for i in count:
  times.append(times[i]+2.*step/(speeds[i]+speeds[i+1]))
 return times

static func follow(n,path,distance):
 n.rotation.y=heading(path,distance)
 n.position=path.sample_baked(distance)
 for wheel in n.get_meta("wheels",[]):
  wheel.rotation.z=-distance/.265

static func roll(n,path,departing,instant):
 var length=path.get_baked_length()
 var lamps=n.get_meta("brakes")
 lamps.hide()
 var body=n.get_meta("shell",null)
 if not instant:
  var schedule=timeline(path,departing)
  var tween=n.create_tween()
  tween.tween_method(func(time):
   var j=clampi(schedule.bsearch(time),1,schedule.size()-1)
   var t=inverse_lerp(schedule[j-1],schedule[j],time)
   var d=(j-1+t)*length/(schedule.size()-1)
   follow(n,path,d)
   lamps.visible=not departing and length-d<1.12
   if body:
    var bank=angle_difference(heading(path,d-.35),heading(path,d+.35))
    body.rotation.x=clampf(-bank*.06,-.046,.046)
    body.rotation.z=.022*exp(-d*1.7)-.032*exp(-abs(length-d-.27)*4.)
    body.position.y=.012*sin(d*4.)-.035*exp(-abs(length-d-.19)*7.)
   ,0.,schedule[-1],schedule[-1])
  await tween.finished
  if not departing and body:
   var spring=n.create_tween()
   spring.tween_method(func(u):
    body.rotation.z=-.013*cos(8*u)*exp(-4*u)
    body.position.y=-.011*cos(8*u)*exp(-4*u)
    ,0.,1.,.155)
   await spring.finished
 lamps.visible=not departing
 follow(n,path,length)
 if body:
  body.rotation=Vector3.ZERO
  body.position.y=0.

static func walk(p,end,t):
 var origin=p.position
 var diff=end-origin
 var dist=Vector2(diff.x,diff.z).length()
 var start_angle=p.rotation.y
 var angle=atan2(diff.x,diff.z)
 var legs=p.get_meta("legs",[])
 var arms=p.get_meta("arms",[])
 var head=p.get_meta("head")
 var tween=p.create_tween()
 for arm in arms:arm.rotation.z=0.
 tween.tween_method(func(u):
  var stride=sin(u*TAU*minf(ceilf(dist/.52),maxf(1.,roundf(t*6.))))
  p.position=origin.lerp(end,u)+Vector3.UP*maxf(diff.y,0.)*sin(PI*u)*.32+Vector3.UP*abs(stride)*.053
  p.rotation.y=lerp_angle(start_angle,angle,minf(1.,u*4.))
  p.rotation.z=stride*.052
  head.rotation.y=stride*.11
  head.rotation.x=-.51+.15*sin(u*PI)+.048*abs(stride)
  head.rotation.z=-p.rotation.z*.6
  for j in legs.size():
   legs[j].rotation.x=(1-2*j)*stride*.79
   legs[j].position.y=.21+.052*maxf(0.,stride*(1-2*j))
   arms[j].rotation.x=(2*j-1)*stride*.56
  ,0.,1.,t)
 return tween
