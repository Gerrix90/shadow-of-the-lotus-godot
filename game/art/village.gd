extends Node3D
const Kit=preload("res://art/kit.gd")
const RED="bb3433"
const INK="172138"
const GOLD="df9952"
const LIGHT="ffba66"
var k
var garden
const Loom=preload("res://art/loom.gd")
var tiles=Loom.new()
var rng=RandomNumberGenerator.new()
var env
var rain
var trees=[]
var sun
var target
var home
var beacons=[]
var pools=[]
var glow_material

func rnd(a,b):
	return rng.randf_range(a,b)

func build(world):
	rng.seed=1834
	k=Kit.new(self)
	garden=preload("res://art/garden.gd").new(self,k)
	sky()
	ground(world)
	for l in world.lights: lantern(l,2.4)
	for b in world.buildings: house(b.get_center()*Vector3(1,0,1))
	for b in world.obstacles:
		if b.size.y<2: crate(b.get_center())
	for z in [10,-19]: torii(Vector3(0,0,z))
	for x in world.BRIDGES: bridge(x,world)
	castle(Vector3(0,0,-37.2),5,1.)
	for side in [-1,1]:
		castle(Vector3(side*25,0,-37),3,.8)
		for z in range(-34,34,7):
			house(Vector3(side*32,-.6,z))
			garden.pine(Vector3(side*rnd(27,30),0,z),rnd(5,9))
		for x in range(6,35,7):
			house(Vector3(side*x,-.2,39))
			garden.pine(Vector3(side*x,-.3,-27),rnd(5,8))
		for point in [Vector3(5.45,0,19.15),Vector3(12.8,0,9.12),Vector3(18.43,0,-1),Vector3(12.7,0,-20.2),Vector3(21,0,21),Vector3(26,0,-16)]:
			garden.plum(point*Vector3(side,1,1),rnd(.82,1.3)*(.63 if point.x<14 else 1.))
		for z in range(-25,27,4):
			k.box(Vector3(side*26.8,1.05,z),Vector3(.8,2.1,4.1),"483d4a")
			k.box(Vector3(side*26.8,2.17,z),Vector3(1.15,.26,4.1),INK)
		for z in [-28,32]:
			k.box(Vector3(side*13.5,1.0,z),Vector3(27,2.0,.56),"564759")
			k.box(Vector3(side*13.5,2.1,z),Vector3(27,.25,1.),INK)
			for x in range(0,28,4):
				k.put("timber",Vector3(side*x,1.17,z),Vector3(.42,2.34,.75),"552b34")
				for y in [.27,1.83]: k.box(Vector3(side*(x+2),y,z),Vector3(4.,.1,.68),INK)
			for i in 99:
				k.put("rib",Vector3(side*i*.274,2.29,z),Vector3(.159,1.18,.159),"475870",Vector3(PI/2,0,0))
			for y in range(3):
				for x in 20:
					k.put("slab",Vector3(side*(x*1.36+.69*(y%2)),y*.19+.097,z),Vector3(1.346,.186,.93-.06*y),"453d4b")
	ridgelines()
	for i in 130:
		var pos=Vector3(rnd(-44,44),0,rnd(-50,50))
		if abs(pos.x)>35 or abs(pos.z)>38: garden.pine(pos,rnd(5,14))
	var canopy=MeshInstance3D.new()
	canopy.mesh=tiles.bake(Kit.material(2))
	add_child(canopy)
	garden.finish()
	k.finish()
	weather()
	markers()
	signal_fires()

func sky():
	env=Environment.new()
	env.background_mode=Environment.BG_SKY
	var sk=Sky.new()
	var sh=ShaderMaterial.new()
	sh.shader=preload("res://art/night.gdshader")
	sk.sky_material=sh
	sk.radiance_size=Sky.RADIANCE_SIZE_64
	env.sky=sk
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("adbfe5")
	env.ambient_light_energy=.41
	env.fog_enabled=true
	env.fog_light_color=Color("49678c")
	env.fog_density=.009
	env.fog_sky_affect=.1
	env.fog_light_energy=.94
	var we=WorldEnvironment.new()
	we.environment=env
	add_child(we)
	sun=DirectionalLight3D.new()
	sun.light_color=Color("b6d6ff")
	sun.light_energy=1.02
	sun.rotation_degrees=Vector3(-47,152,0)
	sun.shadow_enabled=true
	sun.shadow_opacity=.83
	sun.directional_shadow_max_distance=62
	add_child(sun)

