extends RefCounted
var board=[]
var dirs=[]
var queue=[]
var mode=0
var seen={}
var rows=[]
var sizes=[]
var offsets=[]
var seats=[]
func seats_for(id):return seats[id]

func legal(s,i):
 if s.mask & (1<<i):return false
 if mode==2 and rows[i]==s.turn%4:return false
 if rows[i]==3:return s.bays.has(-1)
 for j in range(offsets[rows[i]],offsets[rows[i]]+sizes[rows[i]]):
  if (j-i)*dirs[i]>0 and not s.mask & (1<<j):return false
 return s.bays.has(-1)

func initial():
 return {"mask":0,"turn":0,"bays":[-1,-1,-1],"left":range(12),"events":[]}

func step(s,i):
 var r=s.duplicate(true)
 r.mask|=1<<i
 r.turn+=1
 r.events=[]
 r.bays[r.bays.find(-1)]=i
 while true:
  var match_id=-1
  for group in r.left.slice(0,2 if mode==1 else 1):
   for bus in r.bays:
    if bus>=0 and board[bus]==queue[group]:
     match_id=bus
     r.events.append([group,bus])
     r.left.erase(group)
     r.bays[r.bays.find(bus)]=-1
     break
   if match_id>=0:break
  if match_id<0:break
 return r

func solve(s):
 if s.left.is_empty():return []
 var key=str(s.mask,s.bays,s.left)
 if seen.has(key):return null
 seen[key]=true
 for priority in [true,false]:
  for i in 12:
   if (board[i]==queue[s.left[0]])!=priority or not legal(s,i):continue
   var path=solve(step(s,i))
   if path!=null:
    path.push_front(i)
    return path
 return null

func generate(number,kind):
 mode=kind
 var rng=RandomNumberGenerator.new()
 rng.seed=number*311+kind*14009
 var colours=min(5,3+int(number/12))
 seats=[2,2,2,2,2] if number<5 else [2,1,3,2,2]
 sizes=[3,3,3,3]
 if number>1:
  var a=(number+kind)%4
  var b=(a+1+(number/4)%3)%4
  sizes[a]=2
  sizes[b]=4
 rows=[]
 offsets=[]
 for row in 4:
  offsets.append(rows.size())
  for j in sizes[row]:rows.append(row)
 for attempt in 500:
  board=[]
  dirs=[]
  for row in 4:
   var split=rng.randi_range(0,sizes[row])
   for col in sizes[row]:
    dirs.append(-1 if col<split else 1)
    board.append(board.size()%colours)
  for i in range(11,0,-1):
   var j=rng.randi_range(0,i)
   var tmp=board[i]
   board[i]=board[j]
   board[j]=tmp
  queue=[]
  var s=initial()
  for k in 12:
   var options=[]
   for i in 12:
    if legal(s,i):options.append(i)
   if options.is_empty():break
   var i=options[rng.randi_range(0,options.size()-1)]
   queue.append(board[i])
   s.mask|=1<<i
   s.turn+=1
  if queue.size()!=12:continue
  for k in min(16,number/2+kind*3):
   var i=rng.randi_range(0,11)
   var j=rng.randi_range(0,11)
   var tmp=queue[i]
   queue[i]=queue[j]
   queue[j]=tmp
  seen.clear()
  var solution=solve(initial())
  if solution!=null:return solution
 push_error("No valid level")
 return null
