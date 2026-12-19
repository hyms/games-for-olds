extends Node
## Autoload: background music and sound effects with mute and volume controls.

const DEFAULT_BGM_VOLUME: float = 0.5
const DEFAULT_SFX_VOLUME: float = 0.7

var is_muted: bool = false
var bgm_volume: float = DEFAULT_BGM_VOLUME
var sfx_volume: float = DEFAULT_SFX_VOLUME

var _bgm_player: AudioStreamPlayer = null


func _ready() -> void:
	_bgm_player = get_node_or_null("BGMPlayer") as AudioStreamPlayer
	if _bgm_player == null:
		_bgm_player = AudioStreamPlayer.new()
		_bgm_player.name = "BGMPlayer"
		add_child(_bgm_player)
	apply_volume()


func set_bgm_volume(volume: float) -> void:
	bgm_volume = clampf(volume, 0.0, 1.0)
	apply_volume()


func set_sfx_volume(volume: float) -> void:
	sfx_volume = clampf(volume, 0.0, 1.0)


func set_muted(muted: bool) -> void:
	is_muted = muted
	apply_volume()


func play_bgm(stream: AudioStream, loop: bool = true) -> void:
	if is_muted or stream == null or _bgm_player == null:
		return
	_bgm_player.stream = stream
	_bgm_player.set("loop", loop)
	_bgm_player.play()


func stop_bgm() -> void:
	if _bgm_player != null:
		_bgm_player.stop()


func play_sfx(stream: AudioStream) -> void:
	if is_muted or stream == null:
		return
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = _linear_to_db(sfx_volume)
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()


func apply_volume() -> void:
	if _bgm_player != null:
		_bgm_player.volume_db = -80.0 if is_muted or bgm_volume <= 0.0 else _linear_to_db(bgm_volume)


func _linear_to_db(linear: float) -> float:
	if linear <= 0.0:
		return -80.0
	return linear_to_db(linear)
