module config;

import io, std.stdio, std.string, std.file, msg, exec, env;
import std.format : FormatException;

class Config {

    private {
        string _path;
        string _sshAddress;
        string _sshRoot;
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

    // getters

    string getPath() const {
        return this._path;
    }

    string getAddr() const {
        return this._sshAddress;
    }

    string getRoot() const {
        return this._sshRoot;
    }

    // other

    bool saveFile() {
        try {
            File f = File(this._path, "w");
            f.writefln("%s|%s", this._sshAddress, this._sshRoot);
            msgInfo("new configuration was saved to ", this._path);
            return true;
        } catch (FileException) {
            msgErr(ErrKind.StorageFailedToWrite);
            return false;
        }
    }

    bool loadFile() {
        File f;
        try {
            f = File(this._path, "r");
        } catch (Exception) {
            msgErr(ErrKind.StorageNotFound);
            return false;
        }

        string a, b;
        try {
            f.readf!"%s|%s"(a, b);
        } catch (FormatException) {
            msgErr(ErrKind.StorageEmptyOrMalformed);
            return false;
        }

        this._sshAddress = a.strip();
        this._sshRoot = b.strip();
        return validate();
    }

    override string toString() const {
        return format("<addr: '%s'> <root: '%s'>", this._sshAddress,
            this._sshRoot);
    }

}
