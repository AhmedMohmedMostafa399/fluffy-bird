extends CanvasLayer

signal restart



func _on_retry_pressed() -> void:
	restart.emit()
