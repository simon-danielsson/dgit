module commands;

import std.stdio, std.string;
import msg, args, env;

bool cmdHelp(string[] _) {
    string content = import("help.txt");
    writeln(strip(content));
    foreach (Cmd c; COMMANDS) {
        string name = (c.nameAlt != null) ?
            format("%s, %s", c.name, c.nameAlt) : c.name;
        writefln("%-16s%s", name, c.descr);
    }
    return true;
}

bool cmdVersion(string[] _) {
    writefln(Env.info);
    return true;
}

struct Cmd {
    immutable string name;
    immutable string nameAlt;
    immutable string descr;
    immutable bool function(string[]) cmd;
}

const Cmd[] COMMANDS = [
    Cmd("help", "-h", "Display available commands and general information.", &cmdHelp),
    Cmd("version", "-v", "Display version information.", &cmdVersion),
];
