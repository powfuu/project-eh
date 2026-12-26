extends AudioStreamPlayer


func _ready() -> void:
	var track: AudioStreamWAV = stream as AudioStreamWAV
	if track == null or track.get_length() <= 0.0:
		return
	track.loop_end = roundi(track.get_length() * track.mix_rate)
	track.loop_mode = AudioStreamWAV.LOOP_FORWARD
	var target_volume: float = volume_linear
	volume_linear = 0.0
	play()
	create_tween().tween_property(self, "volume_linear", target_volume, 1.5)


func _exit_tree() -> void:
	stop()
