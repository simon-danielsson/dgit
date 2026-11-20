module repo;

import std.stdio;
import std.string;
import std.datetime.systime : SysTime, Clock;

class Repo {
    private {
        immutable string _name;
        immutable string _pathRemote; /// path to repo root on remote
        immutable string _readmeContent; /// can be null
        immutable SysTime _dateFirstCommit;
        immutable SysTime _dateLastCommit;
        immutable int _id;
    }

    /// takes an id from caller, as well as a path to the repos root on remote
    // this(int id, string path) {
    //     this._id = id;
    //
    // }

public:

}
