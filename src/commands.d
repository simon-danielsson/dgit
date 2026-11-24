module commands;

import std.stdio, std.typecons, std.string, std.conv, std.conv : ConvException;
import msg, args, env, io, exec, storage, utils, repo, spinner;

/// helper. This function is not particularly pretty but it works for now
///See_Also: cmdList(string[] args)
bool parseSubArgs(string[] args, ref string searchStrBuf, ref bool reverse, ref int id) {
    id = -1, searchStrBuf = null, reverse = false;
    bool afterSearchFlag = false;

    foreach (size_t idx, arg; args) {
        arg = arg.strip();
        if (afterSearchFlag) {
            searchStrBuf = arg;
            afterSearchFlag = false;
            continue;
        }

        if (arg.startsWith('-')) {
            if (arg.contains("s")) {
                afterSearchFlag = true;
            } else if (arg.contains("r")) {
                reverse = true;
            } else {
                writefln("Error[?]: illegal flag '%s'.", arg);
                return false;
            }
            continue;
        }

        try {
            id = to!int(arg);
        } catch (ConvException) {
            writefln("Error[?]: expected a valid id but received '%s'.", arg);
            return false;
        }
    }

    // if '-s' flag was provided without a filter str
    if (afterSearchFlag) {
        writefln("Error[?]: expected a valid string after flag '-s'.");
        return false;
    }

    return true;

}

bool cmdList(string[] args) {
    SpinnerBar spinner = new SpinnerBar();
    scope (exit)
        spinner.stop();

    spinner.msg("Parsing arguments...");
    int id;
    string searchStr;
    bool reverseSort;
    if (!parseSubArgs(args, searchStr, reverseSort, id))
        return false;

    spinner.msg("Loading configuration...");
    Storage storage = new Storage();
    if (!storage.load()) {
        return false;
    }

    spinner.msg("Retrieving repository paths...");
    string[] repoPaths;
    if (!execFindRepoPaths(storage.getAddr(), storage.getRoot(), repoPaths)) {
        msgErr(ErrKind.Unknown);
        return false;
    }

    if (repoPaths.length == 0) {
        msgErr(ErrKind.NoRepoFound);
        return false;
    }

    spinner.msg("Instantiating repository listings...");
    RepoList repoList = new RepoList(repoPaths, storage);

    // if id == -1 that means that no arguments were added after 'ls', meaning
    // that an overview should be printed
    if (id == -1) {
        spinner.msg("Sorting repository listings...");
        repoList.sortSelf(reverseSort, searchStr);
        repoList.print();
        return true;
    }
    // else print the overview of a specific remote if it has the provided id

    spinner.msg("Finding repo by ID...");
    Repo* repo = repoList.getRepoById(id);
    if (repo == null) {
        msgErr(ErrKind.NoRepoFound);
        return false;
    }
    spinner.msg("Generating overview...");
    repo.overview();
    return true;
}

bool cmdDesc(string[] args) {

    SpinnerBar spinner = new SpinnerBar();
    Storage storage = new Storage();

    scope (exit) {
        if (storage.getHasLoaded())
            storage.save();
        spinner.stop();
    }

    spinner.msg("Loading configuration...");
    if (!storage.load())
        return false;

    spinner.msg("Parsing arguments...");
    if (args.empty) {
        msgErr(ErrKind.NoArgumentsProvided);
        return false;
    }

    int id = -1;
    string newDescription;
    foreach (string arg; args) {
        arg = arg.strip();
        if (!arg.isDigitStr()) {
            newDescription ~= " " ~ arg;
        } else if (id == -1) {
            try {
                id = to!int(arg);
            } catch (ConvException) {
                writefln("Error[?]: expected a valid id but received '%s'.", arg);
                return false;
            }

        }
    }

    spinner.msg("Retrieving repository paths...");
    string[] repoPaths;
    if (!execFindRepoPaths(storage.getAddr(), storage.getRoot(), repoPaths)) {
        msgErr(ErrKind.Unknown);
        return false;
    }
    if (repoPaths.length == 0) {
        msgErr(ErrKind.NoRepoFound);
        return false;
    }

    spinner.msg("Instantiating repository listings...");
    RepoList repoList = new RepoList(repoPaths, storage);

    spinner.msg("Setting new description...");

    Repo* repo = repoList.getRepoById(id);
    if (repo == null) {
        msgErr(ErrKind.NoRepoFound);
        return false;
    }

    storage.setDescr(repo.getPath(), newDescription.strip());

    if (!storage.save()) {
        msgErr(ErrKind.StorageFailedToWrite);
        return false;
    }

    writefln("Description for repo '%s.git' was edited successfully.", repo.getName());

    return true;
}

