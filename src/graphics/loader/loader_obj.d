module dulse_core.graphics.loader.loader_obj;

import dulse_core.core;
import dulse_core.io.filesystem;
import dulse_core.graphics;
import dulse_core.math;

import std.algorithm : startsWith;
import std.array : split;
import std.format : formattedRead;
import std.exception : enforce;
import std.typecons : Nullable;
import core.stdcpp.type_traits;

struct TempVertex
{
	Vec3[] pos_list;
	Vec3[] normal_list;
	Vec2[] uv_list;
	alias pos = pos_list;
	alias normal = normal_list;
	alias uv = uv_list;
}

void load_obj(V = VertexTex)(
	FileHandler file,
	out GfxModel model,
	GeometryStore geometry_store,
)
{
	alias G = GfxGeometry!(V, uint);
	scope string buf;
	scope TempVertex temp_vert;
	scope G temp_geometry;

	foreach (line; file.handle_substance.byLine())
	{
		if (line.startsWith("o "))
		{
			flush_geometry(model, geometry_store, temp_geometry);
		}
		else if (line.startsWith("v "))
		{
			scope Vec3 temp_pos;
			line.formattedRead!"%s %f %f %f"(
				buf,
				temp_pos.data[0],
				temp_pos.data[1],
				temp_pos.data[2]);
			temp_vert.pos_list ~= temp_pos;
			continue;
		}
		else if (line.startsWith("vn "))
		{
			scope Vec3 temp_normal;
			line.formattedRead!"%s %f %f %f"(
				buf,
				temp_normal.data[0],
				temp_normal.data[1],
				temp_normal.data[2],
			);
			temp_vert.normal_list ~= temp_normal;
			continue;
		}
		else if (line.startsWith("vt "))
		{
			scope Vec2 temp_uv;
			line.formattedRead!"%s %f %f"(
				buf,
				temp_uv.data[0],
				temp_uv.data[1],
			);
			temp_vert.uv_list ~= temp_uv;
			continue;
		}
		else if (line.startsWith("f "))
		{
			scope V[] face_vertices;

			foreach (element; line.split()[1 .. $])
			{
				scope V temp_vertex;
				temp_vertex = V.init;

				scope int v, v_uv, v_n;
				element.formattedRead!"%d/%d/%d"(v, v_uv, v_n);
				enforce(v >= 1 && v - 1 < temp_vert.pos_list.length);
				enforce(v_uv >= 1 && v_uv - 1 < temp_vert.uv_list.length);
				enforce(v_n >= 1 && v_n - 1 < temp_vert.normal_list.length);

				temp_vertex.pos = temp_vert.pos_list[v - 1];
				temp_vertex.normal = temp_vert.normal_list[v_n - 1];
				temp_vertex.uv = temp_vert.uv_list[v_uv - 1];

				face_vertices ~= temp_vertex;
			}

			if (face_vertices.length == 3)
			{
				temp_geometry.indices ~= create_index_triangle(temp_geometry.vertices.length);
				temp_geometry.vertices ~= face_vertices;
			}
			else if (face_vertices.length == 4)
			{
				temp_geometry.indices ~= create_index_rectangle(temp_geometry.vertices.length);
				temp_geometry.vertices ~= face_vertices;
			}
			else
			{
				enforce(false, "");
			}
			continue;
		}

	}

	flush_geometry(model, geometry_store, temp_geometry);

}

void flush_geometry(G : GfxGeometry!(V, I), V, I)(
	ref GfxModel model, ref GeometryStore geoemtry_store,
	ref G temp_geometry,
)
{
	if (temp_geometry.is_empty)
	{
		return;
	}
	model.mesh ~= GfxMesh(
		[GfxPrimitive(
			geoemtry_store.add!G(temp_geometry)
		)]
	);

	temp_geometry = G.init;
	return;
}

uint[3] create_index_triangle(size_t index)
{
	return [
		0u + cast(uint) index, 1u + cast(uint) index, 2u + cast(uint) index,
	];
}

uint[6] create_index_rectangle(size_t index)
{
	return [
		0u + cast(uint) index, 1u + cast(uint) index, 2u + cast(uint) index,
		2u + cast(uint) index, 3u + cast(uint) index, 0u + cast(uint) index,
	];
}
