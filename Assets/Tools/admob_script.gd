extends Node2D

## ESTE SCRIPT SE DEDICA A:
## INICIAR EL ADMOB ADEMAS DE SER LA LOGICA DE MOSTRAR BANNER Y
## CARGAR Y MOSTRAR LOS INTERSTICIALES ADEMAS DE PODER CARGAR MAS
## DE UN INTERSTICIAL 

# variable que dicen como son los anuncios
# ademas de poder guardar el anuncio interticial
var _ad_view: AdView
# lista de ads intersticiales
var _interstitial_ads := {}
# cargadores
var _interstitial_loaders := {}
# cargando
var _interstitial_loading := {}
# cargar anuncios ( pendiente )
var _interstitial_pendiente := false
var _interstitial_ID_actual := ""

# para iniciar el MobileAds
var _ads_initialized := false

var _initialization_listener := OnInitializationCompleteListener.new()

# inicia MobileAds
func _enter_tree() -> void:
	_initialization_listener.on_initialization_complete = _on_ads_initialized
	MobileAds.initialize(_initialization_listener)

# verificar si MobileAds se inicio correctamente
# y si por si las moscas se activa forzamente
# y carga los interticiales posibles
func _on_ads_initialized(_status) -> void:
	print("AdMob TERMINÓ de inicializar")
	_ads_initialized = true
	CargaIntersticiales._carga_intersticiales()


## logica de banner
# prepara,crea y carga el anuncio tipo banner (en este caso el banner se ubica en arriba
# y sus medidas se adaptan)
func _crear_banner(_banner_ID):
	# si no a iniciado el admob
	if not _ads_initialized:
		print("AdMob todavía no está inicializado")
		return

	if _ad_view:
		return

	var ad_size = AdSize.new(320,50) # tamaño anuncio
	# tamaño vista es igual a un nuevo tamaño vista
	# que contiene el ID, el tamaño y la posicion ( arriba )
	_ad_view = AdView.new(
		_banner_ID,
		ad_size,
		AdPosition.TOP
	)

	# hace una solicitud y despues lo carga
	var ad_request = AdRequest.new()
	_ad_view.load_ad(ad_request)


## simplemente la logica de intersticial:
# carga el interticial 
func _cargar_intersticial(_interstitial_ID) -> void:
	if not _ads_initialized:
		print("AdMob todavía no está inicializado")
		return

	# si tiene el ID en loading lo devuelve sino da false o si lo tiene cargado
	# ( evita cargar simultaneamente un anuncio )
	# ( evita cargar un anuncio ya cargado )
	if _interstitial_loading.get(_interstitial_ID, false) or _interstitial_ads.has(_interstitial_ID):
		return

	# guarda el ID como true en el diccionario
	_interstitial_loading[_interstitial_ID] = true

	# crear el cargador y lo guarda en el dic
	var loader = InterstitialAdLoader.new()
	_interstitial_loaders[_interstitial_ID] = loader

	# crea un solicitud 
	var ad_request = AdRequest.new()
	# crea el call back
	var callback = InterstitialAdLoadCallback.new()

	# asignacion de func anonima al evento on_ad_loaded
	callback.on_ad_loaded = func(ad: InterstitialAd):
		#print("Intersticial cargado " + str(_interstitial_ID))
		# el anuncio no esta cargadose
		_interstitial_loading[_interstitial_ID] = false
		# guardar el anuncio cargado
		_interstitial_ads[_interstitial_ID] = ad
		# elimina el elemento ID
		_interstitial_loaders.erase(_interstitial_ID)

		# si interticial pendiente y interticial id actual es igual a ID
		if _interstitial_pendiente and _interstitial_ID_actual == _interstitial_ID:
			# ya no estara pendiente
			_interstitial_pendiente = false
			# se muestra el ID
			mostrar_intersticial(_interstitial_ID_actual)

	# si da error
	callback.on_ad_failed_to_load = func(error):
		print("Error cargando intersticial: ", error)
		# el anuncio no esta cargadose
		_interstitial_loading[_interstitial_ID] = false
		# elimina el elemento ID
		_interstitial_loaders.erase(_interstitial_ID)

	# carga el interticial 
	# ID, solicitud, callback
	loader.load(_interstitial_ID, ad_request, callback)


## se dedica a mostrar el intersticial
# mostrar el anuncio ademas si no cargo lo manda a cargar y lo
# pone pendiente
func mostrar_intersticial(
_interstitial_ID # ID 
) -> void:
	print("Intentando mostrar intersticial")
	# si admob no se a iniciado entonces se sale
	if not _ads_initialized:
		print("AdMob todavía no está inicializado")
		return

	# si el ad tiene el ID
	if _interstitial_ads.has(_interstitial_ID):
		# anuncio es igual a este mismo
		var anuncio = _interstitial_ads[_interstitial_ID]
		# elimina el elemento ID
		_interstitial_ads.erase(_interstitial_ID)

		# muestra el anuncio
		anuncio.show()

		# se carga el ID para la proxima
		_cargar_intersticial(_interstitial_ID)

	# si el ad no tiene el ID
	else:
		print("El intersticial todavía no está cargado")
		# hay un anuncio pendiente
		_interstitial_pendiente = true
		# anuncio actual ( ID )
		_interstitial_ID_actual = _interstitial_ID

		# si si loading no tiene ID, si no false
		if not _interstitial_loading.get(_interstitial_ID, false):
			# carga el anuncio para la proxima
			_cargar_intersticial(_interstitial_ID)
