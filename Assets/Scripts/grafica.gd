extends Sprite2D

## ESTE SCRIPT SE DEDICA A:
## CREAR TODA LA GRAFICA DE MANERA LOGICA, CON LOS DATOS DADOS DEL USUARIO
## EL SCRIPT LO TRANSFORMA EN UN LECTURA PARA CREAR SEGMENTOS Y RICH ( TEXTO )
## USA ESOS DATOS PARA SABER CUANTOS RICH Y CUANTOS SEGMENTOS HACER Y COMO POSICIONAR
## LA LINEA QUE REPRESENTA A EL/LOS JUGADOR(ES) ADEMAS DE TENER IMPLEMENTADO QUE CUANDO
## LE DES CLICK A UN LABEL DE UN JUGADOR SE ESPECIFIQUE LA LINEA QUE REPRESENTA
## ADEMAS ESTE SCRIPT PRESENTA TENER 2 TIPOS DE SCRIPT BASE, EL GRAFICA_COMPARATIVA ( DE 1-4 JUGADORES Y SI HABRAN PUNTOS )
## O LA SIMPLE GRAFICA ( UN SOLO JUGADOR ESPECIFICO )
## Y PUES OBVIAMENTE SE USA MUCHO INGENIO PARA CONVERTIR LOS DATOS EN COORDENADAS EN EL ESPACIO DEL PANEL

# variable que apuntara al panel
var panel

# variable panel ( de todo tipo la vdd )
var escala_x
var escala_y
var tamaño_panel
var mitad
var ancho_real
var alto_real
var mitad_x
var mitad_y

# datos importantes para la grafica
# ( en su mayoria son labels )
var eje_x
var eje_y
var cps
var sec
var num_seg
var num_cps

# lineas que representaran el jugador(es)/equipo(s)
var linea
var linea_2
var linea_3
var linea_4

# label(texto) de jugador(es)/equipo(s)
var label_player_1
var label_player_2
var label_player_3
var label_player_4

# contenedor de datos de grafica por jugador
# ( estructura por jugador 
# [
# "CPS": [], # lista de datos, por segundo ( 0 - X )
# "M_Clicks": 0, # maximo de click registrado
# "M_Seg": 0 # maximo de segundos ( X )
# ]
var players := [
	[], # player 1
	[], # player 2
	[], # player 3
	[] # player 4
	]

# todos los colores posibles para la grafica
var Colors = {
	"rojo": Color.RED,
	"rojo_p": Color.DARK_RED,
	"azul": Color.BLUE,
	"azul_p": Color.NAVY_BLUE,
	"azul_violeta": Color.MEDIUM_SLATE_BLUE,
	"blanco": Color.WHITE,
	"gris_p": Color.DIM_GRAY,
	"negro": Color.BLACK,
	"amarillo": Color.YELLOW,
	"verde": Color.MEDIUM_SPRING_GREEN,
	"verde_p": Color.LIME_GREEN,
	"naranja": Color.ORANGE_RED,
	"Morado": Color.MEDIUM_PURPLE
}

# listado de elementos en su orden
var lineas_Array := []
var labels_Array := []
var colors_Array := []

# variables que diran que color sera la linea o el punto
# ( dependiendo del jugador etc )
var Color_Line2D_Is = "verde"
var Color_Point_Is = "verde_p"


# cargar los objetos en variables.
func _cargar_objetos():
	panel = self
	escala_x = maxf(absf(panel.scale.x), 0.001)
	escala_y = maxf(absf(panel.scale.y), 0.001)
	tamaño_panel = panel.texture.get_size().x
	mitad = tamaño_panel / 2.0
	ancho_real = tamaño_panel * escala_x
	alto_real = tamaño_panel * escala_y
	mitad_x = ancho_real / 2.0
	mitad_y = alto_real / 2.0
	eje_x = $"EJE X"
	eje_y = $"EJE Y"
	cps = $cps
	sec = $sec
	num_seg = $num_seg
	num_cps = $num_cps
	linea = $Line2D
	linea_2 = $Line2D2
	linea_3 = $Line2D3
	linea_4 = $Line2D4
	label_player_1 = $Jugadores/J1
	label_player_2 = $Jugadores/J2
	label_player_3 = $Jugadores/J3
	label_player_4 = $Jugadores/J4
	lineas_Array = [ 
		linea, linea_2, linea_3, linea_4 
	]
	labels_Array = [ 
		label_player_1, label_player_2, label_player_3, label_player_4
	]
	colors_Array = [ 
		Colors["verde_p"], Colors["rojo_p"], Colors["gris_p"], Colors["azul_p"]
	]

