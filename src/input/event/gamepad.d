module dulse_core.input.event.gamepad;

import dulse_core.input.device;
import dulse_core.math.linalg.vector;
import std.sumtype;

struct GamepadEvent
{
	// GamepadID
	SumType!(
		GamepadButtonEvent,
		GamepadAxisEvent,
	) data;
}

struct GamepadButtonEvent
{
	GamepadButton type;
	bool pressed;
}

struct GamepadAxisEvent
{
	GamepadAxis type;
	Vec1 value;
}
