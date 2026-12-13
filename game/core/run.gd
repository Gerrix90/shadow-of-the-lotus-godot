extends RefCounted

const Valley=preload("res://core/valley.gd")
var world=Valley.new()
var p=Valley.HOME
var checkpoint=p
var targets=[Valley.SCROLL,Valley.HOME]
var index=0
var done=false
var elapsed=0.0
var caught=0
var peak=0.0
var alert=0.0
var noise=0.0
var yaw=0.0
var vy=0.0
var low=false
var roll=0.0
var cooldown=0.0
var launch={}
var step=0.0
var speed=0.0
var guards=[]
var alarm=0.0
var events=[]
var distance=0.0
var hooks=0
var inquiries=0
var search=false
const NAMES=["I    /    THE MOON SCROLL","II    /    SIGNAL FIRES","III    /    THE LAST FERRY"]
const BRIEFS=["Steal the scroll and slip back across the river.","Light three rooftop beacons before you retreat.","Escape the castle without your rope."]
const GOALS=[["Recover the scroll","Return to the lotus"],["West beacon","East beacon","North beacon","Return to the lotus"],["Climb the east roof","Reach the ferry","Return to the lotus"]]
const HINTS=["Cross the river   /   Reach the pagoda","Use F to reach each rooftop beacon","No rope   /   Use Space to climb the east roof"]
const ROOFS=[Vector3(-8.5,4.5,5),Vector3(8.5,4.5,5),Vector3(8.5,4.5,-15)]
var difficulty=1
var mission=0

func _init(chapter=0,level=1):
	mission=chapter
	difficulty=level
	if chapter==1:
		targets=[ROOFS[0],ROOFS[1],ROOFS[2],Valley.HOME]
	elif chapter==2:
		p=Valley.SCROLL
		checkpoint=p
		yaw=PI
		targets=[ROOFS[2],Vector3(16,0,22),Valley.HOME]
	for line in [Vector4(-4,8,4,8),Vector4(4,0,-4,0),Vector4(-4,-8,4,-8),Vector4(4,-17,-4,-17),Vector4(-16,8,-16,-17),Vector4(16,-17,16,8)]:
		add_patrol(line)
	if chapter==1: add_patrol(Vector4(-16,-21,16,-21))
	if chapter==2: add_patrol(Vector4(13,9,13,-6))
	reset_guards()

func add_patrol(line):
	var a=Vector3(line.x,0,line.y)
	var b=Vector3(line.z,0,line.w)
	guards.append({"a":a,"b":b,"spawn":a.lerp(b,.07+.12*guards.size()),"rate":1.32+.13*(guards.size()%3)})

func reset_guards():
	alert=0.
	search=false
	for g in guards:
		g.merge({"pos":g.spawn,"angle":angle(g.b-g.a),"dest":g.b,"mode":"walk","time":0.0,"seen":0.,"phase":0.,"trail":[],"moving":false},true)

func rank():
	if caught==0: return "S" if peak<.4 else "A"
	return "B" if caught<3 else "C"

func angle(v):
	return atan2(-v.x,-v.z)

func facing(a):
	return Vector3(-sin(a),0,-cos(a))

func target():
	return targets[mini(index,targets.size()-1)]

func travel(dt,i):
	var dir=i.move
	var ground=abs(p.y-world.floor_at(p))<.08 and vy<=0
	cooldown=maxf(0.,cooldown-dt)
	noise=maxf(0.,noise-dt*13)
	if i.low: low=not low
	if ground and launch.is_empty() and roll<=0:
		if i.hook and mission==2:
			events.append("no_rope")
		elif i.hook:
			var roof=world.roof(p,i.forward)
			if roof!=null:
				launch={"a":p,"b":roof,"t":0.,"rope":true}
				hooks+=1
				events.append("hook")
			else: events.append("miss")
		elif i.jump:
			var front=dir if dir.length()>.01 else i.forward
			var q=p+front*1.6
			var b=world.block(q)
			if b!=null and b.size.x>1 and b.size.y>p.y+.3:
				q.y=b.size.y
				launch={"a":p,"b":q,"t":0.,"rope":false}
				events.append("climb")
			else:
				vy=7.7
				events.append("jump")
		elif i.roll and cooldown==0:
			roll=.48
			cooldown=.96
			yaw=angle(dir if dir.length()>.01 else i.forward)
			events.append("roll")
	if not launch.is_empty():
		var c=launch
		c.t=minf(1.,c.t+dt/(1.06 if c.rope else .84))
		p=world.arc(c.a,c.b,c.t,c.rope)
		yaw=angle(c.b-c.a)
		vy=0.
		if c.t>=1.: launch={}
		return
	var pace=2.95 if low else (8.2 if i.sprint else 5.05)
	if roll>0:
		roll=maxf(0,roll-dt)
		dir=facing(yaw)
		pace=7.6
	elif dir.length()>.01:
		yaw=lerp_angle(yaw,angle(dir),minf(1,dt*18))
	var delta=dir*pace*dt
	for axis in [Vector3.RIGHT,Vector3.BACK]:
		var q=p+delta*axis
		if world.can_stand(q): p=q
	var y=world.floor_at(p)
	vy-=dt*20
	p.y+=vy*dt
	if p.y<=y or (ground and vy<0 and y>p.y-.1):
		if vy< -7.9:
			events.append("land")
			if not low: noise=6.3
		p.y=y
		vy=0.
	if ground and i.sprint and not low and dir.length()>.1 and roll<=0: noise=maxf(noise,5.8)

