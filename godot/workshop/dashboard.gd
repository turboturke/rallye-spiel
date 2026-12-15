extends Control
## Gemeinsames Raster für Fahrzeugwahl, Teile, Entwurf und Messlauf.
const GOLD = Color("#ffca30")
const INK = Color("#0c1015")
const MUTED = Color("#bac4cb")
const WHITE = Color("#fffdf8")
const Power = preload("res://workshop/power_unit.gd")
const Chart = preload("res://workshop/chart.gd")
var panel = PanelContainer.new()
var stack = VBoxContainer.new()
var stats = Label.new()
var comparison = Label.new()
var firing = Label.new()
var listen = Button.new()
var car = Label.new()
var card = PanelContainer.new()
var curve = Chart.new()
var bottom = Label.new()
var type = FontVariation.new()
var ui
var service
var values = []
var help
var focus
var idle

func style(color,margin=0):
	var box = StyleBoxFlat.new()
	box.bg_color = color
	box.set_content_margin_all(margin)
	return box

func _ready():
	ui = get_parent().get_parent()
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	type.base_font = get_theme_default_font()
	type.variation_embolden = .85
	type.variation_transform = Transform2D(Vector2(.93,0),Vector2(-.12,1),Vector2.ZERO)
	focus = style(GOLD,7)
	idle = style(Color("ffffff0b"),7)
	for box in [focus,idle]:
		box.content_margin_top = 4
		box.content_margin_bottom = 4
	add_child(panel)
	panel.position = Vector2(36,24)
	panel.custom_minimum_size.x = 448
	var skin = style(Color("0b1017ef"),17)
	skin.border_width_top = 3
	skin.border_color = GOLD
	panel.add_theme_stylebox_override("panel",skin)
	panel.add_child(stack)
	stack.add_theme_constant_override("separation",4)
	# Das Bild bleibt auf der Bühne frei, die Zahlen bleiben auch vor Fenstern lesbar.
	for top in [true,false]:
		var shade = TextureRect.new()
		var fade = GradientTexture2D.new()
		fade.gradient = Gradient.new()
		fade.gradient.colors = PackedColorArray([Color("080e16eb"),Color("080e1600")])
		fade.fill = GradientTexture2D.FILL_RADIAL
		fade.fill_from = Vector2(1,0 if top else 1)
		fade.fill_to = Vector2(1,1 if top else 0)
		shade.texture = fade
		shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		shade.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(shade)
		shade.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT if top else PRESET_BOTTOM_RIGHT)
		shade.offset_left = -805
		shade.offset_top = 0 if top else -103
		shade.offset_bottom = 240 if top else 0
	for item in [car,stats,comparison,firing,bottom]:
		add_child(item)
		item.mouse_filter = MOUSE_FILTER_IGNORE
		item.add_theme_color_override("font_shadow_color",Color.BLACK)
		item.add_theme_constant_override("shadow_outline_size",5)
		item.add_theme_font_size_override("font_size",17)
		item.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		item.anchor_left = 1
		item.anchor_right = 1
		item.offset_left = -770
		item.offset_right = -40
	car.add_theme_font_override("font",type)
	car.add_theme_font_size_override("font_size",33)
	car.offset_top = 35
	stats.offset_top = 82
	comparison.offset_top = 136
	comparison.add_theme_color_override("font_color",GOLD)
	comparison.add_theme_font_size_override("font_size",15)
	firing.offset_top = 162
	firing.add_theme_font_size_override("font_size",16)
	add_child(listen)
	listen.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT)
	listen.offset_left = -253
	listen.offset_top = 198
	listen.size = Vector2(213,41)
	listen.text = "▶   Klangprobe    [K]"
	listen.focus_mode = FOCUS_NONE
	decorate(listen)
	listen.add_theme_stylebox_override("normal",style(Color("0b1017dc"),7))
	listen.pressed.connect(service.action.bind("listen_draft"))
	bottom.anchor_top = 1
	bottom.anchor_bottom = 1
	bottom.offset_top = -53
	add_child(card)
	card.add_theme_stylebox_override("panel",style(Color("0b1017e9"),14))
	card.position = Vector2(36,520)
	card.custom_minimum_size = Vector2(448,176)
	card.add_child(curve)
	curve.custom_minimum_size = Vector2(360,148)
	hide()

