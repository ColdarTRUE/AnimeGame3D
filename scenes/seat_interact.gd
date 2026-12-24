extends Area3D

@export var prompt_text: String = "Usiądź"
@export var stand_prompt_text: String = "Wstań"
@export var seat_point_path: NodePath = "../SeatPoint_North"
var _player_in_range: Node = null
var _seat_point: Node3D = null


func _ready() -> void:
	_seat_point = get_node_or_null(seat_point_path) as Node3D
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node3D) -> void:
	if body.has_method("enter_seat"):
		_player_in_range = body


func _on_body_exited(body: Node3D) -> void:
	if body == _player_in_range:
		_player_in_range = null


func _unhandled_input(event: InputEvent) -> void:
	if _player_in_range == null or _seat_point == null:
		return
	if _player_in_range.is_sitting or _player_in_range.is_sit_transitioning:
		return
	if event.is_action_pressed("interact") and not event.is_echo():
		_player_in_range.enter_seat(self, _seat_point.global_transform)
		get_viewport().set_input_as_handled()
			
func interact(player: Node = null) -> void:
	var target: Node = player if player != null else _player_in_range
	if target == null or _seat_point == null:
		return
	if target.is_sitting:
		target.exit_seat()
	else:
		target.enter_seat(self, _seat_point.global_transform)
