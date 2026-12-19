extends RefCounted

const DOCK=-5.5
const LANE=-3.47
const OUTER=6.89
const MERGE=2.57

static func route(origin,side,target):
 var curve=Curve3D.new()
 curve.bake_interval=.045
 var x=side*OUTER
 var radius=min(1.32,(origin.z-LANE)*.49)
 var span=Vector3.RIGHT*radius*side
 var north=Vector3.FORWARD*radius
 var a=Vector3(x,0,origin.z)
 var b=Vector3(x,0,LANE)
 curve.add_point(origin)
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
  var limit=lerpf(17.,5.8,clampf(bend*1.3,0,1))
  if not departing and d>length-3.6:limit=min(limit,7.9)
  speeds.append(min(limit,sqrt(speeds[i-1]*speeds[i-1]+2.*64.*step)))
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
 var tween=p.create_tween()
 tween.tween_method(func(u):
  var stride=sin(u*TAU*minf(ceilf(dist/.52),maxf(1.,roundf(t*6.))))
  p.position=origin.lerp(end,u)+Vector3.UP*maxf(diff.y,0.)*sin(PI*u)*.32+Vector3.UP*abs(stride)*.053
  p.rotation.y=lerp_angle(start_angle,angle,minf(1.,u*4.))
  p.rotation.z=stride*.052
  for j in legs.size():
   legs[j].rotation.x=(1-2*j)*stride*.79
   arms[j].rotation.x=(2*j-1)*stride*.56
  ,0.,1.,t)
 return tween
