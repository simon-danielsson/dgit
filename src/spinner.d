module spinner;

import std.stdio, std.string;

import core.time : dur;
import std.concurrency : receiveTimeout, receiveOnly,
    send, spawn, thisTid, Tid;
import core.thread.osthread : Thread;

///Examples:
/// ``` d
/// SpinnerBar bar = new SpinnerBar();
/// bar.msg("starting...");
/// Thread.sleep(dur!("seconds")(2));
/// bar.msg("almost there...");
/// Thread.sleep(dur!("seconds")(2));
/// bar.msg("done!");
/// bar.stop();
/// ```
class SpinnerBar {

    static const string[] animFrames = [
        "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏"
    ];

    private {
        Tid _thread;
        bool _alive;
    }

    this() {
        _thread = spawn(&worker, thisTid);
        _alive = true;
    }

    private struct ThreadMsgStop {
    }

    private struct ThreadMsgStopConfirm {
    }

    static void worker(Tid parentId) {
        int frame = 0;

        bool shouldStop = false;
        string message;
        // writeln("Starting ", thisTid, "...");
        stderr.write("\x1B[?25l"); // make cursor invisible

        while (!shouldStop) {
            receiveTimeout(dur!"msecs"(0),
                (string text) { message = text; },
                (ThreadMsgStop _) {
                // writeln("Stopping ", thisTid, "...");
                send(parentId, ThreadMsgStopConfirm());
                stderr.write("\x1B[?25h"); // make cursor visible
                shouldStop = true;
            },
            );
            if (shouldStop)
                break;
            frame++;
            if (frame < animFrames.length) {
                stderr.write("\x1b[2K"); // erase current line
                stderr.writef("%s %s", animFrames[frame], message);
                stderr.write("\x1b[0G"); // move cursor to # column
            } else {
                frame = 0;
            }
            stderr.flush();
            Thread.sleep(dur!("msecs")(40));
        }
    }

public:
    void msg(string msg) {
        send(_thread, msg);
    }

    void stop() {
        if (_alive) {
            send(_thread, ThreadMsgStop());
            receiveOnly!ThreadMsgStopConfirm;
            stderr.write("\x1b[2K"); // erase current line
            stderr.write("\x1b[0G"); // move cursor to # column
            stderr.flush();
            _alive = false;
        }
    }
}
