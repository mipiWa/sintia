extends CanvasLayer

@export_multiline var objective := ""

func _ready() -> void:
	$PanelContainer/Label.text = objective
