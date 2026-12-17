extends CanvasLayer

@onready var fragment_list := get_node_or_null("AnalysisPanel/FragmentList")
@onready var fragment_text := get_node_or_null("AnalysisPanel/FragmentText")
@onready var flashback_btn := get_node_or_null("AnalysisPanel/FlashbackButton")

var _current_fragment_id: String = ""

func _ready() -> void:
	fragment_list.item_selected.connect(Callable(self, "_on_fragment_selected"))
	flashback_btn.pressed.connect(Callable(self, "_on_flashback_pressed"))

func show_fragments(fragments: Array) -> void:
	fragment_list.clear()
	for fragment in fragments:
		if fragment.revealed:
			fragment_list.add_item(fragment.id + " — " + fragment.emotion)

func _on_fragment_selected(index: int) -> void:
	var item_text: String = fragment_list.get_item_text(index)
	# Extrair ID do fragmento (antes do " — ")
	var parts: PackedStringArray = item_text.split(" — ")
	_current_fragment_id = parts[0]
	fragment_text.text = "Selecione para reencenar"
	flashback_btn.visible = true

func _on_flashback_pressed() -> void:
	if _current_fragment_id:
		flashback_btn.visible = false
		# Sinal para iniciar flashback (conectado externamente)
		get_tree().call_group("sync_analysis", "start_flashback", _current_fragment_id)
