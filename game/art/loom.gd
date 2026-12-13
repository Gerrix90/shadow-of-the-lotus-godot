extends RefCounted
# Indexed profile surfaces. Each row holds height, two radii, optional offset and pleat depth.
var v=PackedVector3Array()
var n=PackedVector3Array()
var c=PackedColorArray()
var uv=PackedVector2Array()
var ix=PackedInt32Array()
static var fabrics={}
static var forms={}

func point(p,normal,color,st):
	v.append(p)
	n.append(normal)
	c.append(color)
	uv.append(st)

func quad(a,b,d,e):
	ix.append_array(PackedInt32Array([a,b,d,a,d,e]))

func lathe(rows,tint,segments=24,origin=Vector3.ZERO,tilt=0.,flutes=9):
	var start=v.size()
	var rot=Basis(Vector3.BACK,tilt)
	for j in rows.size():
		var row=rows[j]
		var prev=rows[maxi(j-1,0)]
		var next=rows[mini(j+1,rows.size()-1)]
		for i in segments+1:
			var a=TAU*i/segments
			var pleat=row[4] if row.size()>4 else 0.
			var phase=a*flutes+row[0]*4.
			var fold=pleat*(cos(phase)+.35*cos(phase*2.))
			var p=Vector3(sin(a)*(row[1]+fold),row[0],cos(a)*(row[2]+fold))
			if row.size()>3: p.z+=row[3]
			var dy=Vector3(sin(a)*(next[1]-prev[1]),next[0]-prev[0],cos(a)*(next[2]-prev[2]))
			var tan=Vector3(cos(a)*row[1],0,-sin(a)*row[2])-Vector3(sin(a),0,cos(a))*pleat*flutes*sin(phase)
			var color=Color(tint).darkened(maxf(0,-fold)*9.)
			point(origin+rot*p,rot*tan.cross(dy).normalized(),color,Vector2(a*.18,row[0]))
			if j>0 and i>0:
				var u=v.size()-1
				quad(u-segments-2,u-1,u,u-segments-1)

func bake(material):
	var a=[]
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=v
	a[Mesh.ARRAY_NORMAL]=n
	a[Mesh.ARRAY_COLOR]=c
	a[Mesh.ARRAY_TEX_UV]=uv
	a[Mesh.ARRAY_INDEX]=ix
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	mesh.surface_set_material(0,material)
	return mesh

static func cloth():
	if not fabrics.has("weave"):
		var m=ShaderMaterial.new()
		m.shader=preload("res://art/weave.gdshader")
		fabrics.weave=m
	return fabrics.weave

func wear(parent,key):
	if not forms.has(key): forms[key]=bake(cloth())
	var item=MeshInstance3D.new()
	item.mesh=forms[key]
	parent.add_child(item)
	return item
