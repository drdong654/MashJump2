extends RefCounted

const PATH := "user://settings.cfg"
const DEFAULT_MUSIC_DB := -16.0


static func music_volume() -> float:
	var config := ConfigFile.new()
	if config.load(PATH) != OK:
		return DEFAULT_MUSIC_DB
	return clampf(float(config.get_value("audio", "music_db", DEFAULT_MUSIC_DB)), -40.0, -6.0)


static func save_music_volume(volume_db: float) -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "music_db", volume_db)
	config.save(PATH)
