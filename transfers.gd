extends RefCounted
var lanes=[]
var path=[]
var cards=[]
func generate(level):
 var rng=RandomNumberGenerator.new()
 rng.seed=level*5753
 cards=[]
 for i in 16:cards.append(i%8)
 for i in range(15,0,-1):
  var j=rng.randi_range(0,i)
  var tmp=cards[i]
  cards[i]=cards[j]
  cards[j]=tmp
 for retry in 100:
  lanes=[[0,0,0,0],[1,1,1,1],[2,2,2,2],[3,3,3,3],[],[]]
  path=[]
  for turn in 12+level:
   var choices=[]
   for i in 6:
    var src=lanes[i]
    if src.is_empty() or (src.size()>1 and src[-1]!=src[-2]):continue
    for j in 6:
     if i==j or lanes[j].size()==4:continue
     if src.size()==1 and lanes[j].is_empty():continue
     if not path.is_empty() and path[0]==[i,j]:continue
     choices.append([i,j])
   if choices.is_empty():break
   var pick=choices[rng.randi_range(0,choices.size()-1)]
   lanes[pick[1]].append(lanes[pick[0]].pop_back())
   path.push_front([pick[1],pick[0]])
  if path.size()>=min(10,6+level/5) and complete()==0:return
 assert(false)
func complete():
 var total=0
 for a in lanes:
  if a.size()==4 and a.count(a[0])==4:total+=1
 return total
func can_move(i,j):
 return i!=j and not lanes[i].is_empty() and lanes[j].size()<4 and (lanes[j].is_empty() or lanes[j].back()==lanes[i].back())
