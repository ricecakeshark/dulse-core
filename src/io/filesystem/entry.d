module io.filesystem.entry;

import std.file : exists, isDir, isFile, FileException, getTimes;
import std.datetime.systime : SysTime;
import std.exception;

class Entry
{
	string _path;
	SysTime _time_accessed;
	SysTime _time_modified;

	@property bool exist() const nothrow @safe
	{
		return this._path.exists;
	}

	@property bool is_dir() const nothrow @safe
	{
		try
		{
			return this._path.isDir;
		}
		catch (Exception e)
		{
			return false;
		}
	}

	@property bool is_file() const nothrow @safe
	{
		try
		{
			return this._path.isFile;
		}
		catch (Exception e)
		{
			return false;
		}
	}

protected:
	void get_time() @safe
	{
		try
		{
			getTimes(
				this._path,
				this._time_accessed,
				this._time_modified,
			);
		}
		catch (FileException e)
		{
			import std.stdio : writefln;

			writefln!("Entry not exist. (%d)")(e.errno);
		}
		return;
	}
}
