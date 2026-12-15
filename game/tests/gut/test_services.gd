extends GutTest


func test_optional_services_are_offline() -> void:
	assert_eq(PlatformServices.ads.show_rewarded("test"), ERR_UNAVAILABLE)
	assert_eq(PlatformServices.push.register_device(), ERR_UNAVAILABLE)
	assert_eq(PlatformServices.integrity.verify("test"), ERR_UNAVAILABLE)
