module dulse_core.graphics.resource.geometry.geometry_handle;

import dulse_core.graphics.resource.geometry;

struct GeometryHandle
{
	//uint pool_index;
	IGeometryPool pool;
	uint geometry_index;

	GeometryBinding get_binding()
	{
		return pool.get_binding(geometry_index);
	}
}
