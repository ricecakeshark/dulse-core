module dulse_core.entity.system.system;

import dulse_core.entity;

interface IObjectSystem
{
	void initialize(ObjectManager) @safe;
	void finalize(ObjectManager) @safe;
	void process(ObjectManager) @safe;
}
