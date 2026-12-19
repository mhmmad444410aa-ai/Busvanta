extends Control
var kind=""
func stroke(points):
 draw_polyline(PackedVector2Array(points),Color("ffda81"),5,true)
 for p in points:draw_circle(p,2.5,Color("ffda81"))
func _draw():
 draw_set_transform(size/2)
 match kind:
  "bag":
   draw_rect(Rect2(-11,-6,22,20),Color("ffda81"))
   draw_arc(Vector2(0,-5),6,PI,TAU,16,Color("ffda81"),3,true)
  "pause":
   for d in [-6,6]:
    draw_rect(Rect2(d-3.5,-10,7,20),Color("ffda81"))
    for y in [-10,10]:draw_circle(Vector2(d,y),3.5,Color("ffda81"))
  "coin":
   for a in [[17,"bf630c"],[15,"ffe471"],[12,"ffac0d"]]:draw_circle(Vector2.ZERO,a[0],Color(a[1]))
   draw_colored_polygon([Vector2(0,-9),Vector2(6,0),Vector2(0,9),Vector2(-6,0)],Color("fff49b"))
  "hint":
   draw_circle(Vector2(0,-4),11,Color("fffbc0"))
   stroke([Vector2(-4,9),Vector2(4,9)])
   stroke([Vector2(-2,15),Vector2(2,15)])
   for i in 5:
    var d=Vector2.RIGHT.rotated(-i*PI/4)
    draw_line(d*15+Vector2.UP*4,d*20+Vector2.UP*4,Color("ffda81"),3,true)
  "undo":
   stroke([Vector2(-5,-15),Vector2(-16,-5),Vector2(-5,5)])
   stroke([Vector2(-14,-5),Vector2(6,-5)])
   draw_arc(Vector2(5,5),10,-PI/2,PI/2,22,Color("ffda81"),5,true)
   stroke([Vector2(5,15),Vector2(-4,15)])
  "restart":
   draw_arc(Vector2.ZERO,14,-PI*.42,PI*1.33,40,Color("ffda81"),5,true)
   stroke([Vector2(-15,-8),Vector2(-6,-14),Vector2(-5,-3)])
  "play":
   draw_colored_polygon([Vector2(-10,-16),Vector2(17,0),Vector2(-10,16)],Color("ffda81"))
  "daily":
   draw_rect(Rect2(-14,-11,28,25),Color("ffda81"))
   draw_rect(Rect2(-14,-10,28,6),Color("ffce5c"))
   for i in [-7,7]:stroke([Vector2(i,-14),Vector2(i,-9)])
   for i in 3:
    for j in 2:draw_circle(Vector2(i*8-8,j*7+2),2.4,Color("e86543"))
  "settings":
   for i in 8:
    var d=Vector2.RIGHT.rotated(i*PI/4)
    stroke([d*10,d*15])
   draw_arc(Vector2.ZERO,9,0,TAU,48,Color("ffda81"),7,true)
  "station":
   draw_colored_polygon([Vector2(-18,-4),Vector2(0,-16),Vector2(18,-4)],Color("ffda81"))
   for i in [-10,0,10]:stroke([Vector2(i,0),Vector2(i,11)])
   stroke([Vector2(-14,14),Vector2(14,14)])
  "stats":
   for i in 3:draw_rect(Rect2(i*10-14,[-2,-14,-8][i],8,[16,28,22][i]),Color("ffda81"))
  "levels":
   for i in 4:draw_rect(Rect2(-14+i%2*16,-14+i/2*16,12,12),Color("ffda81"))
