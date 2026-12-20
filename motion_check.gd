extends SceneTree
const D=preload("res://drive.gd")
var tests=0
func check(c,end,out):
 var t=D.timeline(c,out)
 assert(c.sample_baked(c.get_baked_length()).distance_to(end)<.001)
 for j in range(1,t.size()):
  assert(is_finite(t[j]) and t[j]>t[j-1])
  assert(is_finite(D.heading(c,c.get_baked_length()*j/(t.size()-1))))
 tests+=1
func _init():
 for side in [-1,1]:
  for target in [-3.98,0,3.98]:
   var end=Vector3(target,0,D.DOCK)
   check(D.departure(end,side),Vector3(11*side,0,D.LANE),true)
   for row in 4:
    for count in range(1,5):
     for i in count:
      var start=D.stall(row,count,i)
      var path=D.route(start,side,target,row)
      assert(abs(angle_difference(D.heading(path,0),D.angle(row,side)))<.08)
      check(path,end,false)
 print("Endpoint, heading and time checks passed ",tests)
 quit()