# al iniciar :V
func _ready() -> void:
	_cargar_objetos()

	# se hace la conectada a gui_input y si detecta algo
	# manda los datos asignados en el .bind a la func
	# _presionar_label
	label_player_1.gui_input.connect(_presionar_label.bind( 1, label_player_1 ))
	label_player_2.gui_input.connect(_presionar_label.bind( 2, label_player_2 ))
	label_player_3.gui_input.connect(_presionar_label.bind( 3, label_player_3 ))
	label_player_4.gui_input.connect(_presionar_label.bind( 4, label_player_4 ))


# graficar un solo jugador
func _Graficar(
_x # diccionario del jugador
):
# mostrar los labels importantes
	_mostrar_ocultar_grafica(true)

# limpiar los puntos anteriores ( si hay )
	_limpiar_poligonos()

# asignador de color ( base )
	_Elegir_Color(0)

# dibuja la grafica con los datos que le da la func 
# _grafica_logica_matematica con el diccionario _x
# y usa la linea base
	_dibujar_grafica(_grafica_logica_matematica(_x), linea)

# asignar al label_1 con el ID de player_1
# de resto los demas vacios.
	label_player_1.text = "player_1"
	label_player_2.text = ""
	label_player_3.text = ""
	label_player_4.text = ""


# grafica hazta 4 jugadores, ademas de mandar a las demas funciones a dibujar lo que ella le mandaron
# y tiene un valor especial que le dice si hay puntos en esa graficacion o no ( _p )
func _Grafica_Comparativa(
_players, # cuantos jugadores se mostraran
_x, # diccionario player_1
# ( se colocan en vacio ({}) para no tener errores y tenerlo por default )
_y = {}, # diccionario player_2
_z = {}, # diccionario player_3
_w = {}, # diccionario player_4
_p = 1 # si se hace los puntos en la grafica o no
):
# mostrar los labels importantes
	_mostrar_ocultar_grafica(true)

# limpiar los puntos anteriores ( si hay )
	_limpiar_poligonos()

# guarda los diccionarios en el Array de players y ademas
# busca en los diccionarios datos el "M_Clicks" mas alto y lo coloca
# en cada diccionario del array para poder hacer mejores comparaciones
	_convercion_datos_player(_players, _x, _y, _z, _w)

# limitar los datos de 1-4, si es mejor a 1 sera 1 o mayor a 4 sera 4.
	_players = clampi(_players, 1, 4)

# se restablece el estado original de las lineas ( vacias o sin nada )
	for _line in [linea, linea_2, linea_3, linea_4]:
		_line.clear_points()

# limpia los label de los jugadores
	label_player_1.text = ""
	label_player_2.text = ""
	label_player_3.text = ""
	label_player_4.text = ""


# se manda a crear las lineas y demas dependiendo de player
	for i in _players:
		var _v = players[i] # diccionario de player
		var _u = lineas_Array[i] # linea de player
		
		# basicamente hace esto:
		# ( estos son los ID y seran para que mostrar el label )
		# i == 0: [ "player_1", "", "", ""]
		# i == 1: [ "TEAM1", "TEAM2", "", ""]
		# i == 2: [ "player_1", "player_2", "player_3", ""]
		# i == 3: [ "player_1", "player_2", "player_3", "player_4"]
		label_player_1.text = "TEAM1" if i == 1 else "player_1"
		if i == 0:
			label_player_2.text = ""
		elif i != 0:
			label_player_2.text = "TEAM2" if i == 1 else "player_2"
		label_player_3.text = "" if i < 2 else "player_3"
		label_player_4.text = "" if i < 3 else "player_4"

	# si _v no es un diccionario entonces se salta esta iteracion y continua
	# ( y eso hace que lo siguiente no se ejecute )
		if not _v is Dictionary:
			continue

	# asignador de color ( i )
		_Elegir_Color(i)

	# dibuja la grafica con los datos, y como es for, esto hace que el maximo sea 4
	# llamados para cada linea.
		_dibujar_grafica(_grafica_logica_matematica(_v), _u, _p)


