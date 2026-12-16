extends GutTest


func test_optional_services_are_offline() -> void:
	assert_eq(PlatformServices.ads.show_rewarded("test"), ERR_UNAVAILABLE)
	assert_eq(PlatformServices.push.register_device(), ERR_UNAVAILABLE)
	assert_eq(PlatformServices.integrity.verify("test"), ERR_UNAVAILABLE)


func test_all_local_adapters_work_without_accounts_or_network() -> void:
	assert_eq(PlatformServices.auth.sign_in(), ERR_UNAVAILABLE)
	assert_eq(PlatformServices.billing.purchase("test"), ERR_UNAVAILABLE)
	var payload := {"offline": true}
	assert_eq(PlatformServices.backend.request(&"test", payload), ERR_UNAVAILABLE)
	PlatformServices.analytics.track(&"test", payload)
	assert_eq(payload, {"offline": true})
