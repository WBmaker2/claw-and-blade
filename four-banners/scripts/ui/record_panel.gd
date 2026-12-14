class_name RecordPanel
extends Control

## Local play-log panel. Opened from the title screen and the pause menu.
## Shows a copyable summary; never shown during active play.

signal closed

var _participant_edit: LineEdit
var _new_button: Button
var _summary_edit: TextEdit
var _status_label: Label
var _copy_button: Button
var _clear_button: Button
var _close_button: Button
var _clear_armed := false
var _built := false


func _ready() -> void:
	UI.full_rect(self)
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build()


func _build() -> void:
	if _built:
		return
	_built = true
	mouse_filter = Control.MOUSE_FILTER_STOP

	var overlay := ColorRect.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.04, 0.03, 0.02, 0.76)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)

	var panel := Panel.new()
	panel.position = Vector2(220, 40)
	panel.size = Vector2(840, 640)
	panel.add_theme_stylebox_override("panel", _panel_style())
	add_child(panel)

	var title := UI.label("플레이 기록", 32, UI.CREAM, true)
	title.position = Vector2(28, 14)
	title.size = Vector2(420, 44)
	panel.add_child(title)

	var privacy := UI.label("이 기기에만 저장 · 서버로 보내지 않아요 · 실명 대신 참가자 번호를 적어 주세요", 14, UI.MUTED, false)
	privacy.position = Vector2(28, 56)
	privacy.size = Vector2(784, 22)
	panel.add_child(privacy)

	var who := UI.label("참가자 번호", 19, UI.CREAM, true)
	who.position = Vector2(28, 92)
	who.size = Vector2(128, 40)
	who.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	panel.add_child(who)

	_participant_edit = LineEdit.new()
	_participant_edit.position = Vector2(154, 88)
	_participant_edit.size = Vector2(368, 44)
	_participant_edit.max_length = 24
	_participant_edit.placeholder_text = "예: P1 (실명 금지)"
	_participant_edit.add_theme_font_override("font", UI.regular())
	_participant_edit.add_theme_font_size_override("font_size", UI.s(19))
	_participant_edit.add_theme_color_override("font_color", UI.INK)
	_participant_edit.add_theme_color_override("font_placeholder_color", Color(UI.INK, 0.45))
	_participant_edit.add_theme_color_override("caret_color", UI.INK)
	_participant_edit.add_theme_color_override("selection_color", Color(UI.GOLD, 0.65))
	_participant_edit.add_theme_stylebox_override("normal", _edit_style(false))
	_participant_edit.add_theme_stylebox_override("focus", _edit_style(true))
	_participant_edit.add_theme_stylebox_override("read_only", _edit_style(false))
	_participant_edit.text_submitted.connect(func(_text: String): _commit_participant())
	_participant_edit.focus_exited.connect(_commit_participant)
	panel.add_child(_participant_edit)

	_new_button = UI.button("새 참가자 기록 시작", false)
	_new_button.position = Vector2(534, 86)
	_new_button.custom_minimum_size = Vector2(278, 48)
	_new_button.size = Vector2(278, 48)
	_new_button.add_theme_font_size_override("font_size", UI.s(17))
	_new_button.pressed.connect(_on_new_participant)
	panel.add_child(_new_button)

	_summary_edit = TextEdit.new()
	_summary_edit.position = Vector2(28, 148)
	_summary_edit.size = Vector2(784, 372)
	_summary_edit.editable = false
	_summary_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_summary_edit.caret_blink = false
	_summary_edit.context_menu_enabled = true
	_summary_edit.add_theme_font_override("font", UI.regular())
	_summary_edit.add_theme_font_size_override("font_size", UI.s(14))
	_summary_edit.add_theme_color_override("font_color", UI.INK)
	_summary_edit.add_theme_color_override("font_readonly_color", UI.INK)
	_summary_edit.add_theme_color_override("font_selected_color", UI.CREAM)
	_summary_edit.add_theme_color_override("selection_color", Color(UI.GOLD_DARK, 0.85))
	_summary_edit.add_theme_stylebox_override("normal", _summary_style(false))
	_summary_edit.add_theme_stylebox_override("read_only", _summary_style(false))
	_summary_edit.add_theme_stylebox_override("focus", _summary_style(true))
	panel.add_child(_summary_edit)

	_copy_button = UI.button("요약 복사", true)
	_copy_button.position = Vector2(118, 534)
	_copy_button.custom_minimum_size = Vector2(190, 52)
	_copy_button.size = Vector2(190, 52)
	_copy_button.pressed.connect(_on_copy)
	panel.add_child(_copy_button)

	_clear_button = UI.button("기록 모두 지우기", false)
	_clear_button.position = Vector2(324, 534)
	_clear_button.custom_minimum_size = Vector2(232, 52)
	_clear_button.size = Vector2(232, 52)
	_clear_button.add_theme_font_size_override("font_size", UI.s(19))
	_clear_button.pressed.connect(_on_clear)
	panel.add_child(_clear_button)

	_close_button = UI.button("닫기", false)
	_close_button.position = Vector2(572, 534)
	_close_button.custom_minimum_size = Vector2(150, 52)
	_close_button.size = Vector2(150, 52)
	_close_button.pressed.connect(close_panel)
	panel.add_child(_close_button)

	_status_label = UI.label("기록은 이 기기에만 저장돼요. 서버로 보내지 않아요.", 15, UI.MUTED, false, 784, HORIZONTAL_ALIGNMENT_CENTER)
	_status_label.position = Vector2(28, 598)
	_status_label.size = Vector2(784, 24)
	panel.add_child(_status_label)


