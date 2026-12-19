module dulse_core.file.archive;

import dulse_core.file.path;
import std.exception : enforce;
import std.file : _read = read;
import std.zip;

class Archive
{
	ZipArchive _handle;

	this(Path path) @trusted
	{
		enforce(path.is_exsist);
		enforce(path.is_file);
		this._handle = new ZipArchive(_read(path.path));
		return;
	}

	@property ZipArchive handle() pure nothrow @nogc @safe
	{
		return this._handle;
	}

	@property size_t size()
	{
		return this.size_compressed;
	}

	@property ArchiveMember[string] directory() pure nothrow @nogc @safe
	{
		return this._handle.directory;
	}

	@property string[] name() pure nothrow @safe
	{
		return this._handle.directory.keys;
	}

	@property auto by_name() pure nothrow @nogc @safe
	{
		return this._handle.directory.byKey;
	}

	@property ArchiveMember[] member() pure nothrow @safe
	{
		return this._handle.directory.values;
	}

	@property auto by_member() pure nothrow @nogc @safe
	{
		return this._handle.directory.byValue;
	}

	@property bool is_opened() pure nothrow @nogc @safe
	{
		return this._handle !is null;
	}

	ubyte[] expand(ArchiveMember am)
	{
		return this._handle.expand(am);
	}

	ubyte[] read(Path path)
	{
		if (this._handle.directory[path.path].expandedData.length == 0)
		{
			return this._handle.expand(this._handle.directory[path.path]);
		}
		return this._handle.directory[path.path].expandedData;
	}

protected:
	size_t size_compressed()
	{
		scope size_t sum_size = 0;
		foreach (name, am; _handle.directory)
		{
			sum_size += am.compressedSize;
		}
		return sum_size;
	}

	size_t size_expanded()
	{
		scope size_t sum_size = 0;
		foreach (name, am; _handle.directory)
		{
			sum_size += am.expandedSize;
		}
		return sum_size;
	}
}
