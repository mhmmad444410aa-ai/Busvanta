extends RefCounted
const path="user://profile.json"
static func read():
 var data={"version":1,"wins":{},"coins":0,"build":0,"lang":0,"sound":true,"buzz":true,"skin":0,"owned":[0]}
 for suffix in ["",".bak"]:
  if not FileAccess.file_exists(path+suffix):continue
  var json=JSON.new()
  if json.parse(FileAccess.get_file_as_string(path+suffix))!=OK:continue
  var v=json.data
  if not v is Dictionary or v.get("version")!=1 or not v.get("wins") is Dictionary:continue
  var valid=true
  for k in ["coins","build","lang","skin"]:
   if typeof(v.get(k)) not in [TYPE_FLOAT,TYPE_INT]:valid=false
   else:v[k]=int(v[k])
  if not valid or v.lang not in range(6) or v.build not in range(41) or v.skin not in range(4) or not v.get("owned") is Array:continue
  data.merge(v,true)
  if suffix!="":DirAccess.copy_absolute(path+suffix,path)
  break
 return data
static func write(data):
 var f=FileAccess.open(path+".tmp",FileAccess.WRITE)
 if f==null:return false
 f.store_string(JSON.stringify(data))
 f.flush()
 f.close()
 if FileAccess.file_exists(path) and DirAccess.rename_absolute(path,path+".bak")!=OK:return false
 return DirAccess.rename_absolute(path+".tmp",path)==OK
