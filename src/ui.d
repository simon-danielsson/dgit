module ui;

import std.string, std.typecons, std.stdio;
import std.datetime : SysTime;

static const string[string] ansiColor = [
    "reset": "\x1b[0m",
    "bold": "\x1b[1m",
    "underline": "\x1b[4;1m",
    "overline": "\x1b[53;1m",
    "inverted": "\x1b[7;1m",
    "crossed": "\x1b[9;1m",
    "grey": "\x1B[38;2;95;95;99m"
];

string color(string key) {
    return (key in ansiColor) ? ansiColor[key] : null;
}

string formatSysTime(SysTime dt) {
    return format("%s %02d %d, %02d:%02d",
        dt.month(), dt.day(), dt.year(), dt.hour(),
        dt.minute()).capitalize();
}

/// clear terminal viewport and move cursor to top-left position
void termClear() {
    write("\x1b[0;0H"); // move cursor to top-left
    write("\x1b[2J"); // clear screen
}

import core.sys.posix.sys.ioctl;
import core.sys.posix.unistd;

/// My own D version of something I found on stackoverflow.
/// Returns: Tuple!(int rows, int columns)
/// See_Also:
/// [Original source](https://stackoverflow.com/a/1022961)
/// ``` d
/// // Requires the following imports:
/// import core.sys.posix.sys.ioctl;
/// import core.sys.posix.unistd;
/// ```
Tuple!(int, int) getTermSize() {
    winsize w;
    ioctl(STDOUT_FILENO, TIOCGWINSZ, &w);
    return tuple(cast(int) w.ws_row, cast(int) w.ws_col);
}
