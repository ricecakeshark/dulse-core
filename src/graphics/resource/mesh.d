module dulse_core.graphics.resource.mesh;

import dulse_core.graphics.resource;
import std.array : Appender, array;
import std.algorithm : map, sum;
import std.conv : text;

struct GfxMesh
{
	GfxPrimitive[] primitive_list;
	alias primitive = primitive_list;
}
