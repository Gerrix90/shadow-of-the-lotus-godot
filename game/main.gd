extends Node3D
const Run=preload("res://core/run.gd")
const Dancer=preload("res://art/dancer.gd")
const Village=preload("res://art/village.gd")
const Interface=preload("res://ui/hud.gd")
const ACTIONS={KEY_C:"low",KEY_SPACE:"jump",KEY_R:"roll",KEY_F:"hook"}
var village=Village.new()
var hero=Dancer.new()
var people=[]
var camera=Camera3D.new()
var hud=Interface.new()
var state=Run.new()
var mode="menu"
var choice=0
var selected=0
var difficulty=1
var profile=ConfigFile.new()
var save_path="user://lotus.cfg"
var yaw=0.
var pitch=.19
var zoom=5.2
var time=0.
var pressed={}
var note=""
var ttl=0.
var rope
var target_roof
var sound={}
var music=AudioStreamPlayer.new()
var muted=false
var menu_time=0.
var photo=false
var auto_turn=false
var guide=false
var result_saved=false
var previous="menu"
var testing=false
var closing=false

func _ready():
	get_tree().auto_accept_quit=false
	testing="--check" in OS.get_cmdline_user_args()
	if testing: save_path="user://test-lotus.cfg"
	profile.load(save_path)
	muted=profile.get_value("prefs","muted",false)
	add_child(village)
	village.build(state.world)
	add_child(hero.make())
	for j in 7:
		var model=Dancer.new().make(true)
		add_child(model)
		people.append(model)
	camera.fov=60.
	camera.near=.05
	camera.far=170.
	add_child(camera)
	rope=MeshInstance3D.new()
	rope.mesh=CylinderMesh.new()
	rope.mesh.height=1.
	rope.mesh.radial_segments=8
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color("ffd68a")
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	rope.material_override=mat
	add_child(rope)
	var layer=CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.host=self
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for fx in ["step","jump","menu","listen","caught","win","land","roll","hook","collect"]:
		var player=AudioStreamPlayer.new()
		player.stream=load("res://art/"+fx+".wav")
		player.volume_db=-13 if fx=="step" else -6
		player.max_polyphony=3
		add_child(player)
		sound[fx]=player
	add_child(music)
	music.stream=preload("res://art/rain.wav")
	music.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	music.stream.loop_end=roundi(music.stream.get_length()*music.stream.mix_rate)
	music.volume_db=-6
	if DisplayServer.get_name()!="headless": music.play()
	AudioServer.set_bus_mute(0,muted)
	update_view(.016)

func play(fx):
	if sound.has(fx): sound[fx].play()

func switch(to):
	mode=to
	choice=0
	pressed.clear()
	photo=false
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if to=="play" and not testing else Input.MOUSE_MODE_VISIBLE
	hud.queue_redraw()

func start():
	state=Run.new(selected,difficulty)
	yaw=state.yaw
	village.set_sky(selected)
	pitch=.19
	zoom=5.2
	auto_turn=false
	result_saved=false
	switch("play")
	say(Run.HINTS[selected],3.)

func record():
	var key=str(selected)+"-"+str(difficulty)
	var record_time=profile.get_value(key,"time",INF)
	profile.set_value(key,"time",minf(state.elapsed,record_time))
	var old=profile.get_value(key,"rank","")
	if old=="" or "SABC".find(state.rank())<"SABC".find(old):
		profile.set_value(key,"rank",state.rank())
	profile.set_value(key,"wins",profile.get_value(key,"wins",0)+1)
	result_saved=profile.save(save_path)==OK

func entries():
	match mode:
		"menu": return ["Begin mission","Mission          "+["Moon Scroll","Signal Fires","Last Ferry"][selected],"Difficulty     "+["Story","Shinobi","Master"][difficulty],"How to play","Exit"]
		"pause": return ["Resume","Restart mission","How to play","Main menu"]
		"finish": return ["Next mission","Play again","Main menu"] if selected<2 else ["Play again","Main menu"]
		"help": return ["Back"]
	return []

func choose(direction=1):
	var action=entries()[choice]
	play("menu")
	match action:
		"Begin mission","Restart mission","Play again": start()
		"Next mission":
			selected+=1
			start()
		"Exit": shutdown()
		"Resume": switch("play")
		"Main menu":
			state=Run.new()
			village.set_sky(0)
			switch("menu")
		"How to play":
			previous=mode
			switch("help")
		"Back": switch(previous)
		_:
			if choice==1: selected=posmod(selected+direction,3)
			else: difficulty=posmod(difficulty+direction,3)

func say(message,seconds=1.8):
	note=message
	ttl=seconds

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST: shutdown()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="play" and not testing: switch("pause")