func ground(world):
	k.box(Vector3(0,-1.1,-11),Vector3(95,2.14,42),"353949")
	k.box(Vector3(0,-1.1,31),Vector3(95,2.14,24),"353949")
	for z in range(-26,27):
		if z>=10 and z<19: continue
		for x in range(-26,26,2):
			var tone=Color("43485c") if abs(x)<5 or abs(abs(x)-16)<3 else Color("303949")
			k.put("slab",Vector3(x+1,-.084,z+.5),Vector3(1.993,.165,.994),tone.lightened(rnd(.0,.058)))
		for side in [-1,1]:
			for x in [4.34,12.95,18.05]:
				k.box(Vector3(x*side,.02,z+.5),Vector3(.22,.08,.995),"6c6571")
	for x in range(-35,35):
		for z in [10,19]:
			k.box(Vector3(x,-.5,z),Vector3(.985,.93,.34),"4b4a54")
			for i in 3:
				var a=Vector3(x+rnd(-.6,.6),.018,z+rnd(-1.8,1.8))
				if abs(a.x)>3 and abs(abs(a.x)-16)>2.1 and not world.in_river(a):
					k.orb(a,Vector3(.95,rnd(.27,.85),.72),"354858")
					garden.plant(2,a,Vector3(1.,rnd(.54,1.25),1.))
	for i in 930:
		var a=Vector3(rnd(-25,25),.012,rnd(-24,25))
		if a.z<10 or a.z>19:
			k.box(a,Vector3(.042,.01,rnd(.045,.125)),Color("ee7782").darkened(rnd(.0,.4)),Vector3(0,rnd(0,6),0))
	var river=MeshInstance3D.new()
	river.mesh=PlaneMesh.new()
	river.mesh.size=Vector2(96,10)
	river.position=Vector3(0,-.52,14.5)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://art/water.gdshader")
	river.material_override=mat
	add_child(river)

func light(p,color,power,reach):
	var l=OmniLight3D.new()
	l.position=p
	l.light_color=Color(color)
	l.light_energy=power
	l.omni_range=reach
	l.omni_attenuation=1.55
	add_child(l)
	return l

func halo(pos,size):
	var glow=MeshInstance3D.new()
	glow.mesh=QuadMesh.new()
	glow.mesh.size=Vector2.ONE*size
	glow.position=pos
	glow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://art/halo.gdshader")
	glow.material_override=mat
	add_child(glow)

func lantern(p,h):
	k.lantern=true
	var top=p+Vector3.UP*h
	for i in 3:
		k.put("slab",p+Vector3.UP*(.07+.12*i),Vector3(.63-.099*i,.13,.63-.099*i),"484052")
	k.put("timber",p+Vector3.UP*h*.5,Vector3(.154,h,.154),"902933")
	for y in [.4,.49,h-.56,h-.436]:
		k.box(p+Vector3.UP*y,Vector3(.217,.044,.217),GOLD)
	for i in 8:
		var a=i*PI/4
		var d=Vector3(sin(a),0,cos(a))
		k.beam(top+d*.27-Vector3.UP*.32,top+d*.27+Vector3.UP*.32,.031,INK)
		k.beam(top+d*.31-Vector3.UP*.342,top-Vector3.UP*.58,.042,RED)
	for i in 9:
		var y=(i-4)*.069
		k.put("pole",top+Vector3.UP*y,Vector3(.512,.067,.512),"ffe1a0" if abs(y)<.19 else "ff9837",Vector3.ZERO,true)
	for f in [-1,1]:
		k.put("pole",top+Vector3.UP*.332*f,Vector3(.736,.077,.736),INK)
		k.put("pole",top+Vector3.UP*.367*f,Vector3(.745,.023,.745),GOLD)
	for i in 5:
		var r=.91-.17*i
		k.put("trunk",top+Vector3.UP*(.393+i*.042),Vector3(r,.076,r),INK)
	k.orb(top+Vector3.UP*.639,Vector3(.105,.16,.105),GOLD)
	halo(top,3.15)
	pools.append(light(top,"ff8029",3.75,5.8))
	k.lantern=false

