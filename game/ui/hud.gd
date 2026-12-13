extends Control
const title=preload("res://art/cinzel.ttf")
const body=preload("res://art/manrope.ttf")
const white=Color("fff1d7")
const muted=Color("bdc8d8")
const gold=Color("ffcf7e")
const red=Color("ff5665")
const ink=Color("081422ea")
var host
var buttons=[]
func hit(p):
	for i in buttons.size():
		if buttons[i].has_point(p): return i
	return -1

func label(x,y,s,px=19,c=white,font=body,align=0):
	var w=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	var q=Vector2(x-w*align,y)
	draw_string(font,q+Vector2(1,2),s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,Color(0,0,0,.61))
	draw_string(font,q,s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,c)

func box(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)

func diamond(p,r,col):
	var pts=PackedVector2Array([p+Vector2(0,-r),p+Vector2(r,0),p+Vector2(0,r),p+Vector2(-r,0),p+Vector2(0,-r)])
	draw_polyline(pts,Color(.02,.03,.08,.8),5,true)
	draw_polyline(pts,col,2,true)

func stamp(x,y,scale):
	var p=Vector2(x,y)
	draw_circle(p,28*scale,Color("bf263f"))
	for j in [-1,0,1]:
		var poly=PackedVector2Array()
		for i in 20:
			var a=i*PI/10
			var v=Vector2(cos(a)*5.4,sin(a)*14-12)
			poly.append(p+Vector2(0,13)*scale+v.rotated(j*.8)*scale)
		draw_colored_polygon(poly,gold)

func _draw():
	if not host: return
	buttons.clear()
	var w=size.x
	var h=size.y
	var s=host.state
	if host.mode=="play":
		if not host.photo: play_hud(w,h,s)
		return
	var x=84.
	var y=h*.5
	for j in 112:
		var u=j/112.
		box(j*w*.68/112.,0,w*.68/112.,h,Color(.015,.039,.085,.94*(1.-smoothstep(.32,1.,u))))
	var offset=y+29
	if host.mode=="menu":
		stamp(x+23,y-281,.93)
		label(x+71,y-275,"G   O   D   O   T      /      E   D   I   T   I   O   N",14,gold)
		label(x,y-158,"Shadow",98,white,title)
		label(x+3,y-84,"of the Lotus",65,white,title)
		box(x+4,y-54,52,3,red)
		label(x+74,y-47,s.NAMES[host.selected],17,gold)
		label(x+3,y-2,s.BRIEFS[host.selected],20,muted)
	elif host.mode=="help":
		label(x,y-255,"Field notes",56,white,title)
		var rows=[["W A S D","Move  /  Shift to sprint"],["Mouse • ← →","Look around  /  Scroll to zoom"],["C","Toggle crouch to quiet your steps"],["Space","Jump or climb near a wall"],["F","Travel to the gold roof marker"],["R","Roll in your direction of travel"],["Q • Tab","Face objective  /  Show village map"],["H • M • F11","Hide HUD  /  Mute  /  Fullscreen"],["Rank S","No captures and suspicion below 40%"]]
		for i in rows.size():
			label(x,y-189+i*44,rows[i][0],18,gold)
			label(x+168,y-189+i*44,rows[i][1],18)
		offset=y+222
	elif host.mode=="pause":
		label(x,y-100,"Paused",66,white,title)
		label(x,y-35,"The river can wait.",22,muted)
	elif host.mode=="finish":
		label(x,y-258,"M I S S I O N    C O M P L E T E",18,gold)
		label(x,y-116,"Rank "+s.rank(),106,white,title)
		label(x,y-55,"%.1f s    /    %.0f m    /    %d captures" % [s.elapsed,s.distance,s.caught],23)
		label(x,y-12,"Peak suspicion  %.1f%%     •     %d rope trips" % [s.peak*100,s.hooks],19,muted)
		label(x,y+26,"Progress saved" if host.result_saved else "Could not save progress",18,gold)
		offset=y+83
	var items=host.entries()
	for i in items.size():
		var top=offset+i*58
		var active=i==host.choice
		buttons.append(Rect2(x,top,397,49))
		box(x,top,397,49,Color("bc2846") if active else Color("101e32dc"))
		if active: box(x,top,4,49,gold)
		label(x+21,top+32,items[i],20,white if active else muted)
		if active: label(x+372,top+32,"›",26,gold,body,1.)
	label(x,h-35,"↑  ↓    Select       Enter    Confirm       M    "+("Unmute" if host.muted else "Mute"),15,muted)
	if host.mode=="menu":
		var record=host.profile.get_value(str(host.selected)+"-"+str(host.difficulty),"rank","")
		if record!="": label(w-52,h-48,"BEST    %s    /    %.2f s" % [record,host.profile.get_value(str(host.selected)+"-"+str(host.difficulty),"time",0.)],19,gold,body,1.)

