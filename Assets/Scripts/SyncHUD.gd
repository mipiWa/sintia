extends CanvasLayer

# HUD do Modo Análise de Sincronia.
# Lista fragmentos revelados, mostra o texto do selecionado e dispara
# o flashback via grupo "sync_analysis".

@onready var fragment_list: ItemList = get_node_or_null("AnalysisPanel/FragmentList")
@onready var fragment_text: Label = get_node_or_null("AnalysisPanel/FragmentText")
@onready var flashback_btn: Button = get_node_or_null("AnalysisPanel/FlashbackButton")

var _current_fragment_id := ""

func _ready() -> void:
	if fragment_list:
		fragment_list.item_selected.connect(_on_fragment_selected)
	if flashback_btn:
		flashback_btn.pressed.connect(_on_flashback_pressed)

func show_fragments(fragments: Array) -> void:
	if not fragment_list:
		return
	fragment_list.clear()
	for fragment in fragments:
		if fragment.get("revealed", false):
			fragment_list.add_item("%s — %s" % [fragment.get("id", ""), fragment.get("emotion", "")])

func _on_fragment_selected(index: int) -> void:
	var item_text := fragment_list.get_item_text(index)
	_current_fragment_id = item_text.split(" — ")[0]
	fragment_text.text = ""
	var analysis := get_tree().get_first_node_in_group("sync_analysis")
	if analysis:
		for fragment in analysis.memory_fragments:
			if fragment.id == _current_fragment_id:
				fragment_text.text = fragment.get("text", "")
	if flashback_btn:
		flashback_btn.visible = true

func _on_flashback_pressed() -> void:
	if _current_fragment_id.is_empty():
		return
	if flashback_btn:
		flashback_btn.visible = false
	get_tree().call_group("sync_analysis", "start_flashback", _current_fragment_id)

func set_fragment_text(text: String) -> void:
	if fragment_text:
		fragment_text.text = text
