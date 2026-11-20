module exec;

import std.stdio;
import std.process;
import std.string;

bool execIsValidDir(string sshAddr, string path) {
    string pathTest = format("`(test -d %s)`", path);

    auto x = execute([
        "ssh", "-q", "-o", "BatchMode=yes", "-o",
        "ConnectTimeout=5", sshAddr, pathTest
    ]);
    return (x.status == 0);
}

bool execIsValidAddr(string sshAddr) {
    auto x = execute([
        "ssh", "-q", "-o", "BatchMode=yes", "-o",
        "ConnectTimeout=5", sshAddr, "exit"
    ]);
    return (x.status == 0);
}
