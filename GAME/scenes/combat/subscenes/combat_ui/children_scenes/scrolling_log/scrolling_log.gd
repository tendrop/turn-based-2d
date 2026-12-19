extends PanelContainer
class_name ScrollingLog


const MAX_MESSAGES: int = 30


func _ready() -> void:
	SignalManager.on_cycle_count_changed.connect(_on_cycle_count_changed)
	SignalManager.do_print_message_to_log.connect(_do_print_message_to_log)
	%RichTextLabel.text = ">> Interdiction initiated. Happy hacking, Reclaimer 2828." + "\n"


func _on_cycle_count_changed(my_cycle: int) -> void:
	_do_print_message_to_log(
		"** BEGIN CYCLE %d **" % my_cycle,
		Statics.MSG_TYPE.INFO
	)


func _do_print_message_to_log(new_msg: String, msg_type: Statics.MSG_TYPE) -> void:
	match msg_type:
		Statics.MSG_TYPE.ERROR:
			%RichTextLabel.push_color(Statics.ColorDict[Statics.COLORS.YELLOW])
		_:
			%RichTextLabel.push_color(Statics.ColorDict[Statics.COLORS.GRAY_33])

	%RichTextLabel.append_text(">> " + new_msg + "\n")
	%RichTextLabel.pop()
	if %RichTextLabel.get_paragraph_count() > MAX_MESSAGES:
		%RichTextLabel.remove_paragraph(0)
