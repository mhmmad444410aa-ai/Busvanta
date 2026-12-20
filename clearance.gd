extends SceneTree
const D=preload("res://drive.gd")
var probes=0
func footprint(point,yaw,compact):
 var axis=Vector2(cos(yaw),-sin(yaw))
 return [Vector2(point.x,point.z),axis*(1.11 if compact else 1.47),axis.orthogonal()*.81]
func intersects(a,b):
 var delta=b[0]-a[0]
 if delta.length_squared()>11:return false
 for axis in [a[1],a[2],b[1],b[2]]:
  if abs(delta.dot(axis))>=abs(a[1].dot(axis))+abs(a[2].dot(axis))+abs(b[1].dot(axis))+abs(b[2].dot(axis)):return false
 return true
func _init():
 for row in 4:
  for count in [2,3,4]:
   for i in count:
    for side in [-1,1]:
     for target in [-3.98,0.,3.98]:
      var blocks=[]
      for other in 4:
       for size in [2,3,4]:
        for j in size:
         if other==row and (count!=size or i==j or (row!=3 and (j-i)*side>0)):continue
         blocks.append(footprint(D.stall(other,size,j),D.angle(other,1),size==4 and other!=3))
      for slot in [-3.98,0.,3.98]:
       if slot!=target:blocks.append(footprint(Vector3(slot,0,D.DOCK),0,false))
      var path=D.route(D.stall(row,count,i),side,target,row)
      for c in [path,D.departure(Vector3(target,0,D.DOCK),-side)]:
       for k in ceili(c.get_baked_length()/.08)+1:
        var pos=c.sample_baked(k*.08)
        var bus=footprint(pos,D.heading(c,k*.08),count==4 and row!=3)
        probes+=1
        for block in blocks:
         if intersects(bus,block):
          print("Conflict ",row," ",count," ",i," ",side," ",target," at ",pos," with ",block)
          quit(1)
          return
 print("Clearance samples passed ",probes)
 quit()
