module repo;

import std.datetime : SysTime;
import std.stdio, std.string, std.array;
import utils, ui, exec, msg, storage;
import std.algorithm, std.algorithm.sorting, std.algorithm.mutation,
std.typecons;

class RepoList {
    private {
        Repo[] _repos;
    }

    this(string[] repoPaths, ref Storage storage) {
        int counter = 0;
        foreach (string p; repoPaths) {
            if (p.length > 1)
                this._repos ~= new Repo(p, storage, counter++);
        }
    }

public:

    void sortSelf(bool reverse, string search) {
        if (this._repos.empty)
            return;

        if (search != null) {
            this._repos = this._repos
                .filter!(r => contains(r._name ~ r._descr, search))
                .array;
        }

        if (reverse) {
            alias sortReverse =
                (a, b) => a._dateLatestCommitUnix > b._dateLatestCommitUnix;
            this._repos.sort!(sortReverse);
        } else {
            alias sortLatestCommit =
                (a, b) => a._dateLatestCommitUnix < b._dateLatestCommitUnix;
            this._repos.sort!(sortLatestCommit);
        }

    }

    /// id, e.g index
    /// Returns: null if not found
    Repo* getRepoById(int id) {
        foreach (ref repo; this._repos) {
            if (repo._id == id)
                return &repo;
        }
        return null;
    }

    void print() {
        void printRow(string[5] fields) {
            int termW = getTermSize()[1];

            string colDiv = "│";

            int idW = 7;
            int nameW = 18;
            int dateW = 18;
            int descW = 36;
            int divW = cast(int) fields.length - 1;

            write(fields[0].leftJustify(idW));
            write(colDiv);

            string name = concatExcess(fields[1], nameW);
            write(name.leftJustify(nameW));
            write(colDiv);

            write(fields[2].leftJustify(dateW));
            write(colDiv);

            string desc = concatExcess(fields[3], descW);
            write(desc.leftJustify(descW));
            write(colDiv);

            int pathW = termW - (divW + idW + nameW + dateW + descW);
            string path = concatExcess(fields[4], pathW);
            write(path.leftJustify(pathW));

            write("\n");
        }

        if (_repos.empty) {
            msgErr(ErrKind.NoRepoFound);
            return;
        }

        termClear();

        write(color("underline"));
        printRow(["Id", "Name", "Last commit", "Description", "Path"]);
        write(color("reset"));

        foreach (Repo r; this._repos) {
            string lastCommit = r.getLastCommitDateAsStr();
            string path = format("%s:%s", r.getAddr(), r.getPath());
            string name = r.getName();
            string desc = r.getDescr();
            string id = format("%-5d", r.getId());

            printRow([id, name, lastCommit, desc, path]);
        }
    }

}

class Repo {
    private {
        immutable string _name;
        immutable string _sshAddr;
        immutable string _pathRemote; /// path to repo root on remote
        immutable string _readmeContent; /// can be null
        immutable SysTime _dateLatestCommit;
        immutable long _dateLatestCommitUnix;
        immutable bool _noCommits;
        immutable int _id;

        string _descr; /// can be null
    }

    /// takes an id from caller, as well as a path to the repos root on remote
    this(string pathRemote, Storage storage, int id) {
        _id = id;
        string name;
        string name_raw = pathRemote.splitLast('/');
        if (name_raw.endsWith(".git") != 0)
            name = name_raw[0 .. $ - 4];

        this._sshAddr = storage.getAddr();
        this._name = name;
        this._descr = storage.getDescr(pathRemote);
        this._pathRemote = pathRemote;

        // readme
        {
            // TODO: it's not always 'main' that's the main branch, so perhaps
            // I would want to check for which branch is the main one first.
            // That branch name could then be kept as an attribute
            string stdout;
            string args = format(
                "git --git-dir=\"%s\" \\
                cat-file blob \"$(git --git-dir=\"%s\" rev-parse refs/heads/main:README.md)\"",
                this._pathRemote, this._pathRemote);
            this._readmeContent = execSsh(_sshAddr, [args], stdout) ? stdout.strip() : null;
            // writeln(_readmeContent);
        }

        // date of last commit
        {
            string stdout;
            string[] args = [
                "cd", this._pathRemote, "&&", "git", "log", "-1",
                "--format=%cI", "|", " cat"
            ];
            if (execSsh(_sshAddr, args, stdout)) {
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
    string getName() const {
        return this._name;
    }

    string getReadMe() const {
        return this._readmeContent;
    }

    int getId() const {
        return this._id;
    }

    void setDescr(string descr) {
        this._descr = descr;
    }

    string getDescr() {
        return this._descr;
    }

    string getAddr() const {
        return this._sshAddr;
    }

    string getPath() const {
        return this._pathRemote;
    }

    string getLastCommitDateAsStr() {
        return (this._noCommits) ? "(none)" : formatSysTime(this._dateLatestCommit);
    }

    bool overview() {
        termClear();

        Tuple!(int, int) termSize = getTermSize(); // Tuple!(rows, cols)

        if (_readmeContent != null) {
            writeln(_readmeContent);
            string div = "-".replicate(termSize[1]);
            writeln(div);
        }

        string lastCommit = getLastCommitDateAsStr();
        string path = format("%s:%s", _sshAddr, _pathRemote,);

        writefln("ID: %d", _id);
        writefln("Name: %s", _name);
        if (_descr.length > 0)
            writefln("Description: %s", _descr);
        writefln("Last commit: %s", lastCommit);
        writefln("Path: %s", path);
        return true;
    }

}
