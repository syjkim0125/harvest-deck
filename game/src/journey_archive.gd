extends RefCounted
## Archive the exact save the player agreed to replace. No deletion/overwrite.
## An interrupted opening leaves the original active slot intact.
static func archive_if_unchanged(path: String, expected: String) -> String:
	if expected.is_empty() or not FileAccess.file_exists(path):
		return ""
	if FileAccess.get_sha256(path) != expected:
		return ""
	var stem := path + ".archive-" + str(int(Time.get_unix_time_from_system())) + "-" + str(Time.get_ticks_usec())
	var backup := stem
	var serial := 0
	while FileAccess.file_exists(backup):
		serial += 1
		backup = stem + "-" + str(serial)
	# Rename within the same directory; fail closed if storage is unavailable.
	if DirAccess.rename_absolute(path,backup) != OK:
		return ""
	if FileAccess.get_sha256(backup) != expected:
		if not FileAccess.file_exists(path):
			DirAccess.rename_absolute(backup,path)
		return ""
	return backup

static func rollback(path: String, backup: String) -> bool:
	if backup.is_empty() or FileAccess.file_exists(path) or not FileAccess.file_exists(backup):
		return false
	return DirAccess.rename_absolute(backup,path) == OK
