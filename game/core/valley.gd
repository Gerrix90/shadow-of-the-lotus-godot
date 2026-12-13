extends RefCounted

const HOME = Vector3(0,0,23)
const SCROLL = Vector3(0,0,-22)
const BRIDGES = [-16,0,16]
var buildings = []
var obstacles = []
var lights = []

func _init():
	for side in [-1,1]:
		for z in [5,-5,-15]:
			for x in [8.5,22.0]:
				var house = AABB(Vector3(side*x-3.6,0,z-3.65),Vector3(7.2,4.5,7.3))
				buildings.append(house)
				obstacles.append(house)
		for z in [21,10,1,-9,-19]:
			lights.append(Vector3(side*3.9,0,z))
		for z in [20,9,-20]:
			lights.append(Vector3(side*13.5,0,z))
		for z in [10,-19]:
			obstacles.append(AABB(Vector3(3.15*side-.22,0,z-.22),Vector3(.44,5.3,.44)))
	for c in [Vector3(-2,0,4),Vector3(2,0,-5),Vector3(-2,0,-13),Vector3(14,0,2),Vector3(-14,0,-8)]:
		obstacles.append(AABB(c-Vector3(1.25,0,.74),Vector3(2.5,1.56,1.48)))

func in_river(p):
	if p.z<=10 or p.z>=19: return false
	for x in BRIDGES:
		if abs(p.x-x)<(2.12 if x==0 else 1.55): return false
	return true

func deck(z):
	return sin((z-10)*PI/9)*.63 if z>10 and z<19 else 0.0

func block(p):
	for b in obstacles:
		if abs(p.x-b.get_center().x)<b.size.x*.5+.18 and abs(p.z-b.get_center().z)<b.size.z*.5+.18:
			return b
	return null

func floor_at(p):
	var b=block(p)
	return b.size.y if b!=null else deck(p.z)

func can_stand(p):
	return abs(p.x)<=25.6 and p.z>=-25 and p.z<=26 and not in_river(p) and floor_at(p)<=p.y+.075

func clear(a,b):
	for shape in obstacles:
		if shape.intersects_segment(a,b)!=null: return false
	return true

func roof(p,forward):
	var best=null
	var cost=1000
	for b in buildings:
		var top=b.get_center()+Vector3.UP*b.size.y*.5
		var delta=(top-p)*Vector3(1,0,1)
		var facing=delta.normalized().dot(forward)
		var d=delta.length()
		if d>21 or d<4.6 or facing<.45 or (p.y>4.25 and block(p)==b): continue
		var score=d+20*(1-facing)
		if score>=cost: continue
		var valid=true
		for j in range(1,24):
			var q=arc(p,top,j/24.0,true)
			if floor_at(q)>q.y+.09:
				valid=false
				break
		if valid:
			cost=score
			best=top
	return best

func arc(a,b,t,rope):
	var q=a.lerp(b,smoothstep(0.,1.,t) if rope else smoothstep(.54,1.,t))
	q.y=lerpf(a.y,b.y,sin(t*PI/2))+sin(PI*t)*(2.65 if rope else .9)
	return q