func bridge(x,w):
	var width=2.32 if x==0 else 1.73
	for i in 24:
		var z=10+(i+.5)*.375
		var y=w.deck(z)
		var a=-atan((w.deck(z+.1875)-w.deck(z-.1875))/.375)
		k.put("timber",Vector3(x,y-.108,z),Vector3(width*2,.216,.372),"864539" if i%3==1 else "713934",Vector3(a,0,0))
		for side in [-1,1]:
			var p=Vector3(x+width*side,y,z)
			for h in [.32,.92]: k.put("timber",p+Vector3.UP*h,Vector3(.145,.13,.39),RED,Vector3(a,0,0))
			k.box(p+Vector3.UP*.975,Vector3(.17,.047,.398),INK,Vector3(a,0,0))
			k.box(p+Vector3.UP*.623,Vector3(.085,.62,.073),RED)
			k.box(p+Vector3.UP*.22,Vector3(.19,.058,.39),GOLD,Vector3(a,0,0))
			if i%3==0:
				k.box(p+Vector3.UP*.46,Vector3(.19,1.34,.19),RED)
				k.box(p+Vector3.UP*1.14,Vector3(.24,.14,.24),GOLD)
				k.orb(p+Vector3.UP*1.25,Vector3(.145,.169,.145),GOLD)
				k.put("pole",p+Vector3.UP*1.32,Vector3(.072,.108,.072),INK)
				for level in [.16,.87]: k.box(p+Vector3.UP*level,Vector3(.216,.067,.216),INK)
			if i==0 or i==23: lantern(p,1.56)

func torii(p):
	shrine_cord(p)
	for s in [-1,1]:
		var base=p+Vector3(3.15*s,0,0)
		k.put("trunk",base+Vector3.UP*2.97,Vector3(.55,5.94,.55),RED)
		k.beam(base,base+Vector3.UP*.82,.56,INK)
		for y in [.8,4.65,5.6]: k.beam(base+Vector3.UP*y,base+Vector3.UP*(y+.15),.57,GOLD)
		k.box(base+Vector3.UP*5.94,Vector3(.95,.24,.98),INK)
		for i in 7:
			var t=i/6.
			k.box(p+Vector3(s*(3.6+t*1.51),6.22+t*t*.31,0),Vector3(.34,.29,.91),INK,Vector3(0,0,s*t*.35))
		var lamp=p+Vector3(s*2.5,3.91,0)
		k.orb(lamp,Vector3(.5,.81,.5),"fc6635",true)
		for d in [-1,1]: k.box(lamp+Vector3.UP*d*.36,Vector3(.34,.1,.34),INK)
	for y in [4.55,5.97]:
		k.put("timber",p+Vector3.UP*y,Vector3(9.3,.32,.45),RED)
	k.box(p+Vector3.UP*6.22,Vector3(7.65,.34,.92),INK)
	k.box(p+Vector3.UP*5.23,Vector3(1.12,1.3,.54),GOLD)
	k.box(p+Vector3.UP*5.23,Vector3(.99,1.18,.62),INK)
	for side in [-1,1]:
		emblem(p+Vector3(0,5.19,.34*side),.37)
		for y in [4.75,5.7]: k.box(p+Vector3(0,y,.33*side),Vector3(.76,.018,.02),GOLD)

func tile(p,w,d,h,x,z,side):
	var curl=pow(abs(x),5.)*(1.-z)*.42
	return p+Vector3(x*w*.5*(1.-.24*z),h*(.38*z+.62*z*z)+curl,side*d*.5*(1.-z))

