extends CanvasLayer

var game: Node3D
var root: Control
var menu: PanelContainer
var story: CheckBox
var overlay: PanelContainer
var overlay_title: Label
var overlay_text: Label
var resume: Button
var heading: Label
var objective: Label
var health: ProgressBar
var stamina: ProgressBar
var ally_health: ProgressBar
var status: Label
var ally_status: Label
var skills: Label
var target_label: Label
var target_health: ProgressBar
var toast: Label
var prompt: Label
var wheel_panel: PanelContainer
var wheel_text: Label
var telemetry: Label
var title_art: TextureRect
var shop_panel: PanelContainer
var shop_status: Label
var continue_button: Button

func label(text: String,size: int = 18,color: Color = Color("d7e8dd")) -> Label:
	var n := Label.new()
	n.text = text
	n.add_theme_font_size_override("font_size",size)
	n.add_theme_color_override("font_color",color)
	return n

func style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.035,0.09,0.09,0.92)
	s.border_color = Color(0.4,0.65,0.53,0.65)
	s.set_border_width_all(1)
	s.set_corner_radius_all(4)
	s.content_margin_left = 22
	s.content_margin_right = 22
	s.content_margin_top = 16
	s.content_margin_bottom = 16
	return s

func panel(pos: Vector2,size: Vector2) -> PanelContainer:
	var p := PanelContainer.new()
	p.position = pos
	p.custom_minimum_size = size
	p.add_theme_stylebox_override("panel",style())
	root.add_child(p)
	return p

func bar(color: Color) -> ProgressBar:
	var p := ProgressBar.new()
	p.custom_minimum_size = Vector2(0,8)
	p.show_percentage = false
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("273e3a")
	p.add_theme_stylebox_override("background",bg)
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	p.add_theme_stylebox_override("fill",fill)
	return p

