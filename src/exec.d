module exec;

import std.stdio;
import std.process;
import std.string;
import msg, config, env, utils;

/// generic execSshcmd
bool execSsh(string sshAddr, const string[] arguments, ref string stdoutBuf) {
    auto x = execute([
        "ssh", "-q", "-o", "BatchMode=yes", "-o",
        "ConnectTimeout=5", sshAddr
    ] ~ arguments);
    stdoutBuf = x[1];
    return (x.status == 0);
}

bool execFindRepoPaths(string sshAddr, string rootDir, ref string[] repoPaths) {
    string repoList;
    if (rootDir.length == 0)
        repoList = "find ~ -maxdepth 1 -type d -name \"*.git\"";
    else
        repoList = format("`(find %s -maxdepth 1 -type d -name \"*.git\")`", rootDir);

    auto x = execute([
        "ssh", "-q", "-o", "BatchMode=yes", "-o",
        "ConnectTimeout=5", sshAddr, repoList
    ]);

    repoPaths = x[1].split('\n');

    return (x.status == 0);
}

bool execCreateNewBareRepo(config.Config config) {
    string repoName;
    if (!execGetCurrentGitRepoName(repoName)) {
        msgErr("current directory is not part of a git repository.");
        return false;
    }

    string remoteDirName = (config.getRoot().length == 0) ?
        format("%s.git", repoName) : format("%s/%s.git", config.getRoot(), repoName);

    string shCmd = format("mkdir %s && ", remoteDirName);
    shCmd ~= format("cd %s && ", remoteDirName);
    shCmd ~= "git init --bare";

    auto x = execute([
        "ssh", "-q", "-o", "BatchMode=yes", "-o",
        "ConnectTimeout=5", config.getAddr(), shCmd
    ]);

    string sout = x[1];

    if (sout.contains("exist")) {
        msgErr("remote '", remoteDirName, "' already exists at address '", config.getAddr(), "'.");
        return false;
    }
    if (x.status == 0) {
        writeln("A new (--bare) remote '", remoteDirName, "' was created at address '", config.getAddr(), "'!");
        writeln("\nPush to your new remote:");
        writefln("git remote add origin %s:%s", config.getAddr(), remoteDirName);
        writeln("git branch -M main");
        writeln("git push -u origin main");
        return true;
    }
    msgErr("an unknown error occured.");
    return false;
}

bool execGetCurrentGitRepoName(ref string stdoutBuf) {
    auto x = execute([
        "git", "rev-parse", "--show-toplevel"
    ]);
    string sout = x[1];
    stdoutBuf = sout.splitLast('/');
    return (x.status == 0);
}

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
