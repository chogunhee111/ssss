extends ConfirmationDialog

signal confirmed_action(action_id)

var action_id := ""


func ask(confirm_title: String, message: String, next_action_id: String) -> void:
	action_id = next_action_id
	title = confirm_title
	dialog_text = message
	var confirmed_callback := Callable(self, "_on_confirmed")
	if not confirmed.is_connected(confirmed_callback):
		confirmed.connect(confirmed_callback)
	popup_centered(Vector2(420, 220))


func _on_confirmed() -> void:
	confirmed_action.emit(action_id)
