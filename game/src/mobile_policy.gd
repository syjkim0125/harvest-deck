extends RefCounted
## Mobile performance policy. Preserve image quality and simulation time.
## Only a conservative presentation cap is applied; no device-brand allowlist.
const MOBILE_FPS := 60

static func target_fps(mobile: bool, current: int) -> int:
	if not mobile:
		return current
	return MOBILE_FPS if current <= 0 else mini(current,MOBILE_FPS)

static func web_mobile_hint() -> bool:
	if not OS.has_feature("web"):
		return false
	# Return a string, not a JS object or an unvalidated numeric value.
	var hint: Variant = JavaScriptBridge.eval("(function(){const n=navigator;const coarse=matchMedia('(pointer: coarse)').matches;return ((n.userAgentData&&n.userAgentData.mobile===true)||(/Android|iPhone|iPad|iPod/i.test(n.userAgent))||(coarse&&n.maxTouchPoints>0&&Math.min(screen.width,screen.height)<=1100))?'mobile':'desktop';})()",true)
	return hint == "mobile"

static func apply() -> bool:
	var mobile := OS.has_feature("mobile") or web_mobile_hint()
	Engine.max_fps = target_fps(mobile,Engine.max_fps)
	return mobile
