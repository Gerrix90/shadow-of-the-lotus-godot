extends Node3D
const Kit=preload("res://art/kit.gd")
const INK="12172e"
const GOLD_THREAD="eea854"
const STEEL="31425c"
const BRASS="f2b962"
const SCARLET="e62842"
var joints=[]
var hips
var chest
var head
var hand
var cloak
var guard
var shade
var t=0.
var bend=0.

func joint(base,p):
	var n=Node3D.new()
	base.add_child(n)
	n.position=p
	return n

const Loom=preload("res://art/loom.gd")
var silk=[]
func make(is_guard=false):
	guard=is_guard
	cloak="6a2534" if guard else "203352"
	var trim="c58d54" if guard else "718aae"
	var prefix="watch/" if guard else "night/"
	hips=joint(self,Vector3.UP*.89)
	chest=joint(hips,Vector3.UP*.09)
	head=joint(chest,Vector3.UP*.59)
	var suit=Loom.new()
	suit.lathe([[-.126,.08,.09],[-.09,.242,.173,0,.006],[.02,.212,.157],[.13,.211,.142],[.28,.257,.17,0,.008],[.4,.279,.161,0,.009],[.46,.233,.135],[.515,.108,.112],[.55,.09,.08]],cloak,40)
	# Lamellar cuirass with overlapping lacquered panels.
	for i in 5:
		var y=.11+i*.06
		var r=.235+i*.013
		var z=.166+i*.007
		suit.lathe([[y-.02,r,z],[y-.014,r+.013,z+.009],[y+.024,r+.009,z+.002],[y+.062,r-.002,z-.006]],STEEL if i%2 else "293854",32)
		suit.lathe([[y-.021,r,z],[y-.014,r+.014,z+.01],[y-.007,r+.012,z+.008]],trim if i==0 else INK,32)
	for i in 4:
		var y=.003+i*.025
		suit.lathe([[y-.02,.225,.16],[y,.246,.181],[y+.029,.23,.164]],"95203a" if i!=2 else "e33838",32,Vector3.ZERO,.054*(1-i))
	suit.wear(chest,prefix+"coat")
	var k=Kit.new(chest)
	for s in [-1,1]:
		for i in 5:
			var x=s*(.118+i*.013)
			for j in [-1,1]:
				var p=Vector3(x,.116+i*.06,.156+.004*i)
				k.beam(p+Vector3(-.016*j,0,0),p+Vector3(.016*j,.046,0),.012,"ad6740")
			k.orb(Vector3(s*.078,.121+i*.06,.17+i*.007),Vector3.ONE*.016,BRASS)
		for i in 7:
			var h=.121+.047*i
			var start=Vector3((.051+.023*i)*s,h,-.185)
			var end=start+Vector3(.023*s,.047,.004)
			k.beam(start,end,.041,"472c2c")
			k.beam(start-Vector3.BACK*.019,end-Vector3.BACK*.019,.009,GOLD_THREAD)
			k.orb(start+Vector3(.036*s,0,-.008),Vector3.ONE*.013,BRASS)
		k.orb(Vector3(.066*s,.123,-.195),Vector3(.06,.056,.032),BRASS)
		k.orb(Vector3(s*.226,.016,.09),Vector3(.136,.18,.16),"583532")
		k.box(Vector3(.22*s,.06,.144),Vector3(.09,.03,.06),BRASS)
	for i in 7:
		var a=(i-3)*.49
		k.put("orb",Vector3(.052*sin(a),.268+.047*cos(a),.207),Vector3(.026,.1,.013),BRASS,Vector3(0,0,-a))
	k.finish()
	suit=Loom.new()
	suit.lathe([[-.085,.115,.117],[-.041,.147,.138],[.032,.164,.159],[.14,.168,.18],[.202,.134,.15],[.247,.075,.096],[.253,.002,.002]],INK,36)
	suit.lathe([[-.025,.171,.151],[.052,.181,.18,.017,.007],[.122,.188,.2,.019,.008],[.175,.184,.19,.023,.009],[.224,.156,.173,.025,.005],[.265,.114,.116,.04],[.283,.049,.048,.042],[.289,.001,.001,.04]],cloak,40)
	suit.lathe([[.103,.185,.21],[.116,.196,.214],[.145,.187,.21],[.166,.183,.2]],INK,32,Vector3.ZERO,-.058)
	suit.lathe([[-.092,.128,.12,-.042],[-.047,.156,.156,-.056],[.016,.159,.169,-.054],[.054,.151,.144,-.067]],"161c32",24)
	k=Kit.new(head)
	k.orb(Vector3(0,.076,-.148),Vector3(.29,.079,.103),"ae6952")
	for s in [-1,1]:
		var eye=Vector3(.063*s,.074,-.195)
		var tilt=Vector3(0,s*-.19,s*.115)
		k.put("orb",eye,Vector3(.087,.022,.013),"321a24",tilt)
		k.put("orb",eye+Vector3(0,-.001,-.004),Vector3(.06,.014,.012),"ffdfad",tilt)
		k.orb(eye+Vector3(-s*.007,0,-.011),Vector3(.018,.017,.007),"422622")
		k.orb(eye+Vector3(-s*.008,.003,-.015),Vector3.ONE*.005,"fff5c7",true)
		k.put("orb",eye+Vector3(0,.014,-.004),Vector3(.093,.014,.012),INK,Vector3(0,-s*.21,s*.214))
		k.beam(Vector3(.121*s,.058,-.167),Vector3(.149*s,.148,-.132),.011,"724143")
	for i in range(-4,5):
		var x=i*.035
		k.orb(Vector3(x,.124,-.216*sqrt(1.-x*x/.04)),Vector3(.012,.012,.014),GOLD_THREAD)
	k.box(Vector3(0,.128,-.218),Vector3(.038,.038,.014),BRASS,Vector3(0,0,PI/4))
	k.box(Vector3(0,.128,-.227),Vector3(.025,.025,.006),INK,Vector3(0,0,PI/4))
	if guard:
		suit.lathe([[.135,.43,.43],[.144,.435,.435],[.204,.279,.279],[.362,.07,.07],[.37,.002,.002]],"a36132",48)
		suit.lathe([[.126,.434,.434],[.139,.441,.441],[.15,.43,.43]],INK,48)
		for i in 32:
			var d=Vector3(sin(i*PI/16),0,cos(i*PI/16))
			k.beam(d*.426+Vector3.UP*.15,d*.07+Vector3.UP*.365,.009,BRASS)
		k.orb(Vector3.UP*.374,Vector3(.136,.066,.136),BRASS)
	else:
		for i in 4:
			var y=-.15+i*.035
			var r=.253-i*.012
			suit.lathe([[y-.045,r-.047,r-.046],[y-.012,r,r-.004,0,.008],[y+.016,r-.003,r-.007,0,.006],[y+.058,r-.047,r-.05]],["77152d","c01734","f62b40","a70f32"][i],40,Vector3.ZERO,.116*sin(i*3.7))
		k.orb(Vector3(.067,-.069,.197),Vector3(.169,.138,.131),SCARLET)
	suit.wear(head,prefix+"hood")
	k.finish()
	suit=Loom.new()
	suit.lathe([[-.294,.321,.243,.031,.017],[-.269,.316,.239,.03,.015],[-.107,.257,.189,.015,.01],[.025,.228,.168]],cloak,48)
	suit.lathe([[-.279,.323,.244,.03,.017],[-.263,.321,.243,.03,.016]],trim,48)
	suit.wear(hips,prefix+"skirt")
	for s in [-1,1]:
		var thigh=joint(hips,Vector3(s*.123,-.04,0))
		var shin=joint(thigh,Vector3(0,-.405,0))
		var arm=joint(chest,Vector3(s*.278,.425,0))
		var fore=joint(arm,Vector3(0,-.307,0))
		joints.append([thigh,shin,arm,fore])
		suit=Loom.new()
		suit.lathe([[-.47,.061,.068],[-.414,.092,.109],[-.362,.1,.122,0,.006],[-.345,.121,.128,0,.01],[-.302,.11,.125],[-.275,.128,.152,0,.009],[-.146,.139,.16,0,.012],[.04,.11,.123]],"1c273e")
		suit.wear(thigh,"breeches")
		suit=Loom.new()
		suit.lathe([[-.424,.085,.095],[-.31,.065,.078],[-.152,.096,.099],[-.054,.088,.094],[.022,.085,.095]],INK)
		for i in 6:
			var y=-.318+i*.042
			var r=.075+.022*sin(i*.52)
			suit.lathe([[y,r,r+.009],[y+.007,r+.006,r+.014],[y+.04,r+.004,r+.009]],trim if i==0 else STEEL,16,Vector3.ZERO,s*cos(i*2.)*.21)
		suit.lathe([[-.452,.089,.15,-.061],[-.427,.096,.162,-.067],[-.399,.09,.159,-.064],[-.363,.084,.123,-.035],[-.321,.069,.077]],"211e2c")
		suit.lathe([[-.455,.09,.154,-.061],[-.44,.095,.164,-.064],[-.431,.094,.162,-.065]],"654332")
		suit.wear(shin,prefix+"boot"+str(s))
		suit=Loom.new()
		suit.lathe([[-.361,.064,.07],[-.299,.091,.092],[-.216,.109,.111,0,.008],[-.079,.115,.118],[.017,.109,.117],[.073,.055,.068],[.087,.001,.001]],cloak)
		for i in 4:
			var y=-.19+i*.063
			var r=.119+.009*i
			suit.lathe([[y-.014,r,r+.015],[y-.008,r+.009,r+.021],[y+.042,r-.002,r+.01],[y+.077,r-.041,r-.023]],STEEL,20)
			suit.lathe([[y-.016,r,r+.015],[y-.01,r+.01,r+.022],[y+.003,r+.008,r+.022]],BRASS if i==3 or guard else INK,20)
		suit.wear(arm,prefix+"sleeve")
		k=Kit.new(arm)
		for i in 4:
			var h=-.178+i*.063
			for j in [-1,1]:
				for angle in [.32,1.04]:
					var d=Vector3(s*sin(angle),0,j*cos(angle))
					var r=.148+i*.009-.019*angle
					k.orb(Vector3.UP*h+d*r,Vector3.ONE*.021,BRASS)
					k.beam(Vector3.UP*h+d*r,Vector3.UP*(h+.035)+d*(r-.006),.009,"b93b32")
		k.finish()
		suit=Loom.new()
		suit.lathe([[-.31,.06,.072],[-.191,.071,.084],[-.116,.082,.094],[.017,.069,.076]],INK)
		for i in 5:
			var y=-.254+i*.041
			var r=.07+i*.005
			suit.lathe([[y,r,r+.009],[y+.008,r+.006,r+.013],[y+.046,r,r+.008]],BRASS if i==0 else STEEL,16,Vector3.ZERO,s*.13)
		suit.wear(fore,prefix+"cuff"+str(s))
		k=Kit.new(fore)
		k.orb(Vector3(0,-.303,-.01),Vector3(.116,.126,.141),INK)
		for i in 4:
			k.orb(Vector3(0,-.351,i*.031-.061),Vector3(.105,.088,.036),INK)
		k.orb(Vector3(-s*.052,-.31,-.052),Vector3(.059,.094,.066),cloak)
		k.finish()
		if s==1: hand=joint(fore,Vector3(0,-.331,-.04))
	if not guard:
		for j in 2:
			var streamer=MeshInstance3D.new()
			streamer.mesh=ImmediateMesh.new()
			streamer.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
			head.add_child(streamer)
			silk.append(streamer)
	shade=MeshInstance3D.new()
	shade.mesh=CylinderMesh.new()
	shade.mesh.height=.012
	shade.mesh.top_radius=.39
	shade.mesh.bottom_radius=.39
	var mat=StandardMaterial3D.new()
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color=Color(.01,.01,.04,.53)
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	shade.mesh.material=mat
	shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shade)
	return self

