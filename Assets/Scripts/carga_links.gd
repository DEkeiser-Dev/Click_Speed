extends RichTextLabel

## ESTE SCRIPT SE DEDICA A:
## SIMPLEMENTE AL DAR CLICK EN EL RICH SE IRA AL LINK PROPORCIONADO
## Y PUES TE ABRE EL NAVEGADOR A ESE LINK
## ( ESTA EN EL TEXTO DEL RICH )

# iniciar el programa con algo del rich
func _ready():
	bbcode_enabled = true

# manda al sistema operativo en abrir el link
func _on_meta_clicked(meta: Variant) -> void:
	OS.shell_open(str(meta))
