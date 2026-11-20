module io;

import std.stdio, std.string;

string userInput(string promptHeader) {
    writeln(promptHeader);
    write(">>> ");
    return stdin.readln().strip();
}
