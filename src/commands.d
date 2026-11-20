module commands;

import std.stdio, std.string;
import msg, args, env, io, exec, config;

bool cmdList(string[] _) {
    Config config = new Config();
    if (!config.loadFile())
        return false;

    string[] repoPaths;

    if (!execFindRepoPaths(config.getAddr(), config.getRoot(), repoPaths)) {
        msgErr("unexpected error occured during search.");
        return false;
    }

    if (repoPaths.length == 0) {
        msgErr("no repositories where found!");
        return false;
    }

    foreach (string s; repoPaths)
        writeln(s);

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
    foreach (Cmd c; COMMANDS) {
        string name = (c.nameAlt != null) ?
            format("%s, %s", c.name, c.nameAlt) : c.name;
        string arg = (c.arguments != null) ?
            format("%s", c.arguments) : "";
        writefln("%-16s%-10s%-8s", name, arg, c.descr);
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
}

const Cmd[] COMMANDS = [
    Cmd("help", "-h", null, "Display available commands and general information.", &cmdHelp),
    Cmd("version", "-v", null, "Display version information.", &cmdVersion),
    Cmd("config", "conf", null, "Configure program settings.", &cmdConfig),
    Cmd("new", null, null, "Create a new (--bare) remote on server for repo in current folder.", &cmdNew),
    Cmd("list", "ls", "[id]", "List all repos or get a repo overview by providing an ID.", &cmdList),
    Cmd("remove", "rm", "<id>", "Remove a remote from the server by ID.", &cmdNotImpl),
];
