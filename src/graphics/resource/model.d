module dulse_core.graphics.resource.model;

import dulse_core.graphics.resource;

alias Model = GfxModel;

struct GfxModel
{
	GfxNode[] node;
	GfxMesh[] mesh;
}