# guarda los diccionarios en el Array de players y ademas
# busca en los diccionarios datos el "M_Clicks" mas alto y lo coloca
# en cada diccionario del array para poder hacer mejores comparaciones
func _convercion_datos_player(
_players, # cuantos jugadores se mostraran
_x, # diccionario player_1
_y, # diccionario player_2
_z, # diccionario player_3
_w  # diccionario player_4
):
	# maximo ( lit ) de click 
	# encargada de guaradar el "M_Clicks" mas grande
	var _peak = 0

# limitar los valores de (1-4)
	_players = clampi(_players, 1, 4)

# asignar los valores de los diccionarios en el Array de diccionarios 
# que representan los jugadores
	players[0] = _x
	players[1] = _y
	players[2] = _z
	players[3] = _w

# hace que todos los diccionarios de los jugadores tengan
# el mismo maximo de click, amacenando el valor mas algo si suporo
# al anterior y despues a todos se les iguala a ese valor para 
# asi poder comparar mejor 
	for i in _players:
		# si ese jugador en "M_Clicks" es mayor a maximo
		if players[(i)]["M_Clicks"] > _peak:
			# maximo se actualiza con ese dato
			_peak = players[(i)]["M_Clicks"]

	for i in _players:
		# todos los "M_Clicks" seran el maximo registrado
		players[(i)]["M_Clicks"] = _peak


# func para asignar el color del label y el color de los puntos
# cosa muy importante la vdd para diferenciar los datos
func _Elegir_Color(
_x # numero de que representara que color dar.
):
	match _x:
		# color usado para jugador 2 o team 2
		1:
			Color_Line2D_Is = "rojo"
			Color_Point_Is = "rojo_p"
		# color usado para jugador 3
		2:
			Color_Line2D_Is = "amarillo"
			Color_Point_Is = "gris_p"
		# color usado para jugador 4
		3:
			Color_Line2D_Is = "azul"
			Color_Point_Is = "azul_p"
		# color base
		_:
			Color_Line2D_Is = "verde"
			Color_Point_Is = "verde_p"


# mostrar/ocultar los datos ( label ) cuando se inicia la grafica
# o cuando se necesita y ya
func _mostrar_ocultar_grafica( _bool ):
	panel.self_modulate = Color.WHITE if _bool else Color(1, 1, 1, 0)
	eje_x.visible = true if _bool else false
	eje_y.visible = true if _bool else false
	cps.visible = true if _bool else false
	sec.visible = true if _bool else false
	num_seg.visible = true if _bool else false
	num_cps.visible = true if _bool else false


# basicamente hace que el diccionario dado sea compatible con la logica del sistema
# normaliza las coordenadas, crea las coordenadas de los segmentos en X Y
# ( normalizados y originales ) y retorna los datos
func _grafica_logica_matematica(_x):
# lo que mira un lado del panel ( para hacer una conversion )
	var _tamaño_panel = 1.0

# se guarda los datos ( maximo de click 
#  y en seg se resta 1 porque es num_seg + 0 y despues se busca
# el valor mas grande de 0 a x)
## maxi(a,b) BUSCA EL VALOR MAS ALTO DE LOS 2 VALORES
	var _n = int(_x["M_Clicks"])
	var _seg = maxi(_x["CPS"].size() - 1, 0)

# se actualiza los labels para la grafica
# ( click maximo y maximo de segundos )
	num_cps.text = str(_n)
	num_seg.text = str(int(_x["M_Seg"]))

# listas temporales( locales ) para segmentos
	var _Y = {}
	var _X = {}

