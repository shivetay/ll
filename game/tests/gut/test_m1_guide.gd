extends GutTest

const Guide = preload("res://ui/art/guide.gd")
const Card = preload("res://ui/art/action_card.gd")
var guide: Guide
var locale: String


func before_each() -> void:
	locale = TranslationServer.get_locale()
	guide = Guide.new()
	add_child_autofree(guide)


func after_each() -> void:
	TranslationServer.set_locale(locale)


func test_pages_are_localized_and_clock_is_neutral() -> void:
	for lang in ["pl", "en"]:
		TranslationServer.set_locale(lang)
		await get_tree().process_frame
		for index in 10:
			assert_eq(guide.page, index)
			var labels: Array[String] = []
			for node in guide._body.get_children():
				if node is Label:
					labels.append(node.text)
					assert_false(node.text.begins_with("ART_"), node.text)
					assert_true(guide._body.get_rect().encloses(node.get_rect()), node.text)
			if index == 2:
				assert_eq(labels.size(), 5)
				assert_true(labels.has("01:08"))
				assert_true(labels.has(tr("ART_LEFT")))
			if index == 4:
				var count := 0
				for child in guide._body.get_children():
					if child is Card:
						count += 1
				assert_eq(count, 8)
			guide._next.pressed.emit()
		assert_eq(guide.page, 0)
		guide._prev.pressed.emit()
		assert_eq(guide.page, 9)
		guide._prev.pressed.emit()
		assert_eq(guide.page, 8)
		assert_eq(guide._actors.size(), 12)
		guide._next.pressed.emit()
		guide._next.pressed.emit()


func test_navigation_fits_safe_area_and_back_closes_guide() -> void:
	var safe := Rect2(24, 0, 520, 320)
	guide.layout_in(safe, 1.0)
	var end := 0.0
	for button: Button in [guide._back, guide._prev, guide._next]:
		var box: Rect2 = guide.sheet.get_transform() * button.get_rect()
		assert_true(safe.encloses(box))
		assert_gte(box.size.y, 48.0)
		assert_gte(box.position.x - end, 8.0)
		end = box.end.x
	watch_signals(guide)
	guide.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_signal_emit_count(guide, "closed", 1)