func roof(p,w,d,h,castle_roof=false):
	var cols=roundi(w*3.7)
	for side in [-1,1]:
		for i in cols+1:
			var x=2.*i/cols-1.
			var prev
			for j in 6:
				var z=j*.2
				var q=tile(p,w,d,h,x,z,side)
				var slope=Vector3(-sign(x)*pow(abs(x),4.)*.48*(1.-z),1.,side*z*h*.46)
				tiles.point(q,slope.normalized(),Color("25314a"),Vector2(x,z))
				if j>0 and i>0:
					var b=tiles.v.size()-1
					if side==1: tiles.quad(b-7,b-6,b,b-1)
					else: tiles.quad(b-7,b-1,b,b-6)
				if j>0:
					var delta=q-prev
					k.put("rib",(q+prev)*.5,Vector3(.097,delta.length()+.024,.097),"475772",Basis(Quaternion(Vector3.UP,delta.normalized())))
				prev=q
			var e=tile(p,w,d,h,x,0.,side)
			k.orb(e,Vector3(.126,.124,.123),GOLD if i%7==0 else "435066")
			if i<cols:
				var end=tile(p,w,d,h,x+2./cols,0.,side)
				k.beam(e-Vector3.UP*.116,end-Vector3.UP*.116,.21,INK)
				k.beam(e-Vector3.UP*.2,end-Vector3.UP*.2,.042,GOLD)
			if i%2==0 and abs(x)<.84:
				k.put("timber",e+Vector3(0,-.21,-side*.42),Vector3(.14,.18,.91),RED,Vector3(.12*side,0,0))
				k.box(e+Vector3(0,-.35,-side*.41),Vector3(.231,.09,.21),INK)
	k.box(p+Vector3.UP*h,Vector3(w*.78,.118,.28),INK)
	for end in [-1,1]:
		for i in 4:
			k.box(p+Vector3(end*(w*.376+.063*i),h+.052*i,0),Vector3(.145,.154,.27),GOLD if castle_roof else INK,Vector3(0,0,end*.23*i))
		for side in [-1,1]:
			var corner=tile(p,w,d,h,end,0.,side)
			k.beam(corner,corner+Vector3(end*.19,.22,side*.11),.091,GOLD)
			k.beam(corner,corner+Vector3(0,-.44,0),.026,GOLD)
			k.orb(corner-Vector3.UP*.457,Vector3(.105,.15,.105),RED)

func house(p):
	k.put("timber",p+Vector3.UP*1.65,Vector3(6.96,3.3,7.04),"583942")
	for side in [-1,1]:
		for i in range(-3,4):
			var lit=["b85531","f29b52","ffd18a","4b3041","613634","df7838"][rng.randi_range(0,5)]
			for q in [Vector3(i,1.95,side*3.54),Vector3(side*3.51,1.95,i)]:
				var a=Vector3(0,PI/2 if abs(q.x)>3.4 else 0,0)
				k.box(p+q,Vector3(.82,1.63,.06),lit,a,true)
				for h in [-.64,-.49,0,.49,.64]: k.box(p+q+Vector3.UP*h,Vector3(.88,.047,.12),INK,a)
				for r in [-.28,0,.28]:
					k.box(p+q+Basis.from_euler(a)*Vector3(r,0,0),Vector3(.033,1.65,.11),INK,a)
				k.box(p+q+Basis.from_euler(a)*Vector3(.46,0,0),Vector3(.13,3.15,.16),INK,a)
	for h in [.26,.98,2.94,3.19]:
		k.box(p+Vector3.UP*h,Vector3(7.27,.18,7.32),INK)
	roof(p+Vector3.UP*3.4,8.14,8.32,1.02)