# de diccionario a diccionario con datos como en que lugar se ponen los
# segmentos de divicion para ser mas dinamico
	var _vector2 = {
		"coordenadas": {}, # guarda vector2
		"segmentoX": {}, # lista de coordenadas de segmeto X normalizados
		"segmentoY": {}, # lista de coordenadas de segmeto Y normalizados
		"valoresX": {}, # lista de coordenadas de segmeto X original
		"valoresY": {} # lista de coordenadas de segmeto Y original
	}

# valor especializado para los 2 segmentos
	var _trayectoria = 0

# 2 vueltas para los 2 segmentos
	for i in 2:
		# si trayectoria es 0 sera igual _n, de lo contrario _seg
		var _N = _n if _trayectoria == 0 else _seg

		# guarda las listas de manera local y de manera "guardarla para mas adelante"
		# y obviamente llama a la func especializada para crear las coorde de los segmentos
		if _trayectoria == 0:
			_X = _metodos_de_divicion_segmentos(_N)
			_vector2["valoresX"] = _X.duplicate()
		else:
			_Y = _metodos_de_divicion_segmentos(_N)
			_vector2["valoresY"] = _Y.duplicate()

		# normalizar los valores locales de 0 - 1
		# ( coordenadas de los segmentos )
		if _trayectoria == 0:
			# recoje el ultimo dato de la lista
			var _ultimo = _X[_X.size() - 1]
			for e in _X.size():
				_X[e] = float(_X[e]) / maxf(_ultimo, 1.0) * _tamaño_panel
		else:
			# recoje el ultimo dato de la lista
			var _ultimo = _Y[_Y.size() - 1]
			for e in _Y.size():
				_Y[e] = float(_Y[e]) / maxf(_ultimo, 1.0) * _tamaño_panel

		# cambio para el siguiente segmento
		_trayectoria += 1

	# noramliza los valores de de 0 - 1
	# ( crea las coordenas de click y segundos )
	for u in range(_x["CPS"].size()):
		# segundos ( o sea eje x )
		# cada segundo ( 0 - X )  se divide al maximo del numero maximo de segundos
		# si es menor a 1 sera 1
		# ( n ) / ( maxf( S, 1.0 ) )

		# modo 20 seg
		# 2.0 / maxf( 20, 1.0 ) = 2.0 / 20.0 = 0.1
		var X = float(u) / maxf(float(_seg), 1.0)

		# clicks ( o sea eje y )
		# cada click/s se divide al maximo del numero maximo de clicks
		# si es menor a 1 sera 1
		# ( n ) / ( maxf( C, 1.0 ) )

		# modo 20 seg 
		# numero X (clicks/s)
		# ( 10 ) / maxf( 20, 1.0 ) = 10.0 / 20.0 = 0.5
		var Y = float(_x["CPS"][u]) / maxf(float(_n), 1.0)

		# cada repeticionse guarda las coordenadas XY en un vector2
		# ( entonces seria ([x,y],[x,y],[x,y],[x,y],[x,y],[...]) )
		_vector2["coordenadas"][u] = Vector2(X, Y)

	# guarda las coordenadas de los segmetos normalizados en el diccionario.
	for u in range(_Y.size()):
		_vector2["segmentoY"][u] = _Y[u]

	for u in range(_X.size()):
		_vector2["segmentoX"][u] = _X[u]

	return _vector2


# logica para la creacion de listas para los segmetos
func _metodos_de_divicion_segmentos(
_c = 0 # cantidad
):
	# 0 metodo robar metodo
	# 1 metodo un segmento
	# 2 metodo dos segmentos
	# 3 metodo tres segmentos
	# 4 metodo cuatro segmentos
	# 5 metodo cinco segmentos
	var _x = 1 # metodo
	var _list = {} # listado de coordenadas
	# si cantidad esta de 1 - 10
	if _c < 10:
		# si la cantidad es mayor a 3
		if _c > 3:
			if _c % 4 == 0:
				_x = 4
			elif not _c % 3 == 0:
				@warning_ignore("integer_division")
				# modo sera igual a la divicion de la cantidad si _c % 1
				# de lo contrario 0
				_x = _c / 2 if _c % 1 else 0
			else:
				_x = 3
		else:
			# modo es igual a cantidad
			_x = _c
	else:
		# si no es multiplo de 3
		if not _c % 3 == 0:
			# _c es multiplo de 5 es 5, si no 4
			_x = 5 if _c % 5 == 0 else 4
		# entonces es multiplo de 3
		else:
			# _c es multiplo de 5 es 5, si no 3
			_x = 5 if _c % 5 == 0 else 3

