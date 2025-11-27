extends HSlider

@export var audio_bus_name: String
var audio_bus_id
func _ready():
	audio_bus_id = AudioServer.get_bus_index(audio_bus_name)
	if audio_bus_id >= 0:
		# Initialize slider with current volume
		var current_db = AudioServer.get_bus_volume_db(audio_bus_id)
		value = db_to_linear(current_db)
		# Connect the signal if not already connected
		if not value_changed.is_connected(_on_value_changed):
			value_changed.connect(_on_value_changed)
	else:
		print("Warning: Audio bus '", audio_bus_name, "' not found!")

func _on_value_changed(value: float) -> void:
	if audio_bus_id >= 0:
		var db = linear_to_db(value)
		AudioServer.set_bus_volume_db(audio_bus_id, db)
