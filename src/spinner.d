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
        write("\x1B[?25l"); // make cursor invisible

        while (!shouldStop) {
            receiveTimeout(dur!"msecs"(0),
                (string text) { message = text; },
                (ThreadMsgStop _) {
                // writeln("Stopping ", thisTid, "...");
                send(parentId, ThreadMsgStopConfirm());
                write("\x1B[?25h"); // make cursor visible
                shouldStop = true;
            },
            );
            if (shouldStop)
                break;
            frame++;
            if (frame < animFrames.length) {
                write("\x1b[2K"); // erase current line
                writef("%s %s", animFrames[frame], message);
                write("\x1b[0G"); // move cursor to # column
            } else {
                frame = 0;
            }
            stdout.flush();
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
            write("\x1b[2K"); // erase current line
            write("\x1b[0G"); // move cursor to # column
            stdout.flush();
            _alive = false;
        }
    }
}