func castle(p,tiers,scale_f):
	k.box(p+Vector3.UP*1.8,Vector3(16,3.6,15)*scale_f,"343650")
	if tiers==5:
		for y in 8:
			for x in range(-7,8):
				k.put("slab",p+Vector3(x*1.09+.5*(y%2),y*.44+.23,7.71-.025*y),Vector3(1.085,.432,.38),"36384b")
		for side in [-1,1]:
			k.put("timber",p+Vector3(side*1.46,1.85,8.05),Vector3(.34,3.7,.41),RED)
			k.box(p+Vector3(side*.686,1.55,7.99),Vector3(1.36,3.1,.19),INK)
			for h in [.42,1.51,2.71]:
				k.box(p+Vector3(side*.677,h,8.117),Vector3(1.36,.071,.065),GOLD)
			for j in 6:
				k.put("timber",p+Vector3(side*(.122+.215*j),1.52,8.09),Vector3(.19,3.04,.048),"6e2631")
			for x in [2.6,5.9]:
				var pose=p+Vector3(side*x,1.83,7.984)
				k.box(pose,Vector3(1.25,3.14,.071),"9e2133")
				emblem(pose+Vector3.BACK*.07,.439)
				for j in [-1,1]:
					k.box(pose+Vector3(j*.538,0,.05),Vector3(.035,3.14,.03),GOLD)
		roof(p+Vector3(0,3.09,8.23),4.83,2.56,.91,true)
	for i in tiers:
		var base=p+Vector3.UP*(3.25+i*4.4)*scale_f
		var width=(14.-1.52*i)*scale_f
		k.box(base+Vector3.UP*1.4*scale_f,Vector3(width,3*scale_f,width*.82),"d6ac89")
		for s in [-1,1]:
			for x in range(-int(width*.46),int(width*.46)+1):
				k.box(base+Vector3(x,1.72*scale_f,s*width*.417),Vector3(.63,1.2*scale_f,.13),LIGHT,Vector3.ZERO,true)
				k.box(base+Vector3(s*width*.51,1.72*scale_f,x*.75),Vector3(.13,1.2*scale_f,.53),LIGHT,Vector3.ZERO,true)
				k.box(base+Vector3(x+.38,1.44*scale_f,s*width*.424),Vector3(.25,2.83*scale_f,.29),"76212a")
		for h in [.1,.92,2.58]:
			k.box(base+Vector3.UP*h*scale_f,Vector3(width*1.09,.21,width*.91),RED)
		for s in [-1,1]:
			for j in range(-int(width*.8),int(width*.8)+1):
				var rail=base+Vector3(j*.62,.38*scale_f,s*width*.462)
				k.put("timber",rail,Vector3(.072,.61*scale_f,.082),"852732")
				k.orb(rail+Vector3.UP*.329*scale_f,Vector3.ONE*.095,GOLD)
			for y in [.29,.65,1.77,2.19]:
				k.box(base+Vector3(0,y*scale_f,s*width*(.462 if y<1 else .432)),Vector3(width*1.05,.069,.126),INK)
		roof(base+Vector3.UP*2.79*scale_f,width+4,width+2,1.72*scale_f,true)
	var tip=p+Vector3.UP*(3.25+4.4*tiers)*scale_f
	k.beam(tip,tip+Vector3.UP*3,.14,GOLD)
	for i in 7: k.orb(tip+Vector3.UP*(.32*i),Vector3(1.-.1*i,.14,1.-.1*i),GOLD)

func crate(p):
	k.put("timber",p,Vector3(2.5,1.56,1.48),"714536")
	for side in [-1,1]:
		k.box(p+Vector3(side*1.04,0,0),Vector3(.16,1.61,1.53),INK)
		k.box(p+Vector3(0,side*.59,0),Vector3(2.54,.12,1.53),GOLD)
	for z in [-1,1]:
		for x in [-1,1]:
			for y in [-1,1]: k.orb(p+Vector3(x*1.04,y*.59,z*.776),Vector3(.09,.09,.048),INK)
			k.put("timber",p+Vector3(x*.506,0,z*.773),Vector3(.108,1.379,.074),"976044",Vector3(0,0,x*.733))
	for i in range(-2,3): k.box(p+Vector3(0,i*.21,0),Vector3(2.52,.022,1.49),"372b39")

func weather():
	rain=GPUParticles3D.new()
	rain.amount=1900
	rain.lifetime=1.22
	rain.preprocess=1.22
	rain.visibility_aabb=AABB(Vector3(-35,-22,-35),Vector3(70,50,70))
	var process=ParticleProcessMaterial.new()
	process.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents=Vector3(19,2,19)
	process.direction=Vector3(.12,-1,.07)
	process.spread=2.4
	process.initial_velocity_min=14.
	process.initial_velocity_max=18.
	process.gravity=Vector3(0,-4,0)
	rain.process_material=process
	var drop=BoxMesh.new()
	drop.size=Vector3(.009,.29,.009)
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color(.73,.89,1.,.29)
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	drop.material=mat
	rain.draw_pass_1=drop
	rain.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(rain)

