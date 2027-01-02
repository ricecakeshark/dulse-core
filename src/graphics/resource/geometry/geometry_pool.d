module dulse_core.graphics.resource.geometry.geometry_pool;

import dulse_core.graphics.resource.geometry;

interface IGeometryPool
{
	@property size_t count() const pure nothrow @nogc @safe;
	GeometryBinding get_binding(uint);
}

class GeometryPool(V, I = uint) : IGeometryPool
{
	alias G = GfxGeometry!(V, I);
	G[] geometry_list;

	@property override size_t count() const pure nothrow @nogc @safe
	{
		return this.geometry_list.length;
	}

	override GeometryBinding get_binding(uint index)
	{
		return this.geometry_list[index].get_binding();
	}

	ref G get(uint index)
	{
		return this.geometry_list[index];
	}

	uint add(G geometry)
	{
		this.geometry_list ~= geometry;
		return cast(uint) this.geometry_list.length - 1u;
	}

}
