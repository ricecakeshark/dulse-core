module dulse_core.graphics.resource.node;

import dulse_core.math.linalg;

struct GfxNode
{
	string name;

	uint parent_index;
	uint mesh_index;

	Vec3 transform;
}