func patrol(g,dt):
	var old=g.pos
	if g.mode=="walk":
		var dir=g.dest-g.pos
		g.angle=lerp_angle(g.angle,angle(dir),minf(1,dt*4))
		g.pos=g.pos.move_toward(g.dest,dt*g.rate*(.85+.15*difficulty))
		if g.pos.distance_to(g.dest)<.04:
			g.dest=g.a if g.dest==g.b else g.b
			g.mode="wait"
			g.time=1.35
	elif g.mode=="wait":
		g.time-=dt
		g.angle+=dt*PI/1.35
		if g.time<=0: g.mode="walk"
	elif g.mode=="search":
		g.time-=dt
		var dir=(g.last-g.pos)*Vector3(1,0,1)
		var scan=sin(g.time*3.)*1.3 if g.time<1.7 or dir.length()<.65 else 0.
		g.angle=lerp_angle(g.angle,angle(dir)+scan,minf(1.,dt*5))
		if scan==0 and facing(g.angle).dot(dir.normalized())>.82:
			var n=g.pos+dir.normalized()*dt*2.4
			if n.z<9.8 and world.can_stand(n):
				g.trail.append(g.pos)
				g.pos=n
		if g.time<=0: g.mode="return"
	elif g.trail.is_empty():
		g.mode="walk"
	else:
		g.pos=g.trail.pop_back()
		g.angle=lerp_angle(g.angle,angle(g.pos-old),minf(1.,dt*6))
	g.moving=old.distance_to(g.pos)>.0001
	g.phase+=old.distance_to(g.pos)*3.7

func sense(dt):
	alert=0.
	search=false
	var bright=false
	for l in world.lights:
		if l.distance_to(p)<3.5: bright=true
	var quiet=low or roll>0.
	var factor=[.72,1.,1.24][difficulty]
	for g in guards:
		patrol(g,dt)
		var offset=p-g.pos
		var d=offset.length()
		var dot=facing(g.angle).dot((offset*Vector3(1,0,1)).normalized())
		var looking=g.mode=="search"
		var radius=(5.0 if quiet else 9.)*factor+(1.75 if bright else 0.)+(1.6 if looking else 0.)
		var visible=d<radius and (dot>(.46 if looking else .64) or d<1.1) and world.clear(g.pos+Vector3.UP*1.55,p+Vector3.UP*(.86 if quiet else 1.4))
		var heard=noise>0 and d<noise*factor
		if heard or visible:
			if not looking:
				g.mode="search"
				events.append("listen")
				inquiries+=1
			g.last=p
			g.time=4.2
		if visible:
			g.seen+=dt*factor*(1.85-d/radius)*(.52 if quiet else 1.03)
		else:
			g.seen=maxf(0.,g.seen-dt*.43)
		alert=maxf(alert,minf(1.,g.seen))
		search=search or g.mode=="search"
	peak=maxf(peak,alert)
	if alert>=1.:
		caught+=1
		alarm=1.14
		events.append("caught")

func tick(dt,i):
	events.clear()
	if done: return
	elapsed+=dt
	if alarm>0:
		alarm=maxf(0,alarm-dt)
		if alarm==0:
			p=checkpoint
			roll=0.
			launch={}
			vy=0.
			noise=0.
			low=true
			reset_guards()
			events.append("reset")
		return
	var before=p
	travel(dt,i)
	var moved=(p-before)*Vector3(1,0,1)
	distance+=moved.length()
	speed=lerpf(speed,moved.length()/dt,minf(1.,dt*14))
	var old_step=floori(step/PI)
	step+=moved.length()*2.65
	if old_step!=floori(step/PI) and vy==0 and launch.is_empty(): events.append("step")
	sense(dt)
	if alarm==0 and p.distance_to(target())<=1.55 and launch.is_empty() and vy==0:
		checkpoint=target()
		index+=1
		done=index>=targets.size()
		events.append("win" if done else "collect")
