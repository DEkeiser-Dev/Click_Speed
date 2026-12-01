extends PanelContainer

## ESTE SCRIPT SE DEDICA A:
## TODA LA LOGICA DEL PANEL QUE APARECE AL SALIR O TERMINAR UN DESAFIO
## MAIN_CODE LE ENVIA LOS DATOS Y EN ESE MOMENTO SE ENVIE LOS DATOS A GRAFICAR
## Y SE MUESTRA CON UNA ANIMACION D ENTRADA Y SE VE LAS ESTADISTICAS
## ( RESUMEN DE LO PASO EN EL DESAFIO )

# variables importante para toda la logica
# de aparecer el resumen del desafio
# ( grafica y estadistica )
# nodo principal
var main
# grafica
var panel
# animacion de entrada
var animatic
# codigo principal
var main_code
# audio click
var a_click
# texto nuevo record
var new_record
# texto de estadistica
var text
# conteneder del nodo principal
var main_contenedor_del_main
# nodo que es el que almacena los paneles que seleccionan modo y seg en el main
var paneles_selectores_main


# carga los objetos necesarios.
func _objetos():
	main = $"."
	panel = $Panel
	animatic = $Anima
	main_code = $"../../.."
	a_click = $"../../click"
	new_record = $Panel2/New_Record
	text = $Panel2/Estadisticas/esta
	main_contenedor_del_main = $".."
	paneles_selectores_main = $"../../Botones_ocultar desafio/paneles"


# pues inicia :V
func _ready() -> void:
	_objetos()

	# espera del main_code la señal
	main_code.datos_final.connect(_datos)


func _datos(
_player: int, # numero de jugadores ( o modo )
_a: Dictionary, # jugador 1
_b: Dictionary, # jugador 2
_c: Dictionary, # jugador 3
_d: Dictionary, # jugador 4
_text: String # texto de las estadisticas 
):
	# ( X: cuantos jugadores, Y: si hay puntos o no )
	var _list = [
		Vector2(1,1),
		Vector2(2,1),
		Vector2(2,1),
		Vector2(3,0),
		Vector2(4,0)
		]
	# aparece el main
	main.visible = true
	# se pone el texto ( estadistica )
	text.text = _text
	# se envia a hacer la grafica
	panel._Grafica_Comparativa(_list[_player].x,_a,_b,_c,_d,_list[_player].y)
	# animacion de entrada
	animatic.play("aparecer")
	_centrar_panel()


# simplemente cierra las estadisticas/ puntuacion dada para volver al main
func _on_x_button_pressed() -> void:
	new_record.visible = false
	a_click.play()
	paneles_selectores_main.visible = true
	main.visible = false


# centra el main_contenedor del main de manera de Y
## TODO PROXIMAMENTE HACER EL EJE X
func _centrar_panel():
	await get_tree().process_frame
	var _pantalla = get_viewport_rect().size
	main_contenedor_del_main.global_position.y = (_pantalla.y - size.y) / 2