bool cmdRemove(string[] args) {

    SpinnerBar spinner = new SpinnerBar();
    Storage storage = new Storage();

    scope (exit) {
        if (storage.getHasLoaded())
            storage.save();
        spinner.stop();
    }

    spinner.msg("Loading configuration...");
    if (!storage.load())
        return false;

    spinner.msg("Parsing arguments...");
    if (args.empty) {
        msgErr(ErrKind.NoArgumentsProvided);
        return false;
    }
    int[] ids = [];
    foreach (string arg; args) {
        arg = arg.strip();
        try {
            ids ~= to!int(arg);
        } catch (ConvException) {
            writefln("Error[?]: expected a valid id but received '%s'.", arg);
            return false;
        }
    }

    spinner.msg("Retrieving repository paths...");
    string[] repoPaths;
    if (!execFindRepoPaths(storage.getAddr(), storage.getRoot(), repoPaths)) {
        msgErr(ErrKind.Unknown);
        return false;
    }
    if (repoPaths.length == 0) {
        msgErr(ErrKind.NoRepoFound);
        return false;
    }

    spinner.msg("Instantiating repository listings...");
    RepoList repoList = new RepoList(repoPaths, storage);

    spinner.stop();
    foreach (size_t idx, int id; ids) {
        Repo* repo = repoList.getRepoById(id);
        if (repo is null) {
            msgInfo("failed to find a repo with id ", id, ".");
            if (idx == ids.length) {
                return false;
            } else
                continue;
        } else {
            string input = userInput(format(
                    "Do you really want to permanently remove the remote of '%s'? (y/n)
Latest commit: %s", repo.getName(),
                    repo.getLastCommitDateAsStr()));
            if (input.contains("n")) {
                writeln("Removal was cancelled!");
                return false;
            } else {
                string arguments = format("rm -rf %s.git", repo.getName());
                string stdout;
                if (!execSsh(storage.getAddr(), [arguments],
                        stdout)) {
                    writefln("Failed to remove '%s.git'.", repo.getName());
                } else {
                    writefln("Remote '%s.git' was removed successfully.", repo.getName());
                }
            }
        }
    }
    return true;
}

bool cmdNew(string[] _) {
    Storage storage = new Storage();
    if (!storage.load())
        return false;
    return execCreateNewBareRepo(storage);
}

bool cmdConfig(string[] _) {
    Storage storage = new Storage();
    storage.load();

    bool addrIsValid = false, destIsValid = false;
    string input;

    {
        while (!addrIsValid) {
            input = userInput("SSH address");
            if (execIsValidAddr(input))
                addrIsValid = true, storage.setAddr(input);
            else
                writefln("Address '%s' failed to validate - please try again...", input);
        }
        msgInfo("address exists and is valid!");

        while (!destIsValid) {
            input = userInput("Dest. dir. for repos at SSH address (leave blank for user root)");
            if (execIsValidDir(storage.getAddr(), input))
                destIsValid = true, storage.setRoot(input);
            else
                writefln("Directory '%s' does not exist - please try again...", input);
        }
        msgInfo("directory exists and is valid!");
    }

    return storage.save();
}

bool cmdHelp(string[] _) {
    string content = import("help.txt");
    writeln(strip(content));
    writeln();
    foreach (Cmd c; COMMANDS) {
        string name = (c.nameAlt != null) ?
            format("%s, %s", c.name, c.nameAlt) : c.name;
        string arg = (c.arguments != null) ?
            format("%s", c.arguments) : "";
        writefln("%-16s%-14s%-8s", name, arg, c.descr);
        if (c.subflags.length > 0) {
            foreach (Tuple!(string, string, string) flags; c.subflags) {
                writefln("%-16s%-14s%-8s", flags[0], flags[1], flags[2]);
            }
        }
    }
    return true;
}

bool cmdVersion(string[] _) {
    writefln(Env.info);
    return true;
}

bool cmdNotImpl(string[] _) {
    msgErr(ErrKind.NotImplemented);
    return false;
}

struct Cmd {
    immutable string name;
    immutable string nameAlt;
    immutable string arguments;
    immutable string descr;
    immutable bool function(string[]) cmd;
    immutable Tuple!(string, string, string)[] subflags;
}

const Cmd[] COMMANDS = [
    Cmd("help", "-h", null, "Display available commands and general information.", &cmdHelp, [
    ]),

    Cmd("version", "-v", null, "Display version information.", &cmdVersion, []),

    Cmd("config", "conf", null, "Configure program settings.", &cmdConfig, []),

    Cmd("desc", null, "<id> [str]", "Add/edit internal description for repo by ID (stored locally).", &cmdDesc, [
    ]),

    Cmd("new", null, null, "Create a new (--bare) remote on server for repo in current folder.", &cmdNew, [
    ]),

    Cmd("list", "ls", "[id]", "List all repos or get a repo overview by providing an ID.",
        &cmdList, [
        tuple("-s", "<name>", "ls: Search by both repo name and README.md content (if it exists)."),
        tuple("-r", "", "ls: Reverse sorting order (list is always sorted by latest commit).")
    ]),

    Cmd("remove", "rm", "<id>...", "Remove a remote by ID - provide several IDs for batch removal.", &cmdRemove),
];
