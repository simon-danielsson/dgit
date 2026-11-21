module repo;

import std.stdio;
import std.string;
import std.array;
import utils, ui, exec;
import std.algorithm.sorting;
import std.datetime : SysTime;

class RepoList {
    private {
        Repo[] _repos;
    }

    this(string[] repoPaths, string sshAddr) {
        foreach (string p; repoPaths) {
            if (p.length < 1)
                continue;
            this._repos ~= new Repo(p, sshAddr);
        }
    }

public:
    void sortList(bool reverse = false, string filter = null) {
        if (this._repos.length < 1)
            return;

        if (filter != null) {
            // TODO: fuzzy search logic
        }

        alias sortLatestCommit = (a, b) => a._dateLatestCommitUnix <
            b._dateLatestCommitUnix;
        alias sortReverse = (a, b) => a._dateLatestCommitUnix >
            b._dateLatestCommitUnix;

        if (reverse) {
            this._repos.sort!(sortReverse);
        } else {
            this._repos.sort!(sortLatestCommit);
        }

    }

    void print() {
        write(color("underline"));
        writefln("%-6s%-20s%-20s%-42s", "Id", "Name", "Last commit", "Path");
        write(color("reset"));
        foreach (size_t id, Repo r; this._repos) {
            writefln("%-6s%-10s", format("%-4d│", id), r.formatRow());
        }
    }

}

class Repo {
    private {
        immutable string _name;
        immutable string _pathRemote; /// path to repo root on remote
        immutable string _readmeContent; /// can be null
        immutable SysTime _dateLatestCommit;
        immutable long _dateLatestCommitUnix;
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
                SysTime lastCommit;
                if (parseGitDate(stdout.strip(), lastCommit)) {
                    this._dateLatestCommit = lastCommit;
                    this._noCommits = false;
                } else
                    this._noCommits = true;
            } else {
                this._noCommits = true;
            }
        }
        this._dateLatestCommitUnix = this._dateLatestCommit.toUnixTime();
    }

public:
    string formatRow() {
        string lastCommit = (this._noCommits) ? null : formatSysTime(this._dateLatestCommit);
        lastCommit = lastCommit.capitalize();
        return format("%-20s%-20s%s", this._name, lastCommit, this._pathRemote);
    }

}
