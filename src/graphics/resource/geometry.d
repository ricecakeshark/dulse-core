module dulse_core.graphics.resource.geometry;

import dulse_core.graphics.resource;
import dulse_core.math.linalg.vector;

import std.array : Appender;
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

GeometryBinding get_binding(G : GfxGeometry!(V, I,), V, I)(G geometry)
{
	return GeometryBinding(
		cast(const(void)[]) geometry._vertex_list,
		cast(const(void)[]) geometry._index_list,
		V.sizeof,
		geometry._vertex_list.length,
		I.sizeof,
		geometry._index_list.length,
	);
}

struct GfxGeometry(V, I)
{
	V[] _vertex_list;
	I[] _index_list;

	this(V[] vertex_list, I[] index_list) pure nothrow @nogc @safe
	{
		this._vertex_list = vertex_list;
		this._index_list = index_list;
		return;
	}
	// property
	// size
	@property size_t size() const pure nothrow @nogc @safe
	{
		return this.size_vertex + this.size_index;
	}

	@property size_t size_vertex() const pure nothrow @nogc @safe
	{
		return V.sizeof * this._vertex_list.length;
	}

	@property size_t size_index() const pure nothrow @nogc @safe
	{
		return I.sizeof * this._index_list.length;
	}
	// count
	@property size_t count_vertex() const pure nothrow @nogc @safe
	{
		return this._vertex_list.length;
	}

	@property size_t count_index() const pure nothrow @nogc @safe
	{
		return this._index_list.length;
	}
	// offset
	@property size_t offset_vertex() const pure nothrow @nogc @safe
	{
		return 0;
	}

	@property size_t offset_index() const pure nothrow @nogc @safe
	{
		return this.size_vertex;
	}
	// stride
	@property size_t stride_vertex() const pure nothrow @nogc @safe
	{
		return V.sizeof;
	}

	@property size_t stride_index() const pure nothrow @nogc @safe
	{
		return I.sizeof;
	}
	// reference data
	@property ref V[] vertices() pure nothrow @nogc @safe
	{
		return this._vertex_list;
	}

	@property ref I[] indices() pure nothrow @nogc @safe
	{
		return this._index_list;
	}
	// state of them
	@property bool is_empty() const pure nothrow @nogc @safe
	{
		return (this.size_vertex == 0 && this.size_index == 0) ? true : false;
	}

	GfxGeometry!(V, I) opAssign(GfxGeometry!(V, I) geometry) pure nothrow @nogc @safe
	{
		this._vertex_list = geometry._vertex_list;
		this._index_list = geometry._index_list;
		return geometry;
	}

	ref typeof(this) set(V, I)(V[] vertices, I[] indices) pure nothrow @nogc @safe
	{
		this._vertex_list = vertices;
		this._index_list = indices;
		return this;
	}

	ref typeof(this) resize(size_t size_vertex, size_t size_index) pure nothrow @safe
	{
		this._vertex_list.length = size_vertex;
		this._index_list.length = size_index;
		return this;
	}
}
// GfxGeometry(V, I)[] funcition
// size
size_t size(G : GfxGeometry!(V, I), V, I)(G[] geometry_list...) pure nothrow @nogc @safe
{
	return geometry_list
		.map!(geometry => geometry.size)
		.sum();
}

size_t size_vertex(G : GfxGeometry!(V, I), V, I)(G[] geometry_list...) pure nothrow @nogc @safe
{
	return geometry_list
		.map!(geometry => geometry.size_vertex)
		.sum();
}

size_t size_index(G : GfxGeometry!(V, I), V, I)(G[] geometry_list...) pure nothrow @nogc @safe
{
	return geometry_list
		.map!(geometry => geometry.size_index)
		.sum();
}
// count
size_t count_vertex(G : GfxGeometry!(V, I), V, I)(G[] geometry_list...) pure nothrow @nogc @safe
{
	return geometry_list
		.map!(geometry => geometry.count_vertex)
		.sum();
}

size_t count_index(G : GfxGeometry!(V, I), V, I)(G[] geometry_list...) pure nothrow @nogc @safe
{
	return geometry_list
		.map!(geometry => geometry.count_index)
		.sum();
}
// offset
size_t offset_vertex(G : GfxGeometry!(V, I), V, I)(G[] geometry_list...) pure nothrow @nogc @safe
{
	return 0;
}

size_t offset_index(G : GfxGeometry!(V, I), V, I)(G[] geometry_list...) pure nothrow @nogc @safe
{
	return geometry_list.size_vertex;
}

unittest
{
	import dulse_core : Vector, ColorF;

	auto geometry = GfxGeometry!(Vector!(3), uint)([], []);
	assert(__traits(isPOD, typeof(geometry)));

	assert(size(geometry, geometry, geometry) == 0u);
}
