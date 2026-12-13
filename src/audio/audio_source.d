module dulse_core.audio.audio_source;

import dulse_core.audio;
import std.datetime;

interface AudioSource
{
	void write_back(out AudioFragment);
}
