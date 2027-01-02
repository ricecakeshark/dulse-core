module dulse_core.graphics.resource.model.mesh;

import dulse_core.graphics.resource.model;

struct GfxMesh
{
	GfxPrimitive[] primitive_list;
	alias primitive = primitive_list;
}
