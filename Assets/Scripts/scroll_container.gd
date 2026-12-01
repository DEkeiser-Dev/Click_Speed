extends ScrollContainer

var posicion_anterior: Vector2 = Vector2.ZERO
var acumulado: float = 0.0

var velocidad_scroll: float = 0.0

@export var friccion: float = 4400.0

func _ready():
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var barra = $".".get_v_scroll_bar()
	barra.custom_minimum_size.x = 18


func _get_max_scroll() -> float:
	var barra = get_v_scroll_bar()
	return max(
		0.0,
		barra.max_value - barra.page
	)


func _gui_input(event):
	if event is InputEventScreenTouch:
		if event.pressed:
			posicion_anterior = event.position
			acumulado = 0.0
			velocidad_scroll = 0.0
	elif event is InputEventScreenDrag:
		var movimiento: float = event.position.y - posicion_anterior.y
		acumulado += movimiento
		var desplazamiento_entero: int = int(acumulado)
		scroll_vertical -= desplazamiento_entero
		scroll_vertical = clamp(
			scroll_vertical,
			0.0,
			_get_max_scroll()
		)
		acumulado -= desplazamiento_entero
		posicion_anterior = event.position
		velocidad_scroll = movimiento * 60.0


func _process(delta):
	if abs(velocidad_scroll) > 1.0:
		scroll_vertical -= velocidad_scroll * delta
		scroll_vertical = clamp(
			scroll_vertical,
			0.0,
			_get_max_scroll()
		)
		velocidad_scroll = move_toward(
			velocidad_scroll,
			0.0,
			friccion * delta
		)
	else:
		velocidad_scroll = 0.0
