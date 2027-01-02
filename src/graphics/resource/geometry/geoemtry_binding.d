module dulse_core.graphics.resource.geometry.geometry_binding;

struct GeometryBinding
{
	const(void)[] vertex_data;
	const(void)[] index_data;

	size_t stride_vertex;
	size_t count_vertex;
	size_t stride_index;
	size_t count_index;

	size_t size()
	{
		return stride_vertex * count_vertex + stride_index * count_index;
	}
}