func animate(dt,phase,pace,low,roll,air,reach,floor_y):
	t+=dt
	bend=lerpf(bend,1. if low else 0.,minf(dt*12,1.))
	var cycle=sin(phase)*pace
	var stride=.64*pace
	var spin=(1.-roll/.48)*TAU if roll>0 else 0.
	hips.position.y=.915-.24*bend+.038*abs(cycle)+.008*cos(3.*t)
	hips.rotation.x=-spin
	if roll>0: hips.position.y=.61
	chest.rotation=Vector3(-.1-.21*pace-.42*bend-.64*float(roll>0),cycle*.155,-cycle*.057)
	head.rotation=Vector3(.055+.18*pace+.29*bend,-cycle*.13,0)
	shade.position.y=floor_y-position.y+.022
	shade.scale.x=1.2
	shade.visible=position.y-floor_y<3.
	for i in 2:
		var s=2*i-1
		var j=joints[i]
		var knee=.24+bend*1.16+.57*maxf(0.,cos(phase)*s)*pace
		if air: knee=1.22+.45*s
		if roll>0: knee=2.12
		j[0].rotation=Vector3(.52*knee+s*stride*sin(phase)+(.52 if air or roll>0 else 0.),0,s*.09)
		j[1].rotation.x=-knee
		j[2].rotation=Vector3(-.34-s*cycle*.69+.34*bend,0,s*(.21+.14*pace))
		j[3].rotation.x=.59+.45*pace+.12*sin(t*2)
		if reach and (i==1 or not air):
			j[2].rotation.x=2.29
			j[3].rotation.x=.32
	for j in silk.size():
		var strip=silk[j].mesh
		strip.clear_surfaces()
		var side=1.-2.*j
		for m in 4:
			strip.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP,Loom.cloth())
			for i in 22:
				var u=i/21.
				var ripple=t*4.2-u*6.2+j
				var center=Vector3(.067+side*u*(.51+.19*sin(ripple*.73))+sin(ripple)*.134*u,-.064+u*(-.81+.65*pace+.18*sin(ripple)),.208+u*(.82+.36*pace-.22*j))
				var across=Vector3(.8,.34*cos(ripple),-.31*side).normalized()
				for l in [m,m+1]:
					var offset=l*.5-1.
					var p=center+across*offset*(.115-j*.024)*(1.-u*.2)
					p.y+=.025*cos(offset*PI+ripple)
					if i==21: p.z-=.125*(1.-abs(offset))
					strip.surface_set_normal(Vector3(.15*sin(ripple),.77,.62).normalized())
					strip.surface_set_uv(Vector2(offset*.12,u))
					strip.surface_set_color(Color("fe3a45" if l==4 or l==0 else ("ec1635" if j==0 else "bd1131")))
					strip.surface_add_vertex(p)
			strip.surface_end()