func markers():
	target=Node3D.new()
	add_child(target)
	var a=Kit.new(target)
	a.put("pole",Vector3.ZERO,Vector3(.43,1.03,.43),"ffdd90",Vector3.ZERO,true)
	for i in 8:
		var angle=i*PI/4
		var offset=Vector3(sin(angle),0,cos(angle))*.213
		a.box(offset,Vector3(.013,.69,.017),"b47732",Vector3(0,angle,0))
	a.put("pole",Vector3.ZERO,Vector3(.447,.18,.447),INK)
	a.put("pole",Vector3.ZERO,Vector3(.452,.057,.452),GOLD,Vector3.ZERO,true)
	for h in [-.55,-.39,.39,.55]: a.put("pole",Vector3.UP*h,Vector3(.51,.1,.51),RED)
	for i in 10:
		var d=Vector3(sin(i*2.4),0,cos(i*2.4))
		a.orb(d*.64+Vector3.UP*(i*.19-1.),Vector3.ONE*.045,LIGHT,true)
	a.finish()
	home=Node3D.new()
	home.position=Vector3(0,.12,23)
	add_child(home)
	a=Kit.new(home)
	lotus(a)
	a.finish()
	light(home.position+Vector3.UP*.74,"ff8131",2.,3.)
	var lamp=OmniLight3D.new()
	lamp.light_color=Color("ffb738")
	lamp.light_energy=3.
	lamp.omni_range=4.
	target.add_child(lamp)

func set_sky(chapter):
	env.fog_light_color=[Color("49678c"),Color("693f75"),Color("357079")][chapter]
	env.fog_density=[.009,.014,.021][chapter]
	sun.light_color=[Color("b6d6ff"),Color("efabb4"),Color("94d6de")][chapter]
	rain.emitting=chapter!=1

func signal_fires():
	for p in preload("res://core/run.gd").ROOFS:
		var fire=Node3D.new()
		fire.position=p
		add_child(fire)
		var kit=Kit.new(fire)
		for i in 3:
			kit.put("cone",Vector3(.14*(i-1),.5,0),Vector3(.43,.83+.44*(i%2),.43),"ff7638" if i!=1 else "ffda70",Vector3(0,0,(1-i)*.3),true)
		kit.put("pole",Vector3.UP*.15,Vector3(.86,.2,.86),INK)
		for j in 12:
			var d=Vector3(sin(j*PI/6),0,cos(j*PI/6))
			kit.beam(d*.26+Vector3.UP*.11,d*.411+Vector3.UP*.456,.037,GOLD)
			kit.orb(d*.397+Vector3.UP*.46,Vector3.ONE*.067,GOLD)
			kit.orb(d*.23+Vector3.UP*(1.+sin(j*13.3)*.45),Vector3(.027,.061,.027),LIGHT,true)
		kit.finish()
		var lamp=OmniLight3D.new()
		lamp.light_color=Color("ff7538")
		lamp.position.y=1.
		lamp.light_energy=4
		lamp.omni_range=5.
		fire.add_child(lamp)
		fire.visible=false
		beacons.append(fire)

func shrine_cord(p):
	var last=p+Vector3(-3.15,4.48,.25)
	for i in range(1,65):
		var u=i/32.-1.
		var knot=p+Vector3(3.15*u,3.94+.54*u*u,.25)
		k.beam(last,knot,.069,"c89255" if i%2==0 else "f4c87e")
		if i%6==2:
			for j in 3:
				k.box(knot+Vector3(.055*(j%2),-.069-j*.105,0),Vector3(.11,.16,.024),"ffedd3",Vector3(0,0,-.44 if j%2 else .44))
		last=knot
	for side in [-1,1]:
		for i in 21:
			var t=i/20.
			var beam=p+Vector3(side*t*5.23,6.38+pow(t,5.)*.43,0)
			k.put("timber",beam,Vector3(.28,.23,1.03),INK,Vector3(0,0,side*.39*pow(t,4.)))
			k.box(beam-Vector3.UP*.1,Vector3(.28,.046,1.048),GOLD,Vector3(0,0,side*.39*pow(t,4.)))
			if i%2==0:
				k.put("pole",beam+Vector3.UP*.14,Vector3(.11,1.13,.11),"36455a",Vector3(PI/2,0,0))
		for i in 3:
			k.box(p+Vector3(3.15*side,5.51+i*.14,0),Vector3(.74+i*.27,.132,.72),RED)
			k.box(p+Vector3(3.15*side,5.49+i*.14,0),Vector3(.746+i*.27,.036,.746),GOLD)
		for s in [-1,1]:
			k.box(p+Vector3(3.15*side,4.55,s*.268),Vector3(.225,.225,.042),GOLD,Vector3(0,0,PI/4))
			k.orb(p+Vector3(3.15*side,4.55,s*.297),Vector3(.135,.135,.063),INK)
		var lamp=p+Vector3(side*2.5,3.91,0)
		halo(lamp,2.31)
		for i in range(-4,5):
			var r=.509*sqrt(1.-i*i*.031)
			k.put("pole",lamp+Vector3.UP*i*.067,Vector3(r,.018,r),"9a3219")
		k.beam(lamp-Vector3.UP*.4,lamp-Vector3.UP*.69,.037,GOLD)
		k.put("trunk",lamp-Vector3.UP*.77,Vector3(.109,.28,.109),RED)

