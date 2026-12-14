extends CenterContainer


func _ready() -> void:
	var result := ProfileService.initialize()
	if result != OK:
		$Content/Status.text = "BOOT_ERROR"
		push_error("Profile initialization: %s" % error_string(result))
	elif SaveService.recovered:
		$Content/Status.text = "BOOT_RECOVERED"
	else:
		$Content/Status.text = "BOOT_READY"
	EventBus.boot_finished.emit(result)