# formar las listas
	match _x:
		# si metodo es 0 se restara 1 en la cantidad y se volvera a mirar
		# el metodo, despues se colocara 0 1 y se quita el primer numero
		# cuando vuelve a mirar y se fuciona
		# list [ 0, 1, ((listado - el primer valor) + 1 cada index)]
		0:
			var _c2 = _metodos_de_divicion_segmentos(_c-1)
			# se suma +1 porque al agregar valores antes el tamaño como no es
			# 0-x es de 1-x o sea ya tiene un numero de mas pero falta el otro
			for i in (_c2.size() + 1):
				# se coloca el 0 y el 1
				if i == 0:
					_list[i] = 0
					continue
				elif i == 1:
					_list[i] = 1
					continue
				# se resta uno porque el tiene un desfase, (la suma del 1) y no se suma 2 porque
				# pues el primer valor ( index 0 ) es 0 y no vale la pena. y se suma 1
				# porque se agrego el 1 asi que todos se suman 1, porque como es unas coordenadas
				# [ 0, 2, 2 ] no puede ser [ 0, 1, 2, 2 ] porque seria lo mismo, entonces seria
				# [ 0, 1+1, 2+1, 2+1 ]
				_list[i] = _c2[ i - 1 ] + 1

		# si es uno pues solo puede existir esto teoricamente
		1:
			_list = [0,1]

		# los demas metodos
		_:
			for i in range(_x + 1):
				_list[i] = int(float(_c) * i /_x)
	return _list


# func para decir como se define o inicia una linea
# ademas de decirle que dibuje
func _datos_linea(
_x, # crear linea o dibujar
_y, # la linea como tal
# desde la poscion 0.0 del padre se mueve a esa coordenada, el 0 del padre es su centro practicamente
# de su plano cartesiano ps 
_z = Vector2.ZERO # coordenadas
):
	# representa la linea
	var line_x = _y

	if _x == 0:
		# parametros necesarios antes de colocar el punto
		# el color por determinado
		line_x.default_color = Colors[Color_Line2D_Is]

		# se coloca en la posicion 0.0 del padre
		line_x.position = Vector2.ZERO

		# su escala sera ( 1, 1 )
		line_x.scale = Vector2.ONE

		# se limpia la linea
		line_x.clear_points()

		# grosor de la linea
		line_x.width = 1.6

		# bordes suaves activado
		line_x.antialiased = true

		# union redondeada
		line_x.joint_mode = Line2D.LINE_JOINT_ROUND
		
		# inicia o finaliza redondeo
		line_x.begin_cap_mode = Line2D.LINE_CAP_ROUND
		line_x.end_cap_mode = Line2D.LINE_CAP_ROUND
	else:
		# dibuja la linea con las coordenadas
		# mas exactamente las de un punto
		line_x.add_point(_z)


