module storage;

import io, std.stdio, std.string, std.file, std.json;
import msg, exec, env;
import std.format : FormatException;

class Storage {

    private {
        immutable string _path;
        string _sshAddress;
        string _sshRoot;
        bool _hasLoaded;
        string[string] _repoDescrCache; // key: repoName, val: descr
    }

    this() {
        _path = format("%s/.%s.storage", homeDir(), Env.name);
    }

private:
    bool validate() const {
        if (!execIsValidAddr(this._sshAddress)) {
            writefln("Error[?]: address '%s' failed to validate.", this._sshAddress);
            return false;
        }
        if (!execIsValidDir(this._sshAddress, this._sshRoot)) {
            writefln("Error[?]: root dir '%s' does not exist.", this._sshRoot);
            return false;
        }
        return true;
    }

public:

    // setters

    void setAddr(string addr) {
        this._sshAddress = addr;
    }

    void setRoot(string rootDir) {
        this._sshRoot = rootDir;
    }

    void setDescr(string repoName, string descr) {
        _repoDescrCache[repoName] = descr;
    }

    // getters

    string getDescr(string repoName) {
        if (repoName in _repoDescrCache)
            return _repoDescrCache[repoName];
        return null;
    }

    string getPath() const {
        return this._path;
    }

    string getAddr() const {
        return this._sshAddress;
    }

    string getRoot() const {
        return this._sshRoot;
    }

    bool getHasLoaded() const {
        return this._hasLoaded;
    }

    // other

    void rmDescr(string repoName) {
        _repoDescrCache[repoName] = null;
    }

    void clearDescr() {
        _repoDescrCache.clear();
    }

    bool save() {
        JSONValue jj = ["_addr": _sshAddress, "_root": _sshRoot];
        foreach (string repo, string descr; _repoDescrCache) {
            jj.object[repo] = JSONValue(descr);
        }
        string str = jj.toString(JSONOptions.escapeNonAsciiChars);
        File f = File(_path, "w");
        f.write(str);
        return true;
    }

    bool load() {
        if (!exists(_path)) {
            msgErr(ErrKind.StorageNotFound);
            return false;
        }

        File file = File(_path, "r");

        string content;
        while (!file.eof()) {
            content ~= strip(file.readln());
        }

        JSONValue jj = parseJSON(content);

        _sshAddress = jj["_addr"].str;
        _sshRoot = jj["_root"].str;

        foreach (string key, JSONValue val; jj) {
            if (key.indexOf(".git") == -1)
                continue;
            _repoDescrCache[key] = val.str();
        }

        _hasLoaded = true;

        return true;
    }

}
