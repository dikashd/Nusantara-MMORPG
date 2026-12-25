class_name GameConfig
extends RefCounted
## URL backend dibaca dari Project Settings [mystic] di project.godot.
## Dev: http://localhost:8080 — Produksi: https://api.mystical-nusa.web.id
## Tidak ada secret apa pun di client; token login hanya di memori selama sesi.

static func api_base() -> String:
	return str(ProjectSettings.get_setting("mystic/api_base", "http://localhost:8080"))

static func ws_url() -> String:
	return str(ProjectSettings.get_setting("mystic/ws_url", "ws://localhost:8080/ws"))