# se dedica a:
# mandar a crear los nodos segmentos
# crea las coordenadas exactas y manda a linea adibujarlas
# ademas dependiendo _p puede crear los puntos y ademas depues de mandar a crear los nodos
# de segmento los posiciona en su lugar especifico dependiendo cuantos sean etc
# y actualiza los richs de esos segmentos con los del diccionario dado
func _dibujar_grafica(
_vector2, # simplemente es para un diccionario. ( ver _grafica_logica_matematica() )
_linea, # nodo que significa la linea
_p = 1 # si habran puntos en la grafica ( 0 no, 1 si )
) -> void:
	# se guardan las coordenadas 
	var _coordenadas = _vector2["coordenadas"]
	var _segmento_x = _vector2["segmentoX"]
	var _segmento_y = _vector2["segmentoY"]

	# crear los segmentos.
	_crear_segmentos_dinamicos(_segmento_x.size(),_segmento_y.size())

	# prepara la linea
	_datos_linea(0, _linea)

	# se calcula la posicion exacta donde la linea estara
	for u in _coordenadas:
		# se hagara una coordenada para formularla
		var _coordenada = _coordenadas[u]

	# hace la conversion de las coordenadas
		var _posicion = Vector2(
			(
				_coordenada.x * tamaño_panel) - mitad, # conversion x
			mitad - (_coordenada.y * tamaño_panel) # conversion y
		)

		# se manda a dibujar la linea(s)
		_datos_linea(1, _linea, _posicion)

		# crear puntos
		if _p == 1:
			# crea un nodo Polygon2D nuevo
			var _punto = Polygon2D.new()

			# radio del circulo
			var _radio = 6.0

			# Array de coordenadas de vectices
			var _vertices = PackedVector2Array()
			var _numero_de_vertices := 32.0

			# se crean las coordenadas del circulo por trigonometria y radianes
			for i in _numero_de_vertices:
				var _angulo = (TAU * i) / _numero_de_vertices
				_vertices.append(
					Vector2(
					cos(_angulo), # coordenada X
					sin(_angulo)) # coordenada y
					 * _radio # se multiplica el vector2 completo (X,Y)
					)

			# se hace que el poligono sea el Array anterior
			_punto.polygon = _vertices

			# se selecciona el color
			_punto.color = Colors[Color_Point_Is]

			# se coloca en la posicion ya normalizada
			_punto.position = _posicion

			# se hace que se pueda adaptar a la escala del panel
			# aunque sea negativa y ademas se le da un limite de 0.001
			_punto.scale = Vector2(
				1.0 / maxf( absf(panel.scale.x), 0.001 ),
				1.0 / maxf( absf(panel.scale.y), 0.001 )
			)

			# se crea el nodo hijo
			panel.add_child(_punto)

	# ya con los segmentos hechos ( en el principio)
	# se posicionan en donde corresponde
	# segmento y ( CLICK )
	for u in range(_segmento_y.size()):
		# nombre del segmento y
		var _seg_y = panel.get_node("EJE Y/" + str(u))
		# coordenada normalizada ( 0-1 )
		var _valor = float(_segmento_y[u])
		_seg_y.position.x = (
				( (_valor * ancho_real) - mitad_x) / escala_x
		)

	# segemnto x ( SEG )
	for u in range(_segmento_x.size()):
		# nombre del segmento x
		var _seg_x = panel.get_node("EJE X/" + str(u))
		# coordenada normalizada ( 0-1 )
		var _valor = float(_segmento_x[u])
		_seg_x.position.y = (
				(mitad_y - (_valor * alto_real) ) / escala_y
		)

	# actualizar los richs de los segmentos con los datos ya calculados
	# de _grafica_logica_matematica
	_actualizar_richs_segmentos(_vector2)


# manda a hacer los segmentos :D
func _crear_segmentos_dinamicos(
_cantidad_x, # cantidad segmentos x
_cantidad_y # cantidad segmentos y
):
	# datos importantes de los segmentos
	var _plantilla_x = eje_x.get_node("1")
	var _plantilla_y = eje_y.get_node("1")

	# la logica de verdad
	_logica_de_los_segmentos(eje_x,_cantidad_x,_plantilla_x)
	_logica_de_los_segmentos(eje_y,_cantidad_y,_plantilla_y)