func present(title,context,entries,selected,s,detail="",preview=false):
	ui.clear_menu()
	stack.add_theme_constant_override("separation",3 if preview else 4)
	for node in stack.get_children():
		stack.remove_child(node)
		node.queue_free()
	values.clear()
	help = null
	show()
	ui.label(stack,"RALLYE  3D     /     SERVICEPARK     /     "+context.to_upper(),13,GOLD)
	var heading = ui.label(stack,title.to_upper(),32,WHITE)
	heading.add_theme_font_override("font",type)
	if detail: ui.label(stack,detail,15,MUTED)
	var spacer = Control.new()
	spacer.custom_minimum_size.y = 1
	stack.add_child(spacer)
	for entry in entries:
		var b = ui.make_button(entry)
		var row = HBoxContainer.new()
		stack.add_child(row)
		row.add_theme_constant_override("separation",3)
		row.add_child(b)
		decorate(b)
		if preview or entries.size()>10 or service.page=="wind": b.custom_minimum_size.y = 33
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var value = ui.label(b,entry[2] if entry.size()>2 else "›",16)
		value.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		value.offset_right = -12
		value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		value.mouse_filter = MOUSE_FILTER_IGNORE
		values.append(value)
		if entry.size()>3:
			for i in 2:
				var stepper = Button.new()
				stepper.text = "−" if i==0 else "+"
				stepper.focus_mode = FOCUS_NONE
				stepper.disabled = not entry[i+3]
				stepper.custom_minimum_size.x = 41
				decorate(stepper)
				if b.custom_minimum_size.y==33: stepper.custom_minimum_size.y = 33
				stepper.mouse_entered.connect(ui.select.bind(ui.buttons.size()-1))
				stepper.pressed.connect(ui.action.emit.bind(("minus/" if i==0 else "plus/")+entry[0]))
				row.add_child(stepper)
	if service.page=="fields":
		help = ui.label(stack,"",15,MUTED)
		help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		help.custom_minimum_size = Vector2(392,78)
		help.add_theme_stylebox_override("normal",style(Color("ffffff07"),9))
	var peak = Power.peaks(s)
	car.text = s.name.to_upper()
	stats.text = "%s\n%.0f PS   /   %.0f kW    ·    %.0f Nm    ·    %.0f kg" % [Power.engine_name(s),peak.x*Power.PS,peak.x,peak.z,s.mass]
	var factory = Power.peaks(service.base())
	comparison.visible = preview or service.page=="dyno"
	comparison.text = "ZUM WERK     %+.0f PS    /    %+.0f Nm" % [(peak.x-factory.x)*Power.PS,peak.z-factory.z]
	bottom.text = "← →   Fahrzeug     /     Maus ziehen   Drehen     /     Esc   Zurück" if service.page=="" else "↑ ↓   Auswahl     /     Enter   Bestätigen     /     Esc   Zurück"
	card.visible = preview
	listen.visible = preview
	firing.visible = preview or service.page=="dyno"
	firing.text = preload("res://scripts/engine_sound.gd").firing_text(s)
	if service.page=="fields": bottom.text = "← →   Ändern     /     Enter   Bestätigen     /     Esc   Zurück"
	if preview:
		curve.preview = samples(s)
		curve.previous = samples(service.base())
		curve.max_rpm = s.maxRpm
		curve.queue_redraw()
		bottom.text = "Volllast   /   blass = Werk     ·     ← →   Ändern     /     Esc   Zurück"
	ui.select(selected)
	panel.reset_size()

func decorate(b):
	b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	b.custom_minimum_size.y = 41
	b.add_theme_font_size_override("font_size",16)
	b.add_theme_stylebox_override("normal",idle)
	b.add_theme_stylebox_override("hover",focus)
	b.add_theme_stylebox_override("pressed",focus)
	b.add_theme_stylebox_override("disabled",idle)
	b.add_theme_color_override("font_hover_color",INK)
	b.add_theme_color_override("font_pressed_color",INK)

func highlight(selected):
	for i in ui.buttons.size():
		var on = i==selected
		var b = ui.buttons[i]
		b.add_theme_stylebox_override("normal",focus if on else idle)
		b.add_theme_color_override("font_color",INK if on else WHITE)
		values[i].add_theme_color_override("font_color",INK if on else GOLD)
	if help:
		var action = ui.buttons[selected].get_meta("action")
		help.text = service.hint(action)
		if service.category in ["Dämpfer und Höhe","Fahrwerk","Achsgeometrie"]:
			service.inspection.select_axle(service.game,action)

func samples(s):
	var points = PackedVector3Array()
	for p in s.torqueCurve: points.append(Vector3(p[0],p[0]*p[1]*TAU/60000.,p[1]))
	return points
