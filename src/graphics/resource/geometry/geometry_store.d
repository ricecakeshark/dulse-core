module dulse_core.graphics.resource.geometry.geometry_store;

import dulse_core.graphics.resource.geometry;
import std.algorithm : map, sum;

class GeometryStore
{
	//IGeometryPool[] pool_list;
	//size_t[TypeInfo] index_map;
	IGeometryPool[TypeInfo] pool_map;

	size_t count()
	{
		return pool_map.byValue
			.map!(pool => pool.count)
			.sum();
	}

	GeometryBinding get_binding(GeometryHandle handle)
	{
		return handle.pool
			.get_binding(handle.geometry_index);
	}

	GeometryHandle add(G : GfxGeometry!(V, I), V, I)(G geometry)
	{
		alias Pool = GeometryPool!(V, I);
		Pool pool;
		if (auto _ref = typeid(Pool) in this.pool_map)
		{
			pool = cast(Pool)*_ref;
			assert(pool !is null);

			return GeometryHandle(
				*_ref, pool.add(geometry),
			);

		}
		else
		{
			pool = new Pool();
			pool_map[typeid(Pool)] = pool;
		}
		return GeometryHandle(pool, pool.add(geometry));
	}
}