func _logica_de_los_segmentos(
_eje, # usa el nodo eje x o eje y
_cantidad, # Array del diccinario normalizado
_plantilla # nodo base el cual se duplicara ( por algo es plantilla)
):
	# ( limpia lo que dejo la grafica anterior )
	# hace las vueltas con cada hijo
	for _hijo in _eje.get_children():
		# si el hijo en su nombre es valido un entero y no es de nombre "1"
		if _hijo.name.is_valid_int() and _hijo.name != "1":
			_eje.remove_child(_hijo) # se borra 
			_hijo.free() # se libera
		# si el nombre del hijo empieza con "o_" y el nombre del hijo es distinto a "o_1"
		elif _hijo.name.begins_with("o_") and _hijo.name != "o_1":
			_eje.remove_child(_hijo) # se borra 
			_hijo.free() # se libera

	# se hace la vuelta a los datos que sea de 1-x en vez de 0-x
	for i in range(_cantidad + 1):
		# si eje no tiene el nodo (i)
		if not _eje.has_node(str(i)):
			# se duplica el nodo ( se hace un nodo igual al que es la plantilla)
			var _nuevo = _plantilla.duplicate()
			# cambia el nombre
			_nuevo.name = str(i)
			# lo añade de hijo
			_eje.add_child(_nuevo)

	# hace las vueltas con cada hijo
	for _hijo in _eje.get_children():
		# si el nombre del hijo es un entero valido
		if _hijo.name.is_valid_int():
			# si el nombre del hijo al pasarlo a int es menor o igual a _cantidad
			# sera true, de lo contrario false
			_hijo.visible = int(_hijo.name) <= _cantidad


# encargado de la creacion de los demas richs y la actualizacion
# y ubica los richs en los segmentos creados
func _actualizar_richs_segmentos(
_vector2 # diccionario ya reformado y eso
):
	# variables del diccionario
	var _segmento_x = _vector2["segmentoX"]
	var _segmento_y = _vector2["segmentoY"]
	var _valores_x = _vector2["valoresX"]
	var _valores_y = _vector2["valoresY"]

	# datos importantes para los segmentos y las etiquetas ( richs )
	var _plantilla_y = eje_y.get_node("o_1")
	var _plantilla_x = eje_x.get_node("o_1")

	# si el hijo de los ejes es distinto a "o_1" se borra
	# ( ideal para tener solo una copia y para quitar los otros segmentos
	# de graficas anteriores )
	for _hijo in eje_y.get_children():
		if _hijo.name.begins_with("o_") and _hijo.name != "o_1":
			eje_y.remove_child(_hijo) # borrar
			_hijo.free() # libera

	for _hijo in eje_x.get_children():
		if _hijo.name.begins_with("o_") and _hijo.name != "o_1":
			eje_x.remove_child(_hijo) # borrar
			_hijo.free() # libera

	# rich de segmentos de Y ( click )
	_creacion_rich(_segmento_y,_plantilla_y,eje_y,_valores_y,0)

	# rich de segmento de X ( seg )
	_creacion_rich(_segmento_x,_plantilla_x,eje_x,_valores_x,1)

	# crea 2 vueltas para cada eje
	for _eje in [eje_x, eje_y]:
		# accede a los hijos del eje
		for _hijo in _eje.get_children():
			# si el hijo en su nombre no es un entero continua
			if not _hijo.name.is_valid_int():
				continue
			
			# devuelve el nodo si lo encontro de lo contrario null
			var _label = _eje.get_node_or_null("o_" + _hijo.name)
			# el hijo sera visible si se cumple lo que se dice
			# si es distinto a null y el label este visible
			# ( si uno es falso sera igual a false, si todos son 
			# verdaderos sera verdad (true) )
			_hijo.visible = _label != null and _label.visible


# logica/ plantilla de creacion de los textos de los
# segmentos de x y
func _creacion_rich(
_segmento, # valor del dic normalizado
_plantilla, # hijo original que van a copiar xd
_eje, # nodo que sera el padre
_valores, # valor del dic no normalizado
_x_y # ( 1 es x, 0 es y )
):
	for u in range(_segmento.size()):
		# crea nombre de etiqueta
		var _nombre = "o_" + str(u)
		var _rich # representacion de los richs

		# si es el original que sea igual a la plantilla
		if _nombre == "o_1":
			_rich = _plantilla
		# de lo contrario el rich sera igual a la duplicacion de la plantilla
		# le coloca el nombre que tendra y lo añade de hijo
		else:
			_rich = _plantilla.duplicate()
			_rich.name = _nombre
			_eje.add_child(_rich)

		# le coloca el texto al nuevo rich y le coloca la posicion ( y o x )
		# la visibilidad sera visible
		var _valor = float(_segmento[u])
		_rich.text = str(_valores[u])
		if _x_y == 0:
			_rich.position.x = ((_valor * ancho_real) - mitad_x) / escala_x - 4.0
		else:
			_rich.position.y = (mitad_y - (_valor * alto_real)) / escala_y - 5.0
		_rich.visible = true


