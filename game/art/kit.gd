extends RefCounted

var root
var lantern=false
var batches={}
var cache={}

func _init(parent):
	root=parent

static var textures={}
static func material(style):
	if not textures.has("grain"):
		var noise=FastNoiseLite.new()
		noise.frequency=.044
		noise.fractal_octaves=5
		noise.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		var tex=NoiseTexture2D.new()
		tex.width=512
		tex.height=512
		tex.noise=noise
		tex.seamless=true
		textures.grain=tex
	if not textures.has(style):
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://art/lacquer.gdshader")
		mat.set_shader_parameter("style",style)
		mat.set_shader_parameter("grain",textures.grain)
		textures[style]=mat
	return textures[style]

func primitive(kind,lit):
	var key=kind+str(lit)+str(lantern)
	if cache.has(key): return cache[key]
	var shape
	match kind:
		"orb":
			shape=SphereMesh.new()
			shape.radial_segments=10
			shape.rings=5
		"pole","cone","trunk","branch","rib":
			shape=CylinderMesh.new()
			shape.height=1.
			shape.radial_segments=10
			shape.rings=1
			if kind=="cone": shape.top_radius=0.
			if kind in ["trunk","branch"]: shape.top_radius=.325
			if kind=="rib": shape.radial_segments=6
		_:
			shape=BoxMesh.new()
	var m=StandardMaterial3D.new()
	m.vertex_color_use_as_albedo=true
	m.vertex_color_is_srgb=true
	m.roughness=.8
	if lantern:
		m.distance_fade_mode=BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER
		m.distance_fade_min_distance=2.96
		m.distance_fade_max_distance=3.77
	if lit: m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	match kind:
		"branch": shape.material=material(4)
		"timber","trunk": shape.material=material(4 if lantern else 1)
		"slab": shape.material=material(3)
		"rib": shape.material=material(2)
		_: shape.material=m
	cache[key]=shape
	return shape

func put(kind,pos,size,tint,angles=Vector3.ZERO,lit=false):
	var mesh=primitive(kind,lit)
	if not batches.has(mesh): batches[mesh]=[]
	var basis=Basis.from_euler(angles) if angles is Vector3 else angles
	batches[mesh].append([Transform3D(basis*Basis.from_scale(size),pos),Color(tint) if tint is String else tint])

func box(pos,size,tint,angles=Vector3.ZERO,lit=false):
	put("box",pos,size,tint,angles,lit)

func orb(pos,size,tint,lit=false):
	put("orb",pos,size,tint,Vector3.ZERO,lit)

func beam(a,b,w,color,lit=false):
	var d=b-a
	if d.length()<.0001: return
	put("pole",(a+b)*.5,Vector3(w,d.length(),w),color,Basis(Quaternion(Vector3.UP,d.normalized())),lit)

func finish():
	for mesh in batches:
		var pieces=batches[mesh]
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		mm.mesh=mesh
		mm.instance_count=pieces.size()
		for i in pieces.size():
			mm.set_instance_transform(i,pieces[i][0])
			mm.set_instance_color(i,pieces[i][1])
		var group=MultiMeshInstance3D.new()
		group.multimesh=mm
		if mesh.material is StandardMaterial3D and mesh.material.shading_mode==BaseMaterial3D.SHADING_MODE_UNSHADED:
			group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(group)
	batches.clear()