func button(text: String,callback: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size.y = 44
	b.add_theme_font_size_override("font_size",18)
	b.pressed.connect(callback)
	return b

func _ready() -> void:
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	var theme := Theme.new()
	theme.default_font_size = 18
	root.theme = theme
	var top := panel(Vector2(24,22),Vector2(450,92))
	var column := VBoxContainer.new()
	top.add_child(column)
	heading = label("THE FIRST OATH",24,Color("ecd6a7"))
	column.add_child(heading)
	objective = label("MELROMARC  /  MINE OUTSKIRTS",14)
	column.add_child(objective)
	telemetry = label("",13)
	telemetry.position = Vector2(1010,30)
	root.add_child(telemetry)
	var target_box := panel(Vector2(488,24),Vector2(390,78))
	var tv := VBoxContainer.new()
	target_box.add_child(tv)
	target_label = label("",16,Color("efcb98"))
	tv.add_child(target_label)
	target_health = bar(Color("d5a27e"))
	tv.add_child(target_health)
	var left := panel(Vector2(24,504),Vector2(342,148))
	var lv := VBoxContainer.new()
	left.add_child(lv)
	lv.add_child(label("NAOFUMI  /  SHIELD HERO",16,Color("e9d5a5")))
	health = bar(Color("84d5af"))
	lv.add_child(health)
	stamina = bar(Color("92bcd3"))
	lv.add_child(stamina)
	status = label("",14)
	lv.add_child(status)
	var right := panel(Vector2(930,504),Vector2(326,148))
	var rv := VBoxContainer.new()
	right.add_child(rv)
	rv.add_child(label("RAPHTALIA  /  YOUR SWORD",16,Color("e9d5a5")))
	ally_health = bar(Color("e4bc8e"))
	rv.add_child(ally_health)
	ally_status = label("",14)
	rv.add_child(ally_status)
	var center := panel(Vector2(380,548),Vector2(535,104))
	var cv := VBoxContainer.new()
	center.add_child(cv)
	skills = label("",15)
	cv.add_child(skills)
	var controls := label("WASD move  |  Mouse aim  |  RMB guard  |  LMB bash  |  Shift sprint  |  T target  |  Tab + scroll shields  |  Esc pause",14)
	controls.position = Vector2(28,680)
	root.add_child(controls)
	toast = label("",18,Color("fff0cc"))
	toast.position = Vector2(90,440)
	toast.size = Vector2(1100,48)
	toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(toast)
	prompt = label("",20,Color("fff0bb"))
	prompt.position = Vector2(350,490)
	prompt.size.x = 580
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(prompt)
	var crosshair := label("·",28,Color("f0e0b8"))
	crosshair.position = Vector2(634,342)
	root.add_child(crosshair)
	wheel_panel = panel(Vector2(400,140),Vector2(480,280))
	wheel_text = label("",18)
	wheel_panel.add_child(wheel_text)
	wheel_panel.hide()
	title_art = TextureRect.new()
	title_art.texture = load("res://assets/title-art.png")
	title_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	title_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	title_art.size = Vector2(1280,720)
	root.add_child(title_art)
	menu = panel(Vector2(38,65),Vector2(580,580))
	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation",14)
	menu.add_child(mv)
	mv.add_child(label("CHRONICLES OF MELROMARC",15,Color("94baa7")))
	mv.add_child(label("THE FIRST OATH",42,Color("eddbb4")))
	mv.add_child(label("A Shield Hero fan game  /  First Wave Chapter",17))
	mv.add_child(label("You are the shield. Your companion is the sword.\nDraw their attention. Read the strike. Stand your ground.",19))
	mv.add_child(label("01  Discover shields and defend Raphtalia at the mine.\n02  Prepare in Riyute: brew, trade and upgrade her sword.\n03  Protect the villagers and defeat the Rift Chimera.\n\nTap RMB just before impact to parry. Face the attacker.\n1 Focus   2 Flank   3 Regroup   4 Combo   H Heal   C Craft",16))
	story = CheckBox.new()
	story.text = "Story timing  /  wider 0.35s parry window"
	mv.add_child(story)
	mv.add_child(button("BEGIN NEW CHAPTER   →",func(): game.start_run(false)))
	continue_button = button("CONTINUE FROM CHECKPOINT",func(): game.start_run(true))
	continue_button.disabled = game.progression.checkpoint < 3
	mv.add_child(continue_button)
	mv.add_child(label("New chapter keeps shield discoveries. Continue restores village/Wave.\nUnofficial fan project • Early playable build • M: mute audio",13,Color("9bb7a8")))
	overlay = panel(Vector2(365,180),Vector2(550,360))
	var ov := VBoxContainer.new()
	ov.add_theme_constant_override("separation",18)
	overlay.add_child(ov)
	overlay_title = label("",32,Color("eddbb4"))
	ov.add_child(overlay_title)
	overlay_text = label("",18)
	ov.add_child(overlay_text)
	resume = button("RESUME",func(): game.pause_game(false))
	ov.add_child(resume)
	ov.add_child(button("RETRY ENCOUNTER",func():
		game.campaign.save_checkpoint()
		get_tree().reload_current_scene()))
	ov.add_child(button("SAVE & QUIT",func():
		game.campaign.save_checkpoint()
		get_tree().quit()))
	overlay.hide()
	shop_panel = panel(Vector2(360,105),Vector2(560,500))
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation",10)
	shop_panel.add_child(sv)
	sv.add_child(label("RIYUTE SUPPLY POST",28,Color("eddbb4")))
	shop_status = label("",16)
	sv.add_child(shop_status)
	for offer in [["potion","Healing potion  /  12 silver"],["herb","Medicinal herb  /  5 silver"],["sell","Sell potion  /  Receive 8 silver"],["sword","Upgrade Raphtalia's sword  /  60 silver"],["supplies","Rusted Pipe: unlock Air Shield  /  15 silver"],["rest","Rest the party  /  15 silver"]]:
		var action: String = offer[0]
		sv.add_child(button(offer[1],func(): game.campaign.trade(action)))
	sv.add_child(button("BACK TO THE VILLAGE",func():
		game.shop = false
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED))
	shop_panel.hide()

func _process(_dt: float) -> void:
	# Fixed design coordinates scale uniformly at any window size.
	var viewport_size := get_viewport().get_visible_rect().size
	var ratio := minf(viewport_size.x/1280,viewport_size.y/720)
	root.scale = Vector2.ONE*ratio
	root.position = (viewport_size-Vector2(1280,720)*ratio)/2
	title_art.visible = menu.visible
	shop_panel.visible = game.shop
	shop_status.text = "Silver: %d   •   Sword: +%d   •   Potions: %d\n%s"%[game.campaign.coins,game.campaign.sword_level,game.potions,game.notice if game.notice_time>0 else "Brew herbs with C after closing this menu."]
	health.max_value = game.combat.max_hp
	health.value = game.combat.hp
	stamina.value = game.combat.sp
	ally_health.max_value = 140
	ally_health.value = game.ally_hp
	status.text = "HP %d / %d    SP %d / 100\n%s · Mastery %d%%" % [game.combat.hp,game.combat.max_hp,game.combat.sp,game.progression.shield().name,game.progression.mastery.get(game.progression.equipped,0)]
	ally_status.text = "%s  ·  HP %d / 140\n1 Focus   2 Flank   3 Regroup\n4 Combo  ·  Synergy %d%%" % ["AFRAID (%d/3 blocks)"%game.courage if game.fear else ("DOWNED · E nearby" if game.ally_hp<=0 else game.command),game.ally_hp,game.combat.synergy]
	skills.text = "Q  Taunt %s     F  Air Shield %s     R  Prison %s\nH  Potion ×%d     C  Brew (%d herbs)" % [ready_text("taunt"),ready_text("air"),ready_text("prison"),game.potions,game.herbs]
	objective.text = ["01  Clear the path with Raphtalia  /  %d of 3"%mini(game.defeated,3),"02  Face the Two-Headed Black Dog","03  Absorb the Black Dog Core","04  B: Supplies  /  N: Begin the Wave","05  Evacuate villagers  /  Taunt the invaders","06  Defeat the Soul Vanguard","07  Defeat the Rift Chimera","RIYUTE IS SAFE"][mini(game.stage,7)]
	if game.stage>=3:
		heading.text = "RIYUTE  /  THE FIRST WAVE"
	telemetry.text = "%d FPS  ·  %02d:%02d  ·  %d silver" % [Engine.get_frames_per_second(),int(game.elapsed)/60,int(game.elapsed)%60,game.campaign.coins]
	if game.stage==3:
		telemetry.text += "\nWave: %ds  /  B: trade"%ceili(game.campaign.preparation) if game.combat.parry_window<0.3 else "\nStory mode  /  N: start Wave"
	elif game.stage>=4:
		telemetry.text += "\nVillage: %d%%  /  Evacuated %d/5"%[game.campaign.village_hp,game.campaign.evacuated]
	if is_instance_valid(game.selected):
		target_label.text = "T  /  "+({"boss":"TWO-HEADED BLACK DOG","balloon":"ORANGE BALLOON","pup":"SHADOW HOUND","invader":"RIFT INVADER","elite":"SOUL VANGUARD","chimera":"RIFT CHIMERA"}[game.selected.kind])
		target_health.max_value = game.selected.max_hp
		target_health.value = game.selected.hp
	else:
		target_label.text = "THE MINE OUTSKIRTS"
		target_health.value = 0
	toast.text = game.notice if game.notice_time>0 else ""
	var item: Dictionary = game.nearby_pickup()
	prompt.text = "HOLD E  /  %s  %d%%" % [item.material,game.absorb_time/0.65*100] if not item.is_empty() else ""
	wheel_panel.visible = game.wheel
	if game.wheel:
		wheel_text.text = "LEGENDARY SHIELD  /  TIME SLOWED\nScroll to select · Release Tab to return\n\n"
		for definition in game.progression.definitions:
			var id: String = definition.id
			wheel_text.text += ("› " if game.progression.equipped==id else "   ")+definition.name+("  [%d%%]"%game.progression.mastery.get(id,0) if id in game.progression.unlocked else "  LOCKED")+"\n"
		wheel_text.text += "\n"+game.progression.shield().description
	overlay.visible = game.paused or not game.result.is_empty()
	resume.visible = game.result.is_empty()
	if overlay.visible:
		overlay_title.text = "OATH FULFILLED" if game.result=="victory" else ("THE SHIELD FELL" if game.result=="defeat" else "TAKE A BREATH")
		overlay_text.text = "Perfect parries: %d   •   Guards: %d\nShields discovered: %d / 7\n\n%s" % [game.combat.parries,game.combat.blocks,game.progression.unlocked.size(),"WAVE GRADE: %s  /  Village safety: %d%%\nRiyute stands because you held the line.\nChapter complete. Your progress is saved."%[game.campaign.grade(),game.campaign.village_hp] if game.result=="victory" else ("Face the attack. Taunt often. Let Raphtalia strike.\nContinue from the menu to retry the village/Wave." if game.result=="defeat" else "The encounter is paused.\nRMB faces where the camera looks.")]

func ready_text(key: String) -> String:
	return "[READY]" if game.cooldowns[key]<=0 else "[%ds]"%ceili(game.cooldowns[key])
