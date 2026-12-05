extends CanvasLayer
signal tune_requested(power: float, grip: float, boost_power: float)
signal reset_requested

var score_label: Label
var time_label: Label
var status_label: Label
var panel: PanelContainer
var power_slider: HSlider
var grip_slider: HSlider
var boost_slider: HSlider
var _root: Control
var _car_ref: Node

func _ready() -> void:
    _root = Control.new()
    _root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(_root)

    score_label = Label.new()
    score_label.position = Vector2(20, 16)
    score_label.add_theme_font_size_override("font_size", 28)
    score_label.text = "AZUL 0  —  0 LARANJA"
    _root.add_child(score_label)

    time_label = Label.new()
    time_label.position = Vector2(20, 54)
    time_label.add_theme_font_size_override("font_size", 20)
    _root.add_child(time_label)

    status_label = Label.new()
    status_label.position = Vector2(20, 82)
    status_label.add_theme_font_size_override("font_size", 16)
    status_label.text = "PROTÓTIPO OFFLINE • WASD/Setas • Espaço turbo • E salto • R reset"
    _root.add_child(status_label)

    var tune_button := Button.new()
    tune_button.text = "OFICINA / TUNAGEM"
    tune_button.position = Vector2(20, 122)
    tune_button.size = Vector2(210, 46)
    tune_button.pressed.connect(_toggle_tuning)
    _root.add_child(tune_button)

    var reset_button := Button.new()
    reset_button.text = "REINICIAR PARTIDA"
    reset_button.position = Vector2(20, 178)
    reset_button.size = Vector2(210, 42)
    reset_button.pressed.connect(func(): reset_requested.emit())
    _root.add_child(reset_button)

    _build_tuning_panel()
    _build_touch_controls()

func _build_tuning_panel() -> void:
    panel = PanelContainer.new()
    panel.position = Vector2(250, 125)
    panel.size = Vector2(300, 340)
    panel.visible = false
    _root.add_child(panel)
    var col := VBoxContainer.new()
    col.add_theme_constant_override("separation", 8)
    panel.add_child(col)
    var title := Label.new()
    title.text = "OFICINA RÁPIDA"
    title.add_theme_font_size_override("font_size", 22)
    col.add_child(title)

    power_slider = _add_slider(col, "Potência", 0.5, 2.0, 1.0)
    grip_slider = _add_slider(col, "Aderência", 0.6, 1.6, 1.0)
    boost_slider = _add_slider(col, "Turbo", 0.6, 2.0, 1.0)

    var apply := Button.new()
    apply.text = "APLICAR AJUSTES"
    apply.pressed.connect(func():
        tune_requested.emit(power_slider.value, grip_slider.value, boost_slider.value)
        panel.visible = false
    )
    col.add_child(apply)

func _add_slider(parent: VBoxContainer, caption: String, low: float, high: float, initial: float) -> HSlider:
    var label := Label.new()
    label.text = caption
    parent.add_child(label)
    var slider := HSlider.new()
    slider.min_value = low
    slider.max_value = high
    slider.step = 0.05
    slider.value = initial
    slider.custom_minimum_size = Vector2(240, 26)
    parent.add_child(slider)
    return slider

func _toggle_tuning() -> void:
    panel.visible = not panel.visible

func update_match(blue: int, orange: int, seconds: float, active: bool) -> void:
    if not is_instance_valid(score_label):
        return
    score_label.text = "AZUL %d  —  %d LARANJA" % [blue, orange]
    time_label.text = "TEMPO: %02d:%02d" % [int(seconds) / 60, int(seconds) % 60]
    if not active:
        status_label.text = "FIM DE JOGO • Use REINICIAR PARTIDA para jogar novamente."

func _build_touch_controls() -> void:
    # Large on-screen buttons work with touch and mouse; they are intentionally simple placeholders.
    var left := _touch_button("◀", Vector2(24, -116), Vector2(70, 70))
    var right := _touch_button("▶", Vector2(102, -116), Vector2(70, 70))
    var accel := _touch_button("ACELERAR", Vector2(-178, -118), Vector2(150, 68))
    var brake := _touch_button("FREIO", Vector2(-178, -42), Vector2(150, 56))
    var boost := _touch_button("TURBO", Vector2(-178, -194), Vector2(150, 64))
    var jump := _touch_button("SALTO", Vector2(-98, -194), Vector2(70, 64))
    for b in [left, right, accel, brake, boost, jump]:
        _root.add_child(b)
    left.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    right.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    accel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    brake.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    boost.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    jump.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    # Touch buttons use input events through button press/release. This prototype exposes the
    # controls visually; connect them to the vehicle controller during integration.
    left.modulate.a = 0.82
    right.modulate.a = 0.82
    accel.modulate.a = 0.82
    brake.modulate.a = 0.82
    boost.modulate.a = 0.82
    jump.modulate.a = 0.82

func _touch_button(caption: String, offset: Vector2, button_size: Vector2) -> Button:
    var b := Button.new()
    b.text = caption
    b.size = button_size
    b.position = offset
    b.add_theme_font_size_override("font_size", 18)
    return b
