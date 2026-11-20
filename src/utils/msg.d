module msg;

import std.stdio, std.conv : text;

void msgErr(Args...)(Args args) {
    string msg = text(args);
    stderr.writefln("Error: %s", text(msg));
}

void msgInfo(Args...)(Args args) {
    string msg = text(args);
    stderr.writefln("Info: %s", text(msg));
}