# func para eliminar los puntos de la grafica
# para mostrar otra grafica :D
func _limpiar_poligonos():
	# cada vuelta el _hijo sera
	# apuntando a algun hijo del panel
	for _hijo in panel.get_children():
		# si ese hijo es tipo Polygon2D
		if _hijo is Polygon2D:
			# ese hijo se borra o se libera.
			_hijo.queue_free()


# func para verificar si se le dio click izquierdo
# y mandar los datos a _si_label_esta_visible
func _presionar_label(
event: InputEvent, # ni lo explicare :/, aver.
nombre: int, # numero de jugador
node = Label # label el cual le precionaste o no
) -> void:
	# click izquierdo
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		# si esta precionado
		if event.pressed:
			_si_label_esta_visible(nombre,1,node)
		# si no esta precionado
		else:
			_si_label_esta_visible(nombre,0,node)


# func para ocultar las lineas y los puntos de las graficas
# ( solo se enfoca una solamente y las otras se ponen opacas )
func _si_label_esta_visible(
_num, # numero de jugador de label que le diste click
_si = 1, # si esta precionado o no ( 0/1 == false/true )
_node = Label # label del que le diste click
):
# dependiendo de el _num se asigna a cada variable los datos
# que seran utilizados para desaparecerlos despues.

# basicamente los 3 grupos ancontinuacion al baserse por el num
# lleguan a la misma secuencia, solo cambia a que array le dicen:

# num 1: 1 2 3
# num 2: 0 2 3
# num 3: 0 1 3
# num 4: 0 1 2
 
# varibles de lineas
	var _x = lineas_Array[1] if _num < 2 else lineas_Array[0]
	var _y = lineas_Array[2] if _num < 3 else lineas_Array[1]
	var _z = lineas_Array[3] if _num < 4 else lineas_Array[2]

# variables de labels
	var _a = labels_Array[1] if _num < 2 else labels_Array[0]
	var _b = labels_Array[2] if _num < 3 else labels_Array[1]
	var _c = labels_Array[3] if _num < 4 else labels_Array[2]

# variables de colores de los puntos
	var _d = colors_Array[1] if _num < 2 else colors_Array[0]
	var _e = colors_Array[2] if _num < 3 else colors_Array[1]
	var _f = colors_Array[3] if _num < 4 else colors_Array[2]

# listado de variables
	var _abecedario_Array := [ _x, _y, _z, _a, _b, _c, _d, _e, _f ]

# escoje la variable que representa ( representante )
	var _w

# para continuar la logica se debe de cumplir la condicion de
# " si el texto del nodo es distinto a ("") " continuara, ya que
# si no se cumple significara q ese nodo ( que es un label )
# no esta presente en ese modo ( si estas en el modo 3, obviamente 
# no se cumplira si le das al nodo 4 que esta vacio )
	if _node.text != "":
		# el _abecedario_Array.size() son los elementos que asignamos anteriormente
		for i in (_abecedario_Array.size()):
			# cada vez que se haga una "vuelta", obviamente i aumenta
			# pero justo despues se asigna a la variable _w un valor
			# del Array _abecedario_Array
			_w = _abecedario_Array[i]

# si _w es distinto a ser un color
# ( entonces es una linea o un label )
			if !(_w is Color):
				# el _si es "esta precionado"
				# opacar el alpha ( 0.24 )
				# normalizar el alpha. ( 1 )
				_w.modulate.a = 0.24 if _w.visible and _si == 1 else 1.0

# si _w es color ( entonces este elif sera para los puntos de las graficas)
			elif _w is Color:
				# se daran vueltas y cada vez el _hijo
				# sera asignado aun hijo del panel
				for _hijo in panel.get_children():
					# si ese _hijo es de tipo Polygon2D y si tiene el mismo color que _w
					if _hijo is Polygon2D and _hijo.color == _w:
							# opacar el alpha ( 0.24 )
							# normalizar el alpha. ( 1 )
							_hijo.modulate.a = 0.24 if _si == 1 else 1.0
