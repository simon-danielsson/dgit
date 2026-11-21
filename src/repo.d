module repo;

import std.stdio;
import std.string;
import utils, ui;
import std.datetime.date : Date, DateTime;

class RepoList {
    private {
        Repo[int] _repos; // associative array
    }

    this(string[] repoPaths) {
        int id = 0;
        foreach (string p; repoPaths) {
            if (p.length < 1)
                continue;
            this._repos[id++] = new Repo(p);
        }
    }

public:
    void print() {
        write(color("underline"));
        writefln("%-6s%-20s%-42s", "Id", "Name", "Path");
        write(color("reset"));
        foreach (int id, Repo r; this._repos) {
            writefln("%-6s%-10s", format("%-4d│", id), r.formatRow());
        }
    }

}

class Repo {
    private {
        immutable string _name;
        immutable string _pathRemote; /// path to repo root on remote
        immutable string _readmeContent; /// can be null
        immutable DateTime _dateLatestCommit;
    }

    /// takes an id from caller, as well as a path to the repos root on remote
    this(string pathRemote) {
        string name = pathRemote.splitLast('/');
        if (name.endsWith(".git") != 0)
            name = name[0 .. $ - 4];

        this._name = name;
        this._pathRemote = pathRemote;
        this._readmeContent = null;
        this._dateLatestCommit = DateTime(2018, 1, 1, 10, 30, 0);
    }

public:
    string formatRow() {
        return format("%-20s%s", this._name, this._pathRemote);
    }

}
