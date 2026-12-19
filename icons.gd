extends Control
var kind=0
const navy="9bc6ed"
func rect(x,y,w,h,r,col):
 var st=StyleBoxFlat.new()
 st.bg_color=Color(col)
 st.set_corner_radius_all(r)
 draw_style_box(st,Rect2(x,y,w,h))
func dot(x,y,r,c):
 draw_circle(Vector2(x,y),r,Color(c),true,-1,true)
func line(a,b,c,d,w,col):
 draw_line(Vector2(a,b),Vector2(c,d),Color(col),w,true)
 dot(a,b,w/2.,col)
 dot(c,d,w/2.,col)
func _draw():
 draw_set_transform(size*.5,0,Vector2.ONE*1.08)
 match kind:
  0:
   rect(-18,-14,36,32,7,"3266ae")
   rect(-18,-16,36,31,7,"3b68a1")
   rect(-18,-16,36,12,5,"ef5a54")
   for x in [-9,9]:line(x,-19,x,-13,4,navy)
   line(-7,4,-2,8,4,navy)
   line(-2,8,7,0,4,navy)
  1:
   rect(-16,-9,32,25,3,"ffc865")
   rect(-10,-5,20,21,3,navy)
   rect(-7,-1,14,16,2,"5dbeee")
   rect(-21,14,42,4,2,navy)
   line(-19,-7,0,-17,6,"24c6ac")
   line(0,-17,19,-7,6,"24c6ac")
   dot(0,-9,5,"ffffff")
   line(0,-11,0,-9,1.6,navy)
   line(0,-9,2,-8,1.6,navy)
  2:
   for i in 8:
    var d=Vector2.RIGHT.rotated(i*PI/4)
    line(d.x*13,d.y*13,d.x*17,d.y*17,7,"80aaf7")
   dot(0,0,16,"80aaf7")
   dot(0,0,10,navy)
   dot(0,0,6,"183254")
  3:
   draw_arc(Vector2(0,-5),9,PI,TAU,24,Color(navy),4,true)
   rect(-17,-7,34,26,6,"d45b27")
   rect(-17,-9,34,25,6,"ffa12c")
   for x in [-9,9]:dot(x,-5,2,navy)
   draw_arc(Vector2(0,0),7,.28,PI-.28,20,Color.WHITE,3,true)
  4:
   for x in [-1,1]:
    draw_arc(Vector2(x*9,-9),8,0,TAU,32,Color("ec862a"),4,true)
   rect(-3,2,6,14,2,"ed8825")
   rect(-12,-18,24,25,10,"ffb931")
   rect(-13,-18,26,6,2,"ffb931")
   line(-6,-13,-6,-7,3,"fff19a")
   rect(-12,13,24,6,3,navy)
  5:
   line(-12,13,10,0,5,navy)
   line(10,0,-10,-13,5,navy)
   for p in [Vector2(-12,13),Vector2(10,0),Vector2(-10,-13)]:
    dot(p.x,p.y,7,"24c6ac")
    dot(p.x,p.y,3,"e0ffec")
