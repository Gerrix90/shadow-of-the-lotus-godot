extends RefCounted
const Loom=preload("res://art/loom.gd")
var rng=RandomNumberGenerator.new()
var kit
var groups=[]
var parent

func _init(root,k):
	parent=root
	kit=k
	rng.seed=379
	for i in 4: groups.append([])

func cluster(count,kind):
	var geo=Loom.new()
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.roughness=.88
	if kind<2:
		mat.distance_fade_mode=BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER
		mat.distance_fade_min_distance=3.4
		mat.distance_fade_max_distance=4.45
	for i in count:
		var d=Vector3(cos(i*2.4),0,sin(i*2.4))
		var side=d.cross(Vector3.UP)
		var rad=sqrt(rng.randf())
		var p=d*rad
		var h=rng.randf_range(-.33,.41)*(1.18-rad*.61)
		p.y=h
		var color=Color("ffd0d0").lerp(Color("a32b57"),clampf(.37-h*1.31+rng.randf_range(-.28,.24),0.,1.))
		var dir=d*rng.randf_range(.08,.2)+Vector3.UP*rng.randf_range(-.19,.18)
		var wide=rng.randf_range(.054,.145)
		var normal=(p+Vector3.UP*.79).normalized()
		match kind:
			1:
				p.y=h*.39-rad*.26
				dir=d*.34+Vector3.UP*rng.randf_range(-.11,.12)
				wide=.103
				color=Color("10243a").lerp(Color("366763"),.51+h)
			2:
				p*=.39
				p.y=-.08
				wide=rng.randf_range(.012,.05)
				dir=d*(.06+rad*.25)+Vector3.UP*(1.03-rad*.62)*rng.randf_range(.68,1.)
				color=Color("28524b").lerp(Color("82ab86"),rng.randf())
			3:
				p.y=.012+rng.randf()*.006
				wide=.021
				dir=d*.072
				color=Color("f28c9e")
		var first=geo.v.size()
		geo.point(p,normal,color.darkened(.41),Vector2.ZERO)
		geo.point(p+dir*.52+side*wide,normal,color,Vector2(1,.5))
		geo.point(p+dir+Vector3.DOWN*wide*.23,normal,color.lightened(.08),Vector2.ONE)
		geo.point(p+dir*.48-side*wide,normal,color,Vector2(0,.5))
		geo.quad(first,first+1,first+2,first+3)
	return geo.bake(mat)

func plant(kind,p,s):
	groups[kind].append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU)*Basis.from_scale(s),p))

func limb(a,b,w):
	var d=b-a
	kit.put("branch",(a+b)*.5,Vector3(w,d.length()+w*.36,w),"492936",Basis(Quaternion(Vector3.UP,d.normalized())))

func plum(p,s):
	var knot=p+Vector3(.34,1.48,.08)*s
	var fork=p+Vector3(-.08,2.75,.09)*s
	limb(p,knot,.63*s)
	limb(knot,fork,.47*s)
	for i in 10:
		var d=Vector3(sin(i*2.4),0,cos(i*2.4))
		limb(p+d*.78*s,knot.lerp(p,.59),.23*s)
		var q=fork+(d*rng.randf_range(1.33,2.93)+Vector3.UP*rng.randf_range(1.13,3.04))*s
		var elbow=fork.lerp(q,.58)-Vector3.UP*.44*s
		limb(fork,elbow,.265*s)
		limb(elbow,q,.171*s)
		for j in 6:
			var top=q+Vector3(rng.randf_range(-1.,1.),rng.randf_range(-.43,.69),rng.randf_range(-1.,1.))*s
			var mid=elbow.lerp(top,.66)-Vector3.UP*.16
			limb(elbow,mid,.091*s)
			limb(mid,top,.05*s)
			var size=Vector3(rng.randf_range(.65,1.35),rng.randf_range(.79,1.21),rng.randf_range(.74,1.19))*s
			parent.trees.append(AABB(top-size*Vector3(1.12,.55,1.12),size*Vector3(2.24,1.1,2.24)))
			plant(0,top,size)
			plant(0,top+Vector3.UP*.16,size*.85)
		plant(3,p+d*rng.randf_range(1.,3.),Vector3.ONE*s)

func pine(p,h):
	limb(p,p+Vector3.UP*h,.33)
	for i in 24:
		var a=2.4*i
		var u=i/24.
		var offset=Vector3(sin(a),0,cos(a))*(.19-.174*u)*h
		var base=p+Vector3.UP*h*(.35+.64*u)
		limb(base,base+offset,.13*(1.-u*.7))
		plant(1,base+offset*.75,Vector3(.23,.18,.21)*h*(1.-u*.88))

func finish():
	for i in 4:
		var instances=groups[i]
		if instances.is_empty(): continue
		var batch=MultiMesh.new()
		batch.transform_format=MultiMesh.TRANSFORM_3D
		batch.mesh=cluster([215,65,46,32][i],i)
		batch.instance_count=instances.size()
		for j in instances.size(): batch.set_instance_transform(j,instances[j])
		var group=MultiMeshInstance3D.new()
		group.multimesh=batch
		group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(group)
