extends AudioStreamPlayer

## Opcjonalny plik dźwiękowy tła pokoju/nocy (.ogg/.wav/.mp3) do ustawienia w Inspektorze.
@export var ambient_stream: AudioStream


func _ready() -> void:
	if stream == null and ambient_stream != null:
		stream = ambient_stream
	if stream != null and "loop" in stream:
		stream.set("loop", true)
	finished.connect(_on_finished)
	if autoplay and stream != null and not playing:
		play()


func _on_finished() -> void:
	if autoplay and stream != null:
		play()
