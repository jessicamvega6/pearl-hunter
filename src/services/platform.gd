class_name Platform
extends RefCounted
## What the device can do.


## Phones and tablets can vibrate; desktop browsers and computers can't.
static func supports_vibration() -> bool:
	return OS.has_feature("android") or OS.has_feature("ios") \
		or (OS.has_feature("web") and OS.has_feature("web_android"))


static func has_touch_screen() -> bool:
	return DisplayServer.is_touchscreen_available()


## A web browser on a phone or tablet (it can't lock the screen to landscape).
static func is_mobile_browser() -> bool:
	return OS.has_feature("web_android") or OS.has_feature("web_ios")
