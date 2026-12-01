extends RefCounted
# TranslationServer catalog: one stable key per caption; no text baked into artwork.
const SETTINGS := "user://title_settings.cfg"
const KEYS := ["OPENING_01","OPENING_02","OPENING_03","OPENING_04","OPENING_05","OPENING_06","OPENING_SKIP","OPENING_LANGUAGE","OPENING_LOADING","OPENING_ERROR"]
const KO := ["별들은 수많은 문명을 품고 있다.\n그곳에는 저마다의 역사와, 아직 끝나지 않은 이야기가 있다.","누군가는 왕국을 세우고, 누군가는 부를 좇는다.\n또 누군가는 그 누구의 깃발 아래에도 서지 않는다.","지도에 없는 행성.\n잊힌 문명의 흔적.\n아직 이름조차 얻지 못한 생명들.","수많은 만남과 이별 속에서,\n낯선 누군가는 동료가 되고, 작은 함선은 집이 된다.","이 은하에서 당신은 영웅일 필요도,\n정해진 운명을 따를 필요도 없다.\n어디로 향할지는 오직 당신의 선택이다.","자, 여행자여.\n당신의 이야기는 어디에서 시작되는가?","길게 눌러서 넘기기","한국어 / EN","불러오는 중…","여행을 시작할 수 없습니다."]
const EN := ["The stars are home to countless civilizations.\nEach has a history, and a story still unfolding.","Some build kingdoms. Others seek fortune.\nAnd some sail beneath no banner at all.","Uncharted worlds.\nRemnants of forgotten civilizations.\nLife yet to be named.","Through countless encounters and farewells,\nstrangers become companions, and a small ship becomes home.","You need not be a hero, nor follow a predetermined fate.\nWhere you go is yours to decide.","So, traveler…\nWhere does your story begin?","Hold to skip","EN / 한국어","Loading…","Unable to begin your journey."]
static var catalogs: Array[Translation] = []
static func install() -> void:
	if not catalogs.is_empty():
		return
	for code in ["en","ko"]:
		var t := Translation.new()
		t.locale = code
		var messages: Array = KO if code == "ko" else EN
		for i in range(KEYS.size()):
			t.add_message(KEYS[i],messages[i])
		TranslationServer.add_translation(t)
		catalogs.append(t)
static func saved_locale() -> String:
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS)
	var fallback := "ko" if OS.get_locale_language() == "ko" else "en"
	var value := str(cfg.get_value("language","locale",fallback))
	return "ko" if value.begins_with("ko") else "en"
static func select_locale(code: String, persist: bool = true) -> void:
	install()
	var chosen := "ko" if code == "ko" else "en"
	TranslationServer.set_locale(chosen)
	if persist:
		var cfg := ConfigFile.new()
		cfg.load(SETTINGS)
		cfg.set_value("language","locale",chosen)
		if cfg.save(SETTINGS) != OK:
			push_warning("Language preference could not be saved")
