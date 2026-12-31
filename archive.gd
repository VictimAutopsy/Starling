extends RefCounted

static func read_slot(path):
	if not FileAccess.file_exists(path): return null
	var f=FileAccess.open(path,FileAccess.READ)
	if not f or f.get_length()<4: return null
	if f.get_32()!=f.get_length()-4: return null
	f.seek(0)
	var data=f.get_var()
	if not data is Array or data.size() not in [3,5,6,7]: return null
	if not data[0] is Array or data[0].size()!=17: return null
	if not data[1] is Array or not data[2] is Array or data[2].size() not in [6,36]: return null
	if data.size()>=5 and (not data[3] is Array or data[4]<-1 or data[4]>=data[1].size()): return null
	if data[0][14] not in range(data[2].size()) or data[0][15] not in range(data[2].size()): return null
	return data

static func write_slot(path,data):
	var temp=path+".pending"
	var file=FileAccess.open(temp,FileAccess.WRITE)
	if not file: return false
	file.store_var(data)
	file.close()
	if read_slot(temp)==null: return false
	if read_slot(path)!=null:
		if DirAccess.copy_absolute(path,path+".bak.pending")!=OK: return false
		if DirAccess.rename_absolute(path+".bak.pending",path+".bak")!=OK: return false
	return DirAccess.rename_absolute(temp,path)==OK
