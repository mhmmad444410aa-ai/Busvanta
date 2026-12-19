extends SceneTree
func _init():
 var levels=[]
 var unique={}
 for mode in 3:
  for number in range(1,101):
   var p=preload("res://puzzle.gd").new()
   var path=p.generate(number,mode)
   assert(path!=null and path.size()==12)
   var signature=str(p.board,p.queue,p.dirs,p.sizes)
   assert(not unique.has(signature))
   unique[signature]=true
   var s=p.initial()
   var held=0
   for i in path:
    assert(p.legal(s,i))
    s=p.step(s,i)
    for pair in s.events:assert(p.queue[pair[0]]==p.board[pair[1]])
    held=max(held,3-s.bays.count(-1))
   assert(s.left.is_empty() and s.mask==4095 and s.bays.count(-1)==3)
   levels.append({"mode":mode,"level":number,"rows":p.sizes,"seats":p.seats,"board":p.board,"directions":p.dirs,"queue":p.queue,"solution":path,"peak_waiting":held,"states":p.seen.size()})
 for n in range(1,21):
  var p=preload("res://transfers.gd").new()
  p.generate(n)
  for c in 8:assert(p.cards.count(c)==2)
  levels.append({"mode":4,"level":n,"cards":p.cards})
  levels.append({"mode":3,"level":n,"lanes":p.lanes.duplicate(true),"solution":p.path})
  for pair in p.path:
   assert(p.can_move(pair[0],pair[1]))
   p.lanes[pair[1]].append(p.lanes[pair[0]].pop_back())
  assert(p.complete()==4)
 var f=FileAccess.open("/tmp/validation.json",FileAccess.WRITE)
 f.store_string(JSON.stringify(levels))
 f.close()
 print("Validated ",levels.size())
 quit()
