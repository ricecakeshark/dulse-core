module dulse_core.io.archive.archive;

import dulse_core.io.filesystem.path;
import std.array : assocArray;
import std.algorithm : canFind, filter, startsWith;
import std.exception : enforce;
import std.file : exists, file_read = read, isFile;
import std.path : extension;
import std.string : assumeUTF;
import std.zip;

class Archive
{
	ZipArchive _handle;
	string _path;

	this(string path) @trusted
	{
		enforce(path.exists);
		enforce(path.isFile);
		this._path = path;
		this._handle = new ZipArchive(file_read(path));
		return;
	}

	this(Path path) @trusted
	{
		enforce(path.is_exsist);
		enforce(path.is_file);
		this._path = path;
		this._handle = new ZipArchive(file_read(path.path));
		return;
	}

	@property ZipArchive handle() pure nothrow @nogc @safe
	{
		return this._handle;
	}

	@property uint count() pure nothrow @nogc @safe
	{
		return this._handle.totalEntries;
	}

	@property size_t size() pure nothrow @nogc @safe
	{
		return this.size_compressed;
	}

	@property bool is_zip64() pure nothrow @nogc @safe
	{
		return this._handle.isZip64;
	}

	@property string comment() pure nothrow @nogc @safe
	{
		return this._handle.comment;
	}

	@property ArchiveMember[string] directory() pure nothrow @nogc @safe
	{
		return this._handle.directory;
	}

	auto files(string partial_path, string[] extensions...) pure nothrow @safe
	{
		return this._handle
			.directory
			.byValue
			.filter!(file => file.name.startsWith(partial_path))
			.filter!(file => extensions.length == 0
					|| extensions.canFind(file.name.extension));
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

	bool contain(scope string path) pure nothrow @nogc @safe
	{
		return (path in this._handle.directory) !is null;
	}

	ArchiveMember opIndex(string path) pure nothrow @nogc @safe
	in (path in this._handle.directory)
	{
		return this._handle.directory[path];
	}

	ArchiveMember opIndex(Path path) pure nothrow @nogc @safe
	in (path.path in this._handle.directory)
	{
		return this._handle.directory[path.path];
	}

	ubyte[] read(string path)
	{
		return this._read(path);
	}

	ubyte[] read(Path path)
	{
		return this._read(path.path);
	}

	char[] read_text(string path)
	{
		return this._read(path).assumeUTF();
	}

	void add(ArchiveMember am)
	{
		this._handle.addMember(am);
		return;
	}

	typeof(this) build()
	{
		import std.file : write;

		void[] built_data = this._handle.build();
		write(this._path, built_data);
		return this;
	}

protected:
	size_t size_compressed() pure nothrow @nogc @safe
	{
		scope size_t sum_size = 0;
		foreach (name, am; _handle.directory)
		{
			sum_size += am.compressedSize;
		}
		return sum_size;
	}

	size_t size_expanded() pure nothrow @nogc @safe
	{
		scope size_t sum_size = 0;
		foreach (name, am; _handle.directory)
		{
			sum_size += am.expandedSize;
		}
		return sum_size;
	}

	ubyte[] expand(ArchiveMember am)
	{
		return this._handle.expand(am);
	}

	ubyte[] _read(string path)
	{
		enforce(this.contain(path), "cannot read path '" ~ path ~ "'");
		if (this._handle.directory[path].expandedData.length == 0)
		{
			return this._handle.expand(this._handle.directory[path]);
		}
		return this._handle.directory[path].expandedData;
	}
}
