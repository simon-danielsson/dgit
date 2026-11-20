module msg;

import std.stdio, std.conv : text;

void err(Args...)(Args args) {
    string msg = text(args);
    stderr.writefln("Error: %s", text(msg));
}

void info(Args...)(Args args) {
    string msg = text(args);
    stderr.writefln("Info: %s", text(msg));
}
