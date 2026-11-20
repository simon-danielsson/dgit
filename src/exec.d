module exec;

import std.stdio;
import std.process;
import std.string;

bool execIsValidDir(string sshAddr, string path) {
    string pathTest = format("`(test -d %s)`", path);

    auto exec = execute([
        "ssh", "-q", "-o", "BatchMode=yes", "-o",
        "ConnectTimeout=5", sshAddr, pathTest
    ]);
    return (exec.status == 0);
}

bool execIsValidAddr(string sshAddr) {
    auto exec = execute([
        "ssh", "-q", "-o", "BatchMode=yes", "-o",
        "ConnectTimeout=5", sshAddr, "exit"
    ]);
    return (exec.status == 0);
}

// ----------------------------------------------------------------------------

// import std.datetime.stopwatch;
// import core.thread;
// import std.algorithm.comparison : min;
// import std.conv : seconds, msecs;

// bool prgExec(string[] args, Duration timeout = 10.seconds) {
//     auto pid = spawnProcess(args);
//     auto sw = StopWatch(AutoStart.yes);
//
//     while (true) {
//         auto rc = pid.tryWait();
//         if (rc.terminated)
//             return rc.status == 0;
//
//         if (sw.peek > timeout) {
//             pid.kill();
//             pid.wait();
//             return false;
//         }
//
//         Thread.sleep(100.msecs);
//     }
//
// }
