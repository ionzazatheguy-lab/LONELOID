class_name VoiceComponent
extends AudioStreamPlayer

func say(clip: AudioStream) -> void:
	stop()
	
	
	if clip:
		stream = clip
		play()
