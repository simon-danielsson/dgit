module commands;

import std.stdio, std.string;
import msg, args, env, io, exec, config, utils, repo;
import std.conv;
import std.typecons;
import std.conv : ConvException;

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
                msgErr("illegal flag '", arg, "'.");
                return false;
            }
            continue;
        }

        try {
            id = to!int(arg);
        } catch (ConvException) {
            msgErr("expected to recieve a valid id but received '", arg, "'.");
            return false;
        }
    }

    // if '-s' flag was provided without a filter str
    if (afterSearchFlag) {
        msgErr("expected to recieve a string after flag '-s'.");
        return false;
    }

    return true;

}

bool parseSubArgs(string[] args, ref int id) {
    id = -1;

    foreach (size_t idx, arg; args) {
        arg = arg.strip();
        try {
            id = to!int(arg);
        } catch (ConvException) {
            msgErr("expected to recieve a valid id but received '", arg, "'.");
            return false;
        }
    }
    return true;
}

bool cmdList(string[] args) {
    // parse arguments

    int id;
    string searchStr;
    bool reverseSort;
    if (!parseSubArgs(args, searchStr, reverseSort, id))
        return false;

    // retrieve list of repo paths

    Config config = new Config();
    if (!config.loadFile())
        return false;

    string[] repoPaths;

    if (!execFindRepoPaths(config.getAddr(), config.getRoot(), repoPaths)) {
        msgErr("unexpected error occured during search.");
        return false;
    }

    if (repoPaths.length == 0) {
        msgErr("no repositories were found!");
        return false;
    }

    RepoList repoList = new RepoList(repoPaths, config.getAddr());

    // if id == -1 that means that no arguments were added after 'ls', meaning
    // that an overview should be printed
    if (id == -1) {
        repoList.sortSelf(reverseSort, searchStr);
        repoList.print();
        return true;
    }

    // else print the overview of a specific remote if it has the provided id
    writefln("print overview of repo matching this id: %d", id);
    return true;
}

bool cmdRemove(string[] args) {

    // parse arguments

    int id;
    if (!parseSubArgs(args, id))
        return false;

    // retrieve list of repo paths

    Config config = new Config();
    if (!config.loadFile())
        return false;

    string[] repoPaths;

    if (!execFindRepoPaths(config.getAddr(), config.getRoot(), repoPaths)) {
        msgErr("unexpected error occured during search.");
        return false;
    }
    if (repoPaths.length == 0) {
        msgErr("no repositories were found!");
        return false;
    }

    RepoList repoList = new RepoList(repoPaths, config.getAddr());

    if (id == -1) {
        msgErr("no id was provided.");
        return false;
    } else {
        Repo* repo = repoList.getRepoById(id);
        if (repo is null) {
            msgErr("failed to find a repo with id ", id, ".");
            return false;
        } else {
            string input = userInput(format(
                    "Do you really want to permanently remove the remote of '%s'? (y/n)
Latest commit: %s", repo.getName(),
                    repo.getLastCommitDateAsStr()));
            if (input.contains("n"))
                writeln("Removal was cancelled!");
            else {
                string arguments = format("rm -rf %s.git", repo.getName());
                string stdout;
                if (!execSsh(config.getAddr(), [arguments],
                        stdout)) {
                    msgErr("failed to remove remote: ", stdout);
                } else {
                    writefln("Remote '%s.git' was removed successfully.", repo.getName());
                }

            }

        }
    }

    return true;
}

bool cmdNew(string[] _) {
    Config config = new Config();
    if (!config.loadFile())
        return false;
    return execCreateNewBareRepo(config);
}

bool cmdConfig(string[] _) {
    Config config = new Config();
    bool addrIsValid = false, destIsValid = false;
    string input;

    {
        while (!addrIsValid) {
            input = userInput("SSH address");
            if (execIsValidAddr(input))
                addrIsValid = true, config.setAddr(input);
            else
                msgErr("address '", input, "' failed to validate - please try again...");
        }
        msgInfo("address exists and is valid!");

        while (!destIsValid) {
            input = userInput("Dest. dir. for repos at SSH address (leave blank for user root)");
            if (execIsValidDir(config.getAddr(), input))
                destIsValid = true, config.setRoot(input);
            else
                msgErr("directory '", input, "' does not exist - please try again...");
        }
        msgInfo("directory exists and is valid!");
    }

    return config.saveFile();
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
        writefln("%-16s%-10s%-8s", name, arg, c.descr);
        if (c.subflags.length > 0) {
            foreach (Tuple!(string, string, string) flags; c.subflags) {
                writefln("%-16s%-10s%-8s", flags[0], flags[1], flags[2]);
            }
        }
        writeln();
    }
    return true;
}

bool cmdVersion(string[] _) {
    writefln(Env.info);
    return true;
}

bool cmdNotImpl(string[] _) {
    msgErr("this is not yet implemented");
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

    Cmd("new", null, null, "Create a new (--bare) remote on server for repo in current folder.", &cmdNew, [
    ]),

    Cmd("list", "ls", "[id]", "List all repos or get a repo overview by providing an ID.",
        &cmdList, [
        tuple("-s", "<name>", "ls: Fuzzy search by both repo name and README.md content (if it exists)."),
        tuple("-r", "", "ls: Reverse sorting order (list is always sorted by latest commit).")
    ]),

    Cmd("remove", "rm", "<id>", "Remove a remote by ID (IRREVERSIBLE).", &cmdRemove),
];
