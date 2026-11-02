class_name UI
extends RefCounted


static func enfocar_al_pasar(raiz: Node) -> void:
	for boton: BaseButton in raiz.find_children("*", "BaseButton", true, false):
		if not boton.mouse_entered.is_connected(boton.grab_focus):
			boton.mouse_entered.connect(boton.grab_focus)
			boton.pressed.connect(Sonido.efecto.bind("clic"))


static func marcar_unico(contenedor: Node, indice: int) -> void:
	for i in contenedor.get_child_count():
		var boton := contenedor.get_child(i) as BaseButton
		boton.set_pressed_no_signal(i == indice)
