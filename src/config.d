module config;

import io, std.stdio, std.string, std.file, msg, exec, env;
import std.format : FormatException;

class Config {

    private {
        immutable string _RESET_CONF;
        string _path;
        string _sshAddress;
        string _sshRoot;
    }

    this() {
        _path = format("%s/.%s.storage", homeDir(), Env.name);
        _RESET_CONF = format("run command '", Env.name, " config' to reset.");
    }

private:
    bool validate() {
        bool addrValid = true;
        bool rootValid = true;
        if (!execIsValidAddr(this._sshAddress)) {
            msgErr("address '", this._sshAddress, "' failed to validate - ", this._RESET_CONF);
            addrValid = false;
        }
        if (!execIsValidDir(this._sshAddress, this._sshRoot)) {
            msgErr("directory '", this._sshRoot, "' does not exist - ", this._RESET_CONF);
            rootValid = false;
        }
        return (addrValid && rootValid);
    }

public:

    string getPath() {
        return this._path;
    }

    void setAddr(string addr) {
        this._sshAddress = addr;
    }

    string getAddr() {
        return this._sshAddress;
    }

    void setRoot(string rootDir) {
        this._sshRoot = rootDir;
    }

    string getRoot() {
        return this._sshRoot;
    }

    bool saveFile() {
        File f = File(this._path, "w");
        f.writefln("%s|%s", this._sshAddress, this._sshRoot);
        return true;
    }

    bool loadFile() {
        File f = File(this._path, "r");
        string a, b;
        try {
            f.readf!"%s|%s"(a, b);
        } catch (FormatException) {
            msgErr(
                "storage file is empty or malformed - ", this._RESET_CONF);
            return false;
        }

        this._sshAddress = a.strip();
        this._sshRoot = b.strip();
        return validate();
    }

    override string toString() {
        return format("<addr: '%s'> <root: '%s'>", this._sshAddress,
            this._sshRoot);

    }

}
