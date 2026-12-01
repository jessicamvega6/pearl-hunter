class_name ControlAction
extends RefCounted
## One thing the player asked the squid to do. Touch and the keyboard both
## turn their input into these, so the rest of the game never reads raw input.

enum Kind {
	MOVE_BY,      ## touch: move vertically by `amount` pixels (negative is up)
	MOVE_AXIS,    ## keyboard: keep moving in direction `amount` (-1 up, 0 stop, 1 down)
	BOOST_START,
	BOOST_END,
	DEFEND,
}

var kind: Kind
var amount: float


func _init(action_kind: Kind, action_amount: float = 0.0) -> void:
	kind = action_kind
	amount = action_amount


static func move_by(dy: float) -> ControlAction:
	return ControlAction.new(Kind.MOVE_BY, dy)


static func move_axis(axis: int) -> ControlAction:
	return ControlAction.new(Kind.MOVE_AXIS, axis)


static func boost_start() -> ControlAction:
	return ControlAction.new(Kind.BOOST_START)


static func boost_end() -> ControlAction:
	return ControlAction.new(Kind.BOOST_END)


static func defend() -> ControlAction:
	return ControlAction.new(Kind.DEFEND)