func _panel_style() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = UI.WOOD
	box.set_corner_radius_all(16)
	box.set_border_width_all(3)
	box.border_color = UI.GOLD
	box.shadow_color = Color(0, 0, 0, 0.45)
	box.shadow_size = 10
	box.shadow_offset = Vector2(0, 6)
	return box


func _edit_style(focused: bool) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color("#F3E7CD")
	box.set_corner_radius_all(8)
	box.set_border_width_all(2 if focused else 1)
	box.border_color = UI.GOLD_LIGHT if focused else UI.GOLD_DARK
	box.content_margin_left = 12
	box.content_margin_right = 12
	box.content_margin_top = 6
	box.content_margin_bottom = 6
	return box


func _summary_style(focused: bool) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color("#F3E7CD")
	box.set_corner_radius_all(8)
	box.set_border_width_all(2 if focused else 1)
	box.border_color = UI.GOLD_LIGHT if focused else UI.GOLD_DARK
	box.content_margin_left = 14
	box.content_margin_right = 14
	box.content_margin_top = 12
	box.content_margin_bottom = 12
	return box


# ---------------------------------------------------------------- actions

func open() -> void:
	if not _built:
		_build()
	_clear_armed = false
	_clear_button.text = "기록 모두 지우기"
	_status_label.text = "기록은 이 기기에만 저장돼요. 서버로 보내지 않아요."
	visible = true
	process_mode = Node.PROCESS_MODE_ALWAYS
	move_to_front()
	_refresh()
	if _close_button != null:
		_close_button.grab_focus()


func close_panel() -> void:
	if not visible:
		return
	_commit_participant()
	Audio.play_sfx("click")
	visible = false
	closed.emit()


func _refresh() -> void:
	var participant := PlayLog.active_participant()
	_participant_edit.text = participant
	_summary_edit.text = PlayLog.summary_text()
	_summary_edit.set_caret_line(0)
	_summary_edit.scroll_vertical = 0
	var in_run := PlayLog.is_active_run()
	_new_button.disabled = in_run
	if in_run:
		_status_label.text = "측량 중에는 참가자 번호만 바꿀 수 있어요. 새 참가자는 측량을 마친 뒤 시작하세요."


func _commit_participant() -> void:
	if _participant_edit == null:
		return
	var typed := _participant_edit.text.strip_edges()
	if typed == PlayLog.active_participant():
		return
	if typed.is_empty() and not PlayLog.has_active_session():
		return
	PlayLog.set_participant(typed)
	# If the field was cleared, PlayLog restores the automatic P# label.
	_participant_edit.text = PlayLog.active_participant()
	_summary_edit.text = PlayLog.summary_text()
	_summary_edit.set_caret_line(0)
	_summary_edit.scroll_vertical = 0


func _on_new_participant() -> void:
	if PlayLog.is_active_run():
		_status_label.text = "측량 중에는 새 참가자를 시작할 수 없어요. 측량을 마치거나 처음으로 돌아간 뒤 시작하세요."
		return
	_commit_participant()
	PlayLog.force_new_pending_session("")
	_refresh()
	_status_label.text = "새 참가자를 준비했어요. 번호를 고치고 측량을 시작하세요."
	Audio.play_sfx("click")
	_participant_edit.grab_focus()
	_participant_edit.select_all()


func _on_copy() -> void:
	_commit_participant()
	var copied := false
	if PlayLog.copy_summary():
		copied = true
	if copied:
		_status_label.text = "요약을 클립보드에 복사했어요. 안 되면 위 내용을 직접 선택해 복사하세요."
	else:
		_status_label.text = "자동 복사가 안 돼요. 위 내용을 직접 선택해 복사하세요."
	Audio.play_sfx("click" if copied else "fail")


func _on_clear() -> void:
	_commit_participant()
	Audio.play_sfx("click")
	if not _clear_armed:
		_clear_armed = true
		_clear_button.text = "정말 지울까요? 한 번 더"
		_status_label.text = "한 번 더 누르면 이 기기의 기록이 모두 지워져요."
		return
	_clear_armed = false
	_clear_button.text = "기록 모두 지우기"
	PlayLog.clear_all()
	_refresh()
	_status_label.text = "기록을 모두 지웠어요. 다음 측량부터 새로 기록됩니다."
	Audio.play_sfx("remove")


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close_panel()
