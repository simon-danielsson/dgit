module args;

class Args {
    import core.runtime, std.stdio, std.typecons;

    private {
        int _cursor;
        string[] _args;
        int _argsLength;
    }

    this() {
        _cursor = 0;
        _args = Runtime.args();
        _argsLength = cast(int) _args.length;

    }

    public string current() {
        if (argsAreLeft(0))
            return _args[_cursor];

        return null;
    }

    public string[] remaining() {
        if (argsAreLeft(1))
            return _args[_cursor + 1 .. $];
        return null;
    }

    public string next() {
        if (argsAreLeft(1)) {
            _cursor += 1;
            return _args[_cursor];
        }
        return null;
    }

    private string next_peek() {
        if (argsAreLeft(1)) {
            return _args[_cursor + 1];
        }
        return null;
    }

    public bool argsAreLeft(int offset = 1) {
        return _cursor + offset < _argsLength;
    }

    public bool argsProvided() {
        return argsAreLeft();
    }

}
