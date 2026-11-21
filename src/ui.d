module ui;

import std.string;
import std.datetime.date : DateTime;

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

string formatDateTime(DateTime dt) {
    return format("%s %02d %d, %02d:%02d",
        dt.month(), dt.day(), dt.year(), dt.hour(),
        dt.minute()).capitalize();
}
