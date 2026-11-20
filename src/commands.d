module commands;

import std.stdio, std.string;
import msg, args, env, io;

// TODO: validate address and directory with some new functions in exec.d
bool cmdConfig(string[] _) {
    string input = userInput("SSH address");
    writefln("Your new address: '%s'", input);
    input = userInput("Dest. dir. for repos at SSH address (leave blank to use `$HOME`)");

    writefln("Root dir: '%s'", input);
    return true;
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
    msg.err("this is not yet implemented");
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
    Cmd("new", null, null, "Create a new (--bare) remote on server for repo in current folder.", &cmdNotImpl),
    Cmd("list", "ls", "[id]", "List all repos or get a repo overview by providing an ID.", &cmdNotImpl),
    Cmd("remove", "rm", "<id>", "Remove a remote from the server by ID.", &cmdNotImpl),
];