func _input(e):
	if e is InputEventMouseMotion:
		if mode=="play":
			yaw-=e.relative.x*.003
			pitch=clampf(pitch+e.relative.y*.002,.015,.97)
			if abs(e.relative.x)>2: auto_turn=false
		else:
			var hit=hud.hit(e.position)
			if hit>=0: choice=hit
	if e is InputEventMouseButton and e.pressed:
		if mode=="play":
			if e.button_index==MOUSE_BUTTON_WHEEL_UP: zoom=maxf(2.8,zoom-.48)
			if e.button_index==MOUSE_BUTTON_WHEEL_DOWN: zoom=minf(8.,zoom+.48)
		elif e.button_index==MOUSE_BUTTON_LEFT and hud.hit(e.position)>=0:
			choice=hud.hit(e.position)
			choose()
	if not (e is InputEventKey and e.pressed and not e.echo): return
	var key=e.keycode
	if key==KEY_M:
		muted=not muted
		AudioServer.set_bus_mute(0,muted)
		profile.set_value("prefs","muted",muted)
		profile.save(save_path)
		return
	if key==KEY_F11:
		get_window().mode=Window.MODE_WINDOWED if get_window().mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
		return
	if key==KEY_ESCAPE:
		match mode:
			"play": switch("pause")
			"pause": switch("play")
			"help": switch(previous)
			"finish":
				state=Run.new()
				village.set_sky(0)
				switch("menu")
		return
	if mode=="play":
		if ACTIONS.has(key): pressed[ACTIONS[key]]=true
		if key==KEY_H: photo=not photo
		if key==KEY_Q: auto_turn=true
		if key==KEY_TAB: guide=not guide
	else:
		if key in [KEY_UP,KEY_W,KEY_DOWN,KEY_S]:
			choice=posmod(choice+(-1 if key in [KEY_W,KEY_UP] else 1),entries().size())
			play("menu")
		elif key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]: choose()
		elif key in [KEY_LEFT,KEY_RIGHT] and mode=="menu" and choice in [1,2]: choose(-1 if key==KEY_LEFT else 1)

func _physics_process(dt):
	if mode!="play": return
	var steer=float(Input.is_key_pressed(KEY_LEFT))-float(Input.is_key_pressed(KEY_RIGHT))
	if steer!=0: auto_turn=false
	yaw+=steer*dt*2.42
	if auto_turn:
		var goal=state.angle(state.target()-state.p)
		yaw=lerp_angle(yaw,goal,minf(1.,dt*7.))
		if abs(angle_difference(yaw,goal))<.015: auto_turn=false
	var f=state.facing(yaw)
	var move=Vector3(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),0,float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W))).normalized().rotated(Vector3.UP,yaw)
	var i={"move":move,"forward":f,"sprint":Input.is_key_pressed(KEY_SHIFT)}
	for a in ACTIONS.values(): i[a]=pressed.has(a)
	pressed.clear()
	state.tick(dt,i)
	ttl-=dt
	for fx in state.events:
		play(fx)
		match fx:
			"collect":
				say("Moon scroll secured   /   Return to the lotus" if selected==0 else "Checkpoint   /   "+Run.GOALS[selected][state.index],3.)
				auto_turn=true
			"reset": auto_turn=true
			"no_rope": say("Rope unavailable   /   Space to climb")
			"miss": say("Face a closer roof")
			"win":
				record()
				switch("finish")

func _process(dt):
	time+=dt
	if mode in ["play","menu"]:
		if mode=="menu": menu_time+=dt
		update_view(dt)
	hud.queue_redraw()

func update_view(dt):
	var s=state
	var p=s.p
	hero.position=p
	hero.rotation.y=s.yaw
	hero.animate(dt,s.step,minf(1.,s.speed*.176),s.low,s.roll,s.vy!=0 or not s.launch.is_empty(),not s.launch.is_empty(),s.world.floor_at(p))
	for j in people.size():
		people[j].visible=j<s.guards.size()
		if j>=s.guards.size(): continue
		var g=s.guards[j]
		var person=people[j]
		person.position=g.pos
		person.rotation.y=g.angle
		person.animate(dt,g.phase,.61 if g.moving else 0.,false,0.,false,false,0.)
	rope.visible=not s.launch.is_empty() and s.launch.rope
	if rope.visible:
		var a=hero.hand.global_position
		var b=s.launch.b+Vector3.UP*.1
		var d=b-a
		rope.transform=Transform3D(Basis(Quaternion(Vector3.UP,d.normalized()))*Basis.from_scale(Vector3(.037,d.length(),.037)),(a+b)*.5)
	village.target.position=s.target()+Vector3.UP*(1.16+.14*cos(2*time))
	village.target.rotation.y=time
	village.target.rotation.z=.3
	for j in village.beacons.size():
		village.beacons[j].visible=s.mission==1 and j<s.index
	village.target.visible=s.target()!=s.world.HOME
	village.home.rotation.y=time*.25
	village.rain.position=p+Vector3.UP*11
	target_roof=s.world.roof(p,s.facing(yaw)) if s.launch.is_empty() and s.mission!=2 else null
	if mode=="menu":
		camera.position=Vector3(-2.4+sin(menu_time*.17)*.74,2.1+cos(menu_time*.29)*.19,26.85)
		camera.look_at(Vector3(-2.14,1.54,19.4))
	else:
		var center=p+Vector3.UP*1.42
		var boom=Vector3(0,sin(pitch),cos(pitch)).rotated(Vector3.UP,yaw)
		var far=zoom
		if boom.z>.01: far=minf(far,(31.-p.z)/boom.z)
		if boom.z<-.01: far=minf(far,(-27.-p.z)/boom.z)
		if abs(boom.x)>.01: far=minf(far,(26.25-sign(boom.x)*p.x)/abs(boom.x))
		for b in s.world.obstacles:
			var hit=b.grow(.19).intersects_segment(center,center+boom*zoom)
			if hit!=null: far=minf(far,maxf(.32,center.distance_to(hit)-.25))
		camera.position=center+boom*far
		camera.look_at(center+Vector3.UP*.14)
		hero.visible=far>1.17
	if mode=="menu": hero.visible=true

func shutdown():
	if closing: return
	closing=true
	set_process_input(false)
	set_physics_process(false)
	music.stop()
	music.stream=null
	for player in sound.values():
		player.stop()
		player.stream=null
	# Give the mixer time to release the active playbacks before the tree exits.
	await get_tree().create_timer(.18).timeout
	get_tree().quit()
