module dulse_core.io.filesystem.path;

import std.array : array, split;
import std.exception : enforce;
import std.file;
import std.path;

struct Path
{
	string _path;

	this(string path) pure nothrow @nogc @safe
	in (path.isValidPath)
	{

		this._path = path;
		return;
	}

	invariant
	{
		assert(this._path.isValidPath);
	}

	@property string path() return scope pure nothrow @nogc @safe
	{
		return this._path;
	}

	alias ext = extension;

	@property string extention() const pure nothrow @nogc @safe
	{
		return extension(this._path);
	}

	@property Path absolute() @safe
	{
		return Path(asAbsolutePath(this._path).array);
	}

	@property string base() nothrow @nogc @safe
	{
		return baseName(this._path);
	}

	@property string dir() nothrow @nogc @safe
	{
		return dirName(this._path);
	}

	@property string drive() nothrow @nogc @safe
	{
		return driveName(this._path);
	}

	@property Path normalized() pure nothrow @safe
	{
		return Path(asNormalizedPath(this._path).array);
	}

	@property bool is_exsist() @safe
	{
		return this._path.exists();
	}

	@property bool is_file() @safe
	{
		return this._path.isFile();
	}

	@property bool is_dir() @safe
	{
		return this._path.isDir();
	}

	@property bool is_link() @safe
	{
		return this._path.isSymlink();
	}

	@property bool is_absolute() const pure nothrow @nogc @safe
	{
		return isAbsolute(this._path);
	}

	@property bool is_relative() const pure nothrow @nogc @safe
	{
		return !isAbsolute(this._path);
	}

	typeof(this) opBinary(string op : "~")(typeof(this) rhs) pure nothrow @nogc @safe
	{
		return chain(this, rhs);
	}

	alias path this;

}

Path chain(in Path lhs, in Path rhs) pure nothrow @safe
{
	return Path(chainPath(lhs._path, rhs._path).array);
}