func lotus(aura):
	var petals=Loom.new()
	for layer in 2:
		for i in 10:
			var angle=(i+layer*.5)*TAU/10.
			var d=Vector3(sin(angle),0,cos(angle))
			var right=d.cross(Vector3.UP)
			for j in 13:
				var t=j/12.
				var width=pow(maxf(0.,sin(PI*t)),.79)*(.224-layer*.061)
				var center=d*(.12+t*(1.13-layer*.35))+Vector3.UP*(pow(t,3.)*(.097+layer*.068)-.049)
				for l in 5:
					var v=l/2.-1.
					var color=Color("942336").lerp(Color("ff7045"),t*.8+.12*layer)
					if abs(v)==1. or j==12: color=Color("ffd67e")
					elif l==2: color=Color("ffac55")
					petals.point(center+right*width*v+Vector3.UP*(width*.35*v*v),Vector3.UP,color,Vector2(t,v))
					if j>0 and l>0:
						var b=petals.v.size()-1
						petals.quad(b-6,b-5,b,b-1)
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	var icon=MeshInstance3D.new()
	icon.mesh=petals.bake(mat)
	icon.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	home.add_child(icon)
	for i in 80:
		var x=i*TAU/80
		var d=Vector3(sin(x),0,cos(x))
		var e=Vector3(sin(x+.079),0,cos(x+.079))
		aura.beam(d*1.29-Vector3.UP*.09,e*1.29-Vector3.UP*.09,.013,"ffb952",true)
		if i%4==0: aura.orb(d*1.337-Vector3.UP*.09,Vector3.ONE*.033,"ffe9ac",true)


func emblem(pos,r):
	for i in range(-3,4):
		var a=i*.42
		k.put("orb",pos+Vector3(sin(a),cos(a)-.54,0)*r*.47,Vector3(.247,.94,.072)*r,"ffce69",Vector3(0,0,-a),true)
	for i in 24:
		var a=i*TAU/24.
		var b=(i+1)*TAU/24.
		k.beam(pos+Vector3(sin(a),cos(a),0)*r,pos+Vector3(sin(b),cos(b),0)*r,r*.054,GOLD)

func ridgelines():
	var terrain=Loom.new()
	var noise=FastNoiseLite.new()
	noise.frequency=.058
	noise.fractal_octaves=6
	for ring in 3:
		var radius=53.+ring*19.
		for i in 401:
			var a=TAU*i/400.
			var d=Vector3(sin(a),0,cos(a))
			var rock=noise.get_noise_2d(d.x*radius,d.z*radius)
			var height=9.+ring*4.8+rock*15.
			for j in 7:
				var u=j/6.
				var r=radius+(u-1.)*16.+noise.get_noise_2d(float(i),j*11.)*5.
				var tint=Color("132941").lerp(Color("71829a"),clampf(.36*rock+ring*.093+.125*u,.0,.6))
				terrain.point(d*r+Vector3.UP*(u*(height+5.)-5.),(-d+Vector3.UP*.41).normalized(),tint,Vector2(a,u))
				if j and i:
					var b=terrain.v.size()-1
					terrain.quad(b-8,b-7,b,b-1)
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	var mountain=MeshInstance3D.new()
	mountain.mesh=terrain.bake(mat)
	mountain.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mountain)