func tag(v,w,h,text,color):
	var cam=host.camera
	var p=cam.unproject_position(v)
	if cam.is_position_behind(v):
		p=Vector2(64 if (v-cam.position).dot(cam.global_basis.x)<0 else w-64,h*.5)
	p=p.clamp(Vector2(74,142),Vector2(w-74,h-122))
	diamond(p,10,color)
	label(p.x,p.y-22,text,16,color,body,.5)

func play_hud(w,h,s):
	var cam=host.camera
	var p=s.p
	var goal=s.target()
	tag(goal+Vector3.UP*2.22,w,h,"%d m" % roundi(goal.distance_to(p)),white)
	if host.target_roof!=null:
		tag(host.target_roof+Vector3.UP*.48,w,h,"F",gold)
	for g in s.guards:
		var tip=g.pos+Vector3.UP*2.55
		if g.mode=="search" and not cam.is_position_behind(tip) and s.world.clear(cam.position,tip):
			var q=cam.unproject_position(tip)
			label(q.x,q.y,"!" if g.seen>.1 else "?",29,red if g.seen>.1 else gold,body,.5)
	box(39,35,356,85,ink)
	box(39,35,3,85,gold)
	stamp(85,77,.86)
	label(129,67,s.NAMES[host.selected],14,gold)
	label(129,98,s.GOALS[s.mission][s.index],22)
	box(w-237,35,199,85,ink)
	label(w-214,67,"%02d:%02d" % [int(s.elapsed)/60,int(s.elapsed)%60],22)
	label(w-59,67,"RANK  "+s.rank(),16,gold,body,1.)
	label(w-214,99,"Suspicion   %d%%" % roundi(s.alert*100),15,muted)
	box(w-237,116,199,4,Color("40516b"))
	box(w-237,116,s.alert*199,4,red)
	if s.search:
		box(w*.5-103,46,206,45,ink)
		label(w*.5,76,"SEARCHING",17,red if s.alert>.32 else gold,body,.5)
	if host.ttl>0:
		box(w*.5-260,h-156,520,46,ink)
		label(w*.5,h-126,host.note,19,white,body,.5)
	box(39,h-85,195,48,ink)
	label(60,h-54,"C   "+("CROUCH" if s.low else "STAND"),16,gold)
	for i in 4: box(180+i*9,h-54-4*(i+1),5,4*(i+1),white if s.noise>i or (i==0 and s.speed>.2) else Color("48546b"))
	box(w-584,h-85,545,48,ink)
	label(w-560,h-54,("F   Rope      " if s.mission!=2 else "No rope     ")+"Space   Climb      R   Roll      Q   Face goal      Tab   Map",16,muted)
	if host.guide:
		var center=Vector2(w/2,h/2)
		box(center.x-221,center.y-226,442,452,ink)
		for b in s.world.buildings:
			var pt=b.position
			draw_rect(Rect2(center+Vector2(pt.x,pt.z)*7,Vector2(b.size.x,b.size.z)*7),Color("384b64"))
		box(center.x-205,center.y+70,410,63,Color("26587c"))
		for x in s.world.BRIDGES: box(center.x+x*7-12,center.y+70,24,63,Color("92494c"))
		for g in s.guards: draw_circle(center+Vector2(g.pos.x,g.pos.z)*7,4,red)
		diamond(center+Vector2(goal.x,goal.z)*7,8,gold)
		draw_circle(center+Vector2(p.x,p.z)*7,6,white)
		label(center.x,center.y-194,"NORTH    /    CASTLE",14,gold,body,.5)
	if s.alarm>0:
		box(0,0,w,h,Color(.26,.02,.09,.66))
		label(w/2,h/2,"Spotted",67,white,title,.5)
		label(w/2,h/2+52,"Returning to cover",22,gold,body,.5)
