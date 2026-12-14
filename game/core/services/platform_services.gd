extends Node

## Kontrakty adapterów. Domyślne implementacje działają bez sieci i SDK.
class Billing:
	func purchase(_product_id: String) -> Error:
		return ERR_UNAVAILABLE


class Ads:
	func show_rewarded(_placement: String) -> Error:
		return ERR_UNAVAILABLE


class Analytics:
	func track(_event: StringName, _fields: Dictionary) -> void:
		pass


class Auth:
	func sign_in() -> Error:
		return ERR_UNAVAILABLE


class Backend:
	func request(_operation: StringName, _payload: Dictionary) -> Error:
		return ERR_UNAVAILABLE


class Push:
	func register_device() -> Error:
		return ERR_UNAVAILABLE


class Integrity:
	func verify(_nonce: String) -> Error:
		return ERR_UNAVAILABLE


var billing: Billing = Billing.new()
var ads: Ads = Ads.new()
var analytics: Analytics = Analytics.new()
var auth: Auth = Auth.new()
var backend: Backend = Backend.new()
var push: Push = Push.new()
var integrity: Integrity = Integrity.new()
