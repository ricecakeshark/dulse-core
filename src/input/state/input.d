module dulse_core.input.state.input;

import dulse_core.input.state;
import std.typecons;

//alias InputState = SumType!(KeyboardState, MouseState, GamepadState);
alias InputState = Tuple!(
	KeyboardState, "keyboard",
	MouseState, "mouse",
	GamepadState, "gamepad",
);
