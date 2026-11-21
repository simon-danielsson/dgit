module repo;

import std.stdio;
import std.string;
import utils, ui, exec;
import std.datetime.date : Date, DateTime;

class RepoList {
    private {
        Repo[int] _repos; // associative array
    }

    this(string[] repoPaths, string sshAddr) {
        int id = 0;
        foreach (string p; repoPaths) {
            if (p.length < 1)
                continue;
            this._repos[id++] = new Repo(p, sshAddr);
        }
    }

public:
    void print() {
        write(color("underline"));
        writefln("%-6s%-20s%-20s%-42s", "Id", "Name", "Last commit", "Path");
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
        immutable bool _noCommits;
    }

    /// takes an id from caller, as well as a path to the repos root on remote
    this(string pathRemote, string sshAddr) {
        string name = pathRemote.splitLast('/');
        if (name.endsWith(".git") != 0)
            name = name[0 .. $ - 4];

        this._name = name;
        this._pathRemote = pathRemote;

        // readme
        {
            string stdout;
            string[] args = [
                "git", "-C", this._pathRemote, "-p",
                "main:README.md"
            ];
            this._readmeContent = execSsh(sshAddr, args, stdout) ? stdout.strip() : null;
        }

        // date of last commit
        {
            string stdout;
            string[] args = [
                "cd", this._pathRemote, "&&", "git", "log", "-1",
                "--format=%cI", "|", " cat"
            ];
            if (execSsh(sshAddr, args, stdout)) {
                DateTime lastCommit;
                if (parseGitDate(stdout.strip(), lastCommit)) {
                    this._dateLatestCommit = lastCommit;
                    this._noCommits = false;
                } else
                    this._noCommits = true;
            } else {
                this._noCommits = true;
            }
        }

    }

public:
    string formatRow() {
        string lastCommit = (this._noCommits) ? null : formatDateTime(this._dateLatestCommit);
        lastCommit = lastCommit.capitalize();
        return format("%-20s%-20s%s", this._name, lastCommit, this._pathRemote);
    }

}
